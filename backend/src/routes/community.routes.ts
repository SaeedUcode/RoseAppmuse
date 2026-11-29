import { Router } from 'express';
import { Prisma, User } from '@prisma/client';
import { randomUUID } from 'crypto';
import { promises as fs } from 'fs';
import path from 'path';
import multer from 'multer';
import { z } from 'zod';
import { prisma } from '../lib/prisma';
import { paginate, paginatedResponse } from '../lib/pagination';
import { authMiddleware } from '../middleware/auth.middleware';
import { AppError } from '../middleware/error.middleware';
import { getPublicBaseUrl } from '../lib/base-url';

const router = Router();
const publicUser = { id: true, name: true, avatar: true, bio: true, communityRole: true, isBanned: true } as const;
const text = z.string().trim().min(1, 'متن را وارد کنید').max(5000);
const id = z.string().uuid();
const roles = ['user', 'admin', 'senior_admin', 'super_admin'] as const;
type Role = typeof roles[number];
function roleOf(user: Pick<User, 'id' | 'communityRole' | 'isAdmin'>): Role {
  if (process.env.ROZUP_OWNER_USER_ID === user.id) return 'super_admin';
  if (roles.includes(user.communityRole as Role) && user.communityRole !== 'user') return user.communityRole as Role;
  return user.isAdmin ? 'admin' : 'user';
}
function rank(user: Pick<User, 'id' | 'communityRole' | 'isAdmin'>) { return roles.indexOf(roleOf(user)); }
function deny(): never { throw new AppError(403, 'اجازهٔ انجام این کار را ندارید', 'FORBIDDEN'); }
function missing(): never { throw new AppError(404, 'محتوا پیدا نشد', 'NOT_FOUND'); }
function pageOf(query: unknown) {
  const parsed = z.object({ page: z.coerce.number().int().positive().default(1), limit: z.coerce.number().int().positive().max(100).default(20) }).parse(query);
  return paginate(parsed.page, parsed.limit);
}
const uploadDir = process.env.UPLOAD_DIR || '/workspace/uploads';
const mediaUpload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 30 * 1024 * 1024, files: 1, fields: 0 } }).single('file');
router.use(authMiddleware);

router.get('/me', async (req, res) => {
  const user = await prisma.user.findUniqueOrThrow({ where: { id: req.user!.id }, select: { ...publicUser, isAdmin: true } });
  res.json({ ...user, isAdmin: undefined, role: roleOf(user) });
});
router.get('/settings', async (_req, res) => {
  res.json(await prisma.communitySettings.findUnique({ where: { id: 'public' } }) ?? {
    introduction: 'به جامعهٔ رزآپ خوش آمدید', rules: 'با احترام گفتگو کنید و حریم خصوصی دیگران را رعایت کنید.',
  });
});
router.get('/users', async (req, res) => {
  const { take, skip, page } = pageOf(req.query);
  const q = z.string().max(100).parse(req.query.q ?? '');
  const where = { isBanned: false, name: { contains: q, mode: 'insensitive' as const } };
  const [items, total] = await Promise.all([
    prisma.user.findMany({ where, take, skip, orderBy: { name: 'asc' }, select: { ...publicUser,
      followers: { where: { userId: req.user!.id }, select: { id: true } },
      _count: { select: { followers: true, following: true, posts: true } },
    } }), prisma.user.count({ where }),
  ]);
  res.json(paginatedResponse(items.map(({ followers, ...user }) => ({ ...user, following: followers.length > 0 })), total, page, take));
});
router.get('/users/:id', async (req, res) => {
  const user = await prisma.user.findUnique({ where: { id: id.parse(req.params.id) }, select: { ...publicUser,
    followers: { where: { userId: req.user!.id }, select: { id: true } },
    _count: { select: { followers: true, following: true, posts: true } },
  } });
  if (!user || user.isBanned) return missing();
  const { followers, ...profile } = user;
  res.json({ ...profile, following: followers.length > 0 });
});
const postInclude = (userId: string) => ({
  user: { select: publicUser }, media: true,
  _count: { select: { reactions: true, comments: true } },
  reactions: { where: { userId }, select: { id: true } },
  bookmarks: { where: { userId }, select: { id: true } },
});
router.get('/', async (req, res) => {
  const { take, skip, page } = pageOf(req.query);
  const query = z.object({ q: z.string().max(200).default(''), mode: z.enum(['all', 'following', 'saved', 'mine']).default('all'), authorId: id.optional() }).parse(req.query);
  const where: Prisma.CommunityPostWhereInput = { user: { isBanned: false }, text: { contains: query.q, mode: 'insensitive' } };
  if (query.mode === 'following') where.user = { isBanned: false, followers: { some: { userId: req.user!.id } } };
  if (query.mode === 'saved') where.bookmarks = { some: { userId: req.user!.id } };
  if (query.mode === 'mine') where.userId = req.user!.id;
  if (query.authorId) where.userId = query.authorId;
  const [items, total] = await Promise.all([
    prisma.communityPost.findMany({ where, take, skip, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }], include: postInclude(req.user!.id) }),
    prisma.communityPost.count({ where }),
  ]);
  res.json(paginatedResponse(items, total, page, take));
});
router.get('/posts/:id', async (req, res) => {
  const post = await prisma.communityPost.findFirst({ where: { id: id.parse(req.params.id), user: { isBanned: false } }, include: postInclude(req.user!.id) });
  if (!post) return missing();
  res.json(post);
});
router.get('/posts/:id/comments', async (req, res) => {
  const { take, skip, page } = pageOf(req.query);
  const where = { postId: id.parse(req.params.id), user: { isBanned: false }, post: { user: { isBanned: false } } };
  const [items, total] = await Promise.all([
    prisma.communityComment.findMany({ where, take, skip, orderBy: { createdAt: 'asc' }, include: { user: { select: publicUser } } }),
    prisma.communityComment.count({ where }),
  ]);
  res.json(paginatedResponse(items, total, page, take));
});
router.post('/media', (req, res, next) => {
  mediaUpload(req, res, async (error) => {
    try {
      if (error) throw new AppError(400, 'بارگذاری انجام نشد؛ حداکثر حجم فایل ۳۰ مگابایت است');
      const buffer = req.file?.buffer;
      if (!buffer) throw new AppError(400, 'فایلی انتخاب نشده است');
      let ext: string | undefined;
      if (buffer.length > 8 && buffer.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]))) ext = 'png';
      if (buffer.length > 3 && buffer[0] === 255 && buffer[1] === 216 && buffer[2] === 255) ext = 'jpg';
      if (['GIF87a', 'GIF89a'].includes(buffer.toString('ascii', 0, 6))) ext = 'gif';
      if (buffer.toString('ascii', 0, 4) === 'RIFF' && buffer.toString('ascii', 8, 12) === 'WEBP') ext = 'webp';
      if (buffer.length > 16 && buffer.toString('ascii', 4, 8) === 'ftyp' && ['isom', 'mp41', 'mp42', 'avc1', 'M4V ', 'qt  ', 'iso2', 'iso5', 'iso6'].includes(buffer.toString('ascii', 8, 12))) ext = 'mp4';
      if (!ext) throw new AppError(400, 'فرمت فایل معتبر نیست؛ عکس یا ویدئوی MP4 انتخاب کنید');
      const filename = `${randomUUID()}.${ext}`;
      await fs.mkdir(uploadDir, { recursive: true });
      const destination = path.join(uploadDir, filename);
      await fs.writeFile(destination, buffer, { flag: 'wx' });
      try {
        const media = await prisma.communityMedia.create({ data: { userId: req.user!.id, path: `uploads/${filename}`, kind: ext === 'mp4' ? 'video' : 'image' } });
        res.status(201).json(media);
      } catch (e) { await fs.unlink(destination); throw e; }
    } catch (e) { next(e); }
  });
});

router.post('/actions/manage_own_posts', async (req, res) => {
  const data = z.object({ operation: z.enum(['create', 'update', 'delete']), postId: id.optional(), text: text.optional(), mediaId: id.nullable().optional() }).parse(req.body);
  if (data.operation === 'create' && !data.text) throw new AppError(400, 'متن پست را وارد کنید');
  const result = await prisma.$transaction(async (tx) => {
    if (data.mediaId) {
      const media = await tx.communityMedia.findUnique({ where: { id: data.mediaId } });
      if (!media || media.userId !== req.user!.id) return deny();
    }
    if (data.operation === 'create') return tx.communityPost.create({ data: { userId: req.user!.id, text: data.text!, mediaId: data.mediaId }, include: postInclude(req.user!.id) });
    if (!data.postId) throw new AppError(400, 'شناسهٔ پست لازم است');
    const post = await tx.communityPost.findUnique({ where: { id: data.postId } });
    if (!post) return missing();
    if (post.userId !== req.user!.id) return deny();
    if (data.operation === 'delete') { await tx.communityPost.delete({ where: { id: post.id } }); return { id: post.id, deleted: true }; }
    return tx.communityPost.update({ where: { id: post.id }, data: { text: data.text, mediaId: data.mediaId }, include: postInclude(req.user!.id) });
  });
  res.status(data.operation === 'create' ? 201 : 200).json(result);
});
router.post('/actions/manage_following', async (req, res) => {
  const data = z.object({ userId: id, following: z.boolean() }).parse(req.body);
  if (data.userId === req.user!.id) throw new AppError(400, 'امکان دنبال‌کردن خودتان نیست');
  const target = await prisma.user.findUnique({ where: { id: data.userId } });
  if (!target || target.isBanned) return missing();
  const where = { userId: req.user!.id, targetId: data.userId };
  if (data.following) await prisma.communityFollow.upsert({ where: { userId_targetId: where }, update: {}, create: where });
  else await prisma.communityFollow.deleteMany({ where });
  res.json({ userId: data.userId, following: data.following });
});
router.post('/actions/interact', async (req, res) => {
  const data = z.object({ operation: z.enum(['like', 'save', 'comment', 'delete_comment']), postId: id, active: z.boolean().optional(), text: text.optional(), commentId: id.optional() }).parse(req.body);
  const post = await prisma.communityPost.findFirst({ where: { id: data.postId, user: { isBanned: false } } });
  if (!post) return missing();
  const key = { userId: req.user!.id, postId: post.id };
  if (data.operation === 'like' || data.operation === 'save') {
    if (data.active === undefined) throw new AppError(400, 'وضعیت انتخاب نشده است');
    if (data.operation === 'like') {
      if (data.active) await prisma.communityReaction.upsert({ where: { userId_postId: key }, update: {}, create: key });
      else await prisma.communityReaction.deleteMany({ where: key });
    } else {
      if (data.active) await prisma.communityBookmark.upsert({ where: { userId_postId: key }, update: {}, create: key });
      else await prisma.communityBookmark.deleteMany({ where: key });
    }
    return res.json({ active: data.active });
  }
  if (data.operation === 'comment') {
    if (!data.text) throw new AppError(400, 'متن نظر را وارد کنید');
    return res.status(201).json(await prisma.communityComment.create({ data: { ...key, text: data.text }, include: { user: { select: publicUser } } }));
  }
  const comment = await prisma.communityComment.findUnique({ where: { id: data.commentId ?? '' } });
  if (!comment || comment.postId !== post.id) return missing();
  if (comment.userId !== req.user!.id) return deny();
  await prisma.communityComment.delete({ where: { id: comment.id } });
  return res.json({ deleted: true, id: comment.id });
});
router.post('/actions/report_content', async (req, res) => {
  const data = z.object({ postId: id.optional(), commentId: id.optional(), reason: z.string().trim().min(3).max(1000) }).refine((v) => Boolean(v.postId) !== Boolean(v.commentId), 'یک پست یا نظر انتخاب کنید').parse(req.body);
  if (data.postId && !await prisma.communityPost.findUnique({ where: { id: data.postId } })) return missing();
  if (data.commentId && !await prisma.communityComment.findUnique({ where: { id: data.commentId } })) return missing();
  res.status(201).json(await prisma.communityReport.create({ data: { ...data, userId: req.user!.id } }));
});
router.patch('/profile', async (req, res) => {
  const data = z.object({ name: z.string().trim().min(1).max(80), bio: z.string().trim().max(500), avatar: z.string().max(2048).nullable() }).parse(req.body);
  if (data.avatar && !/^(https?:\/\/|uploads\/|\/uploads\/)/.test(data.avatar)) throw new AppError(400, 'نشانی تصویر معتبر نیست');
  res.json(await prisma.user.update({ where: { id: req.user!.id }, data, select: publicUser }));
});

const adminInput = z.object({
  operation: z.enum(['users', 'reports', 'audit', 'settings', 'update_profile', 'edit_post', 'delete_post', 'edit_comment', 'delete_comment', 'ban', 'role', 'dismiss_report', 'resolve_report', 'update_settings']),
  targetId: z.string().max(100).optional(), text: text.optional(), name: z.string().trim().min(1).max(80).optional(),
  bio: z.string().max(500).optional(), avatar: z.string().max(2048).nullable().optional(),
  banned: z.boolean().optional(), role: z.enum(['user', 'admin', 'senior_admin']).optional(),
  introduction: z.string().trim().min(1).max(1000).optional(), rules: z.string().trim().min(1).max(5000).optional(),
  page: z.number().int().positive().default(1), q: z.string().max(100).default(''),
});
router.post('/actions/administer_app', async (req, res) => {
  const data = adminInput.parse(req.body);
  const result = await prisma.$transaction(async (tx) => {
    const actor = await tx.user.findUniqueOrThrow({ where: { id: req.user!.id } });
    const level = rank(actor);
    if (!level || actor.isBanned) return deny();
    const { take, skip, page } = paginate(data.page, 20);
    const op = data.operation;
    if (op === 'users') {
      if (level < 2) return deny();
      const where = { name: { contains: data.q, mode: 'insensitive' as const } };
      const items = await tx.user.findMany({ where, take, skip, orderBy: { name: 'asc' }, select: { ...publicUser, isAdmin: true } });
      return paginatedResponse(items.map((u) => ({ ...u, isAdmin: undefined, role: roleOf(u), manageable: rank(u) < level })), await tx.user.count({ where }), page, take);
    }
    if (op === 'reports') {
      const items = await tx.communityReport.findMany({ take, skip, orderBy: { createdAt: 'desc' }, include: { post: { include: { user: { select: publicUser } } }, comment: { include: { user: { select: publicUser } } } } });
      return paginatedResponse(items, await tx.communityReport.count(), page, take);
    }
    if (op === 'audit') {
      if (level !== 3) return deny();
      return paginatedResponse(await tx.communityAudit.findMany({ take, skip, orderBy: { createdAt: 'desc' }, include: { user: { select: publicUser } } }), await tx.communityAudit.count(), page, take);
    }
    if (op === 'settings') {
      if (level !== 3) return deny();
      return await tx.communitySettings.findUnique({ where: { id: 'public' } }) ?? { introduction: 'به جامعهٔ رزآپ خوش آمدید', rules: 'با احترام گفتگو کنید و حریم خصوصی دیگران را رعایت کنید.' };
    }
    let targetId = data.targetId ?? 'public';
    const guard = async (userId: string, minimum: number) => {
      const target = await tx.user.findUnique({ where: { id: userId } });
      if (!target) return missing();
      if (level < minimum || rank(target) >= level || target.id === actor.id) return deny();
      return target;
    };
    if (op === 'update_settings') {
      if (level !== 3) return deny();
      if (!data.introduction || !data.rules) throw new AppError(400, 'معرفی و قوانین را وارد کنید');
      await tx.communitySettings.upsert({ where: { id: 'public' }, update: { introduction: data.introduction, rules: data.rules }, create: { introduction: data.introduction, rules: data.rules } });
    } else if (op === 'update_profile' || op === 'ban' || op === 'role') {
      const target = await guard(targetId, 2);
      if (op === 'role') {
        if (level !== 3 || !data.role || roleOf(target) === 'super_admin') return deny();
        await tx.user.update({ where: { id: target.id }, data: { communityRole: data.role, isAdmin: data.role !== 'user' } });
      } else if (op === 'ban') {
        if (data.banned === undefined) throw new AppError(400, 'وضعیت مسدودی لازم است');
        await tx.user.update({ where: { id: target.id }, data: { isBanned: data.banned } });
        if (data.banned) await tx.session.deleteMany({ where: { userId: target.id } });
      } else {
        if (data.avatar && !/^(https?:\/\/|uploads\/|\/uploads\/)/.test(data.avatar)) throw new AppError(400, 'نشانی تصویر معتبر نیست');
        await tx.user.update({ where: { id: target.id }, data: { name: data.name, avatar: data.avatar, bio: data.bio } });
      }
    } else if (op === 'edit_post' || op === 'delete_post') {
      const post = await tx.communityPost.findUnique({ where: { id: targetId } });
      if (!post) return missing();
      await guard(post.userId, op === 'edit_post' ? 2 : 1);
      if (op === 'edit_post') { if (!data.text) throw new AppError(400, 'متن لازم است'); await tx.communityPost.update({ where: { id: post.id }, data: { text: data.text } }); }
      else await tx.communityPost.delete({ where: { id: post.id } });
    } else if (op === 'edit_comment' || op === 'delete_comment') {
      const comment = await tx.communityComment.findUnique({ where: { id: targetId } });
      if (!comment) return missing();
      await guard(comment.userId, op === 'edit_comment' ? 2 : 1);
      if (op === 'edit_comment') { if (!data.text) throw new AppError(400, 'متن لازم است'); await tx.communityComment.update({ where: { id: comment.id }, data: { text: data.text } }); }
      else await tx.communityComment.delete({ where: { id: comment.id } });
    } else {
      const report = await tx.communityReport.findUnique({ where: { id: targetId }, include: { post: true, comment: true } });
      if (!report) return missing();
      const ownerId = report.post?.userId ?? report.comment?.userId;
      if (ownerId) await guard(ownerId, 1);
      if (op === 'resolve_report') {
        if (report.commentId) await tx.communityComment.deleteMany({ where: { id: report.commentId } });
        else if (report.postId) await tx.communityPost.deleteMany({ where: { id: report.postId } });
      }
      await tx.communityReport.update({ where: { id: report.id }, data: { status: op === 'dismiss_report' ? 'dismissed' : 'resolved' } });
      targetId = report.id;
    }
    await tx.communityAudit.create({ data: { userId: actor.id, action: op, targetId, details: JSON.stringify({ name: data.name, role: data.role, banned: data.banned }) } });
    return { success: true, operation: op, targetId };
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  res.json(result);
});
router.get('/posts/:id/share', async (req, res) => {
  const post = await prisma.communityPost.findFirst({ where: { id: id.parse(req.params.id), user: { isBanned: false } }, include: { user: { select: { name: true } } } });
  if (!post) return missing();
  const base = process.env.APP_PUBLIC_URL?.replace(/\/$/, '') || getPublicBaseUrl();
  res.json({ text: `${post.user.name}\n${post.text}`, path: `community?post=${post.id}`, url: base ? `${base}/community?post=${post.id}` : null });
});
export default router;
