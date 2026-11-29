# AppMuse Starter

This project is the default starter copied into every new AppMuse workspace.

## What is included

- Flutter app with:
  - Riverpod
  - GoRouter
  - Auth flow
  - Theme system
  - Profile screen variants
- Node.js backend with:
  - Express
  - Prisma
  - JWT auth
  - Redis integration
  - Health route

## Expected workflow

1. The starter boots successfully before any AI changes.
2. The AI extends the existing app and backend instead of rewriting the template.
3. New routes, models, screens, and services are added on top of this base.

## Important conventions

- Flutter entry point: `app/lib/main.dart`
- Flutter router: `app/lib/router.dart`
- Flutter shell: `app/lib/screens/main_shell.dart`
- Backend entry point: `backend/src/index.ts`
- Backend app wiring: `backend/src/app.ts`
- Prisma schema: `backend/prisma/schema.prisma`

## Deployment

- Docker Compose: `docker-compose.yml`
- Backend image build: `backend/Dockerfile`
- Guided deployment notes: `deploy-guide.md`

## Known limitations

- **Uploaded images through the hosted proxy need the API key.** `POST /upload`
  stores files under `/uploads/<name>` and returns their URL. When the app
  reaches the backend through the AppMuse proxy (`api.appmuse.dev`), every
  request — including `GET /uploads/<name>` — requires the `X-API-Key` header.
  Plain image widgets (`CachedNetworkImage`, `<img>`) do **not** send custom
  headers, so an avatar rendered directly from its URL returns 401 in that path.
  Options: load the image bytes via the API client (which sets the header) and
  render from memory, or self-host the backend on a public origin and set
  `PUBLIC_BASE_URL` so the returned URL is absolute and served without the proxy.

## Notes for AI edits

- Keep existing auth and profile flows unless the user asks to change them.
- Prefer targeted edits over rewriting template files from scratch.
- Match existing project structure and naming conventions.
