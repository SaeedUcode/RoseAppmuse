import { describe, it, expect } from 'vitest';
import request from 'supertest';
import { randomUUID } from 'crypto';
import app from '../src/app';
import { prisma } from '../src/lib/prisma';

const key = () => ({ 'X-Api-Key': process.env.PROJECT_API_KEY || 'test-api-key' });
async function account(role = 'user') {
  const res = await request(app).post('/auth/register').set(key()).send({ name: 'کاربر آزمون', email: `${randomUUID()}@example.com`, password: 'Sup3rsecret!' });
  expect(res.status).toBe(201);
  if (role !== 'user') await prisma.user.update({ where: { id: res.body.user.id }, data: { communityRole: role, isAdmin: true } });
  return { id: res.body.user.id as string, token: res.body.accessToken as string };
}
const action = (name: string, token?: string) => {
  const call = request(app).post(`/community/actions/${name}`).set(key());
  return token ? call.auth(token, { type: 'bearer' }) : call;
};
async function post(token: string) {
  const res = await action('manage_own_posts', token).send({ operation: 'create', text: 'پست آزمایشی رزآپ' });
  expect(res.status).toBe(201);
  return res.body;
}

describe('community real HTTP capabilities', () => {
  // APPBUILDER-BACKEND-PROOF:community.manage_own_posts
  // APPBUILDER-POLICY-PROOF:community.manage_own_posts
  it('allows owner create/update/delete and denies non-owner and unauthenticated', async () => {
    const owner = await account();
    const stranger = await account();
    const created = await post(owner.token);
    expect(created.text).toBe('پست آزمایشی رزآپ');
    expect(created.userId).toBe(owner.id);
    const updated = await request(app).post('/community/actions/manage_own_posts').set(key()).auth(owner.token, { type: 'bearer' }).send({ operation: 'update', postId: created.id, text: 'ویرایش واقعی' }).expect(200);
    expect(updated.status).toBe(200);
    expect(updated.body.text).toBe('ویرایش واقعی');
    for (const operation of ['update', 'delete']) {
      expect((await request(app).post('/community/actions/manage_own_posts').set(key()).auth(stranger.token, { type: 'bearer' }).send({ operation, postId: created.id, text: 'غیرمجاز' }).expect(403)).status).toBe(403);
      expect((await request(app).post('/community/actions/manage_own_posts').set(key()).send({ operation, postId: created.id, text: 'غیرمجاز' }).expect(401)).status).toBe(401);
    }
    expect((await prisma.communityPost.findUnique({ where: { id: created.id } }))?.text).toBe('ویرایش واقعی');
    expect((await action('manage_own_posts', owner.token).send({ operation: 'delete', postId: created.id })).status).toBe(200);
    expect(await prisma.communityPost.findUnique({ where: { id: created.id } })).toBeNull();
  });

  // APPBUILDER-BACKEND-PROOF:community.report_content
  // APPBUILDER-POLICY-PROOF:community.report_content
  it('persists authenticated reports for posts and comments and denies anonymous reports', async () => {
    const author = await account();
    const reporter = await account();
    const created = await post(author.token);
    const comment = await action('interact', author.token).send({ operation: 'comment', postId: created.id, text: 'نظر برای گزارش' });
    expect(comment.status).toBe(201);
    for (const target of [{ postId: created.id }, { commentId: comment.body.id }]) {
      const res = await request(app).post('/community/actions/report_content').set(key()).auth(reporter.token, { type: 'bearer' }).send({ ...target, reason: 'محتوای نامناسب' }).expect(201);
      expect(res.status).toBe(201);
      expect(res.body).toMatchObject({ userId: reporter.id, reason: 'محتوای نامناسب', status: 'pending', ...target });
      expect(await prisma.communityReport.findUnique({ where: { id: res.body.id } })).not.toBeNull();
      expect((await request(app).post('/community/actions/report_content').set(key()).send({ ...target, reason: 'محتوای نامناسب' }).expect(401)).status).toBe(401);
    }
  });

  // APPBUILDER-BACKEND-PROOF:community.administer_app
  // APPBUILDER-POLICY-PROOF:community.administer_app
  it('enforces the full admin hierarchy and records actions without exposing secrets', async () => {
    const root = await account('super_admin');
    const senior = await account('senior_admin');
    const junior = await account('admin');
    const ordinary = await account();
    const created = await post(ordinary.token);
    const report = await action('report_content', ordinary.token).send({ postId: created.id, reason: 'درخواست بررسی' });
    expect(report.status).toBe(201);
    const allowed = await request(app).post('/community/actions/administer_app').set(key()).auth(junior.token, { type: 'bearer' }).send({ operation: 'reports' }).expect(200);
    expect(allowed.status).toBe(200);
    expect(allowed.body.items.some((r: { id: string }) => r.id === report.body.id)).toBe(true);
    expect(JSON.stringify(allowed.body)).not.toMatch(/passwordHash|refreshToken|emailVerifyToken/);
    expect((await request(app).post('/community/actions/administer_app').set(key()).auth(ordinary.token, { type: 'bearer' }).send({ operation: 'reports' }).expect(403)).status).toBe(403);
    expect((await request(app).post('/community/actions/administer_app').set(key()).send({ operation: 'reports' }).expect(401)).status).toBe(401);
    expect((await action('administer_app', junior.token).send({ operation: 'ban', targetId: ordinary.id, banned: true })).status).toBe(403);
    expect((await action('administer_app', senior.token).send({ operation: 'role', targetId: ordinary.id, role: 'admin' })).status).toBe(403);
    expect((await action('administer_app', senior.token).send({ operation: 'update_profile', targetId: root.id, name: 'غیرمجاز' })).status).toBe(403);
    expect((await action('administer_app', root.token).send({ operation: 'role', targetId: root.id, role: 'user' })).status).toBe(403);
    expect((await action('administer_app', senior.token).send({ operation: 'update_profile', targetId: ordinary.id, name: 'نام اصلاح‌شده', bio: 'معرفی' })).status).toBe(200);
    expect((await action('administer_app', junior.token).send({ operation: 'resolve_report', targetId: report.body.id })).status).toBe(200);
    expect(await prisma.communityPost.findUnique({ where: { id: created.id } })).toBeNull();
    expect((await prisma.communityReport.findUnique({ where: { id: report.body.id } }))?.status).toBe('resolved');
    expect((await action('administer_app', root.token).send({ operation: 'role', targetId: ordinary.id, role: 'admin' })).status).toBe(200);
    expect((await action('administer_app', junior.token).send({ operation: 'ban', targetId: ordinary.id, banned: true })).status).toBe(403);
    expect((await action('administer_app', root.token).send({ operation: 'ban', targetId: ordinary.id, banned: true })).status).toBe(200);
    expect((await action('manage_own_posts', ordinary.token).send({ operation: 'create', text: 'غیرمجاز' })).status).toBe(403);
    expect((await action('administer_app', root.token).send({ operation: 'ban', targetId: ordinary.id, banned: false })).status).toBe(200);
    const logs = await action('administer_app', root.token).send({ operation: 'audit' });
    expect(logs.status).toBe(200);
    expect(logs.body.total).toBeGreaterThan(0);
  });

  it('persists following, likes, bookmarks and comment ownership', async () => {
    const author = await account();
    const reader = await account();
    const created = await post(author.token);
    expect((await action('manage_following', reader.token).send({ userId: author.id, following: true })).status).toBe(200);
    const feed = await request(app).get('/community?mode=following').set(key()).auth(reader.token, { type: 'bearer' });
    expect(feed.body.items.map((p: { id: string }) => p.id)).toContain(created.id);
    for (const operation of ['like', 'save']) {
      for (let i = 0; i < 2; i++) expect((await action('interact', reader.token).send({ operation, postId: created.id, active: true })).status).toBe(200);
    }
    const saved = await request(app).get('/community?mode=saved').set(key()).auth(reader.token, { type: 'bearer' });
    expect(saved.body.items[0]._count.reactions).toBe(1);
    const comment = await action('interact', reader.token).send({ operation: 'comment', postId: created.id, text: 'چه زیبا!' });
    expect((await action('interact', author.token).send({ operation: 'delete_comment', postId: created.id, commentId: comment.body.id })).status).toBe(403);
    expect((await action('interact', reader.token).send({ operation: 'delete_comment', postId: created.id, commentId: comment.body.id })).status).toBe(200);
    expect((await action('manage_following', reader.token).send({ userId: author.id, following: false })).status).toBe(200);
  });
});
