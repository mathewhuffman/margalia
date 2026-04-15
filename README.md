# Margalia

Margalia is a reader-first social reading app built as a Flutter client plus a NestJS modular monolith backend.

This repo currently includes the Batch 1 and Batch 2 groundwork:

- `backend/` for NestJS, Prisma, Redis, JWT auth, session persistence, and the live WebSocket scaffold
- `app/` for the Flutter shell, routing, Dio networking, Bloc state, secure token storage, and the reader-first auth/profile flow
- `docker-compose.yml` for local PostgreSQL and Redis

## Quick Start

### Backend

1. Copy `backend/.env.example` to `backend/.env`.
2. Start infrastructure with `docker compose up -d`.
3. Push the schema with `cd backend && npx prisma db push`.
4. Start the API with `cd backend && npm run start:dev`.

The API exposes:

- `GET /api/health`
- `POST /api/auth/oauth/exchange`
- `POST /api/auth/refresh`
- `POST /api/auth/logout`
- `GET /api/users/me`

### Flutter

Run the app with the development environment file:

```bash
cd app
flutter run --dart-define-from-file=env/development.json
```

The Flutter shell includes preview mode plus the current real auth plumbing for Google and Apple provider exchange.

## Auth Setup

Use the step-by-step auth guide in [auth_setup.md](/Users/mathewhuffman/FlutterArena/Margalia/auth_setup.md). It covers:

- backend secrets and provider env vars
- Google Cloud setup for Android, iOS, and server/web
- Apple Developer setup for native iOS and optional web/Android support
- local run commands for backend and Flutter
- the few auth flows that still need extra product work beyond configuration

## Validation

The current foundation was verified with:

- `cd backend && npm run build`
- `cd backend && npm run lint`
- `cd backend && npx prisma generate`
- `cd app && flutter analyze`
- `cd app && flutter test`
