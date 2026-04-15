# batched_work.md
## Book Journey Social Reading App — Engineering Execution Plan (v1)

---

# 0. EXECUTION PHILOSOPHY (READ FIRST)

This system must be built with:

## Core engineering principles
- **Event-driven architecture (not request-driven for social features)**
- **Real-time via WebSockets (not polling)**
- **Strict separation of concerns (Clean Architecture)**
- **Database simplicity first (PostgreSQL is enough for years)**
- **Media offloaded to object storage (never DB blobs)**
- **Feature modularization (each feature is isolated)**
- **Client is dumb, server is authoritative**

---

## Scaling philosophy (important)

At 10k–100k users:

You will NOT scale by:
- overengineering microservices
- premature Kubernetes complexity
- unnecessary distributed systems

You WILL scale by:
- proper indexing
- caching (Redis)
- WebSocket fanout strategy
- clean schema design
- stateless backend services

---

# TECH STACK (LOCKED)

## Mobile / Web
- Flutter (iOS / Android / Web)
- Bloc (flutter_bloc)
- go_router (deep linking)

## Backend
- Node.js (NestJS preferred)
- PostgreSQL (primary DB)
- Redis (real-time + caching + pub/sub)
- WebSockets (Socket.io or WS)
- S3-compatible storage (images + voice)

---

# BATCH 1 — FOUNDATION (AUTH + CORE INFRA)

## 🧠 CODEx (Engineering)

### Backend
Build:
- NestJS project structure
- PostgreSQL connection (via Prisma or TypeORM)
- Redis connection layer
- WebSocket gateway scaffold

Auth system:
- OAuth (Apple, Google)
- JWT session tokens
- refresh token strategy (httpOnly cookies preferred for web)

Core modules:
- users
- health
- config

### Flutter
- Base architecture:
  - core/
  - features/
  - shared/
- Setup:
  - Bloc base pattern
  - API client (Dio recommended)
  - env config system
- Routing:
  - go_router scaffold

---

## Architecture guidance

- Backend must be **modular monolith**
- Keep services separated by domain, not infrastructure
- Avoid early microservices
- Use dependency injection everywhere

---

## 🎨 CLAUDE (UI/UX)

- Define design system:
  - typography scale
  - neutral + soft aesthetic baseline
- Define:
  - onboarding flow
  - login screen UX
- Establish “calm outside, magical inside books” rule

---

# BATCH 2 — USER SYSTEM + AUTH EXPERIENCE

## 🧠 CODEx

### Backend
- user schema:
  - id, email, name, avatar
- auth endpoints:
  - login OAuth callback
  - token refresh
- session persistence

### Flutter
- login flow (minimal friction)
- auth state Bloc
- secure storage token handling

---

## Architecture guidance

- JWT verification middleware globally
- NEVER trust client visibility rules
- central auth guard on all endpoints

---

## 🎨 CLAUDE

- design onboarding:
  - “reader-first identity”
- profile UI:
  - minimal, emotional stats placeholders
- avoid social pressure UX patterns

---

# BATCH 3 — BOOK SYSTEM (CORE DATA LAYER)

## 🧠 CODEx

### Backend
Book model:
- id
- title
- author
- cover
- has_chapters (boolean)

Chapter model:
- id
- book_id
- number
- title
- page_start/page_end (optional)

APIs:
- search books
- get book detail

Fallback logic:
- if no chapters → book-level journey node

### Flutter
- book search screen
- book detail screen
- “start journey” action

---

## Architecture guidance

- Books should be **read-heavy cache candidates**
- Use Redis caching for:
  - book metadata
  - popular books
- paginate everything

---

## 🎨 CLAUDE

- design:
  - calm library UI
  - book detail minimal layout
- transition into journey mode (important UX moment)

---

# BATCH 4 — CHAPTER THOUGHT SYSTEM (CORE ENGINE)

## 🧠 CODEx

### Backend
ChapterThought schema:
- id
- user_id
- book_id
- chapter_id (nullable)
- page_number (nullable)
- text
- media[]
- highlights[]
- visibility_type
- visibility_targets (jsonb)
- created_at

Media system:
- upload to S3
- signed URLs

APIs:
- create thought
- fetch thoughts by book/chapter
- fetch by visibility rules

### Flutter
- thought composer:
  - text input
  - image upload
  - voice record stub
  - highlight selector

---

## Architecture guidance

- Thoughts are WRITE HEAVY → optimize insert path
- Index strategy:
  - (book_id, chapter_id)
  - (user_id)
- NEVER join media on hot path → lazy load

---

## 🎨 CLAUDE

- design:
  - ChapterThought card system
  - highlight UX system
  - attachment UX (image/voice)
- emotional tagging UI system

---

# BATCH 5 — JOURNEY SYSTEM (CONSTELLATION CORE)

## 🧠 CODEx

- Build journey graph:
  - book → nodes (chapters or book node)
- Flutter rendering:
  - node-based UI
  - animated transitions between nodes
- Bloc state:
  - current chapter state
  - reading progress

---

## Architecture guidance

- This is a CLIENT-SIDE HEAVY FEATURE
- backend only provides structure
- rendering should be cached locally where possible

---

## 🎨 CLAUDE

- design:
  - constellation map system
  - chapter node states:
    - unread
    - current
    - completed
- animations:
  - travel path animation
  - star activation effects

---

# BATCH 6 — BOOK CLUBS (V1 REQUIRED)

## 🧠 CODEx

- book_clubs table
- members table
- roles system

APIs:
- create club
- join club
- assign book
- fetch club context

Thought filtering:
- enforce visibility server-side

---

## Architecture guidance

- clubs are **ACL (access control layer)**
- never rely on client filtering
- precompute membership maps in Redis for speed

---

## 🎨 CLAUDE

- design:
  - book club hub
  - member presence UI
  - shared reading entry point

---

# BATCH 7 — LIVE READING ROOMS (REAL-TIME CORE)

## 🧠 CODEx

WebSockets system:

Events:
- join_room
- leave_room
- thought_created
- chapter_changed
- presence_update

Use Redis pub/sub for scaling sockets horizontally.

---

## Architecture guidance

- WebSockets must be:
  - stateless
  - horizontally scalable
- Redis is REQUIRED for fanout
- DO NOT store session state in memory only

---

## 🎨 CLAUDE

- design:
  - live reading UI
  - presence indicators
  - subtle real-time motion system

---

# BATCH 8 — SPOILER SYSTEM

## 🧠 CODEx

Add to ChapterThought:
- page_number
- chapter_id

Spoiler logic:
- server filters based on user progress
- client applies blur layer

Modes:
- spoiler_free = ON/OFF

---

## Architecture guidance

- server is authority for spoilers
- NEVER rely on client-only hiding
- enforce filtering at query level

---

## 🎨 CLAUDE

- design:
  - blur system UX
  - reveal interaction animation
  - spoiler toggle control

---

# BATCH 9 — ACHIEVEMENTS SYSTEM

## 🧠 CODEx

Tables:
- achievements (config-driven)
- user_achievements

Trigger system:
- event-based:
  - thought_created
  - book_completed

Use lightweight event emitter internally.

---

## Architecture guidance

- achievements MUST NOT block main flow
- run asynchronously
- consider queue (BullMQ optional later)

---

## 🎨 CLAUDE

- design:
  - achievement unlock modal
  - progress UI
  - badge system aesthetics

---

# BATCH 10 — SUBSCRIPTION + THEMES

## 🧠 CODEx

Stripe integration:
- subscription tiers
- feature flags per user

Theme system:
- JSON-based theme config
- stored per user

---

## Architecture guidance

- feature gating must be server-side enforced
- NEVER trust client entitlement state

---

## 🎨 CLAUDE

- design:
  - theme marketplace
  - constellation skins
  - premium upgrade UX

---

# BATCH 11 — BOOK INGESTION TOOL (CRITICAL INTERNAL SYSTEM)

## 🧠 CODEx

Admin system:
- upload book TOC images
- vision LLM extraction pipeline
- manual correction UI

Flow:
1. image upload
2. vision extraction
3. validation step
4. save chapters

---

## Architecture guidance

- treat ingestion as **offline pipeline**
- NEVER block main app on ingestion failures
- queue-based processing optional later

---

## 🎨 CLAUDE

- design:
  - admin dashboard
  - chapter correction UI
  - ingestion workflow UX

---

# BATCH 12 — POLISH + SCALING HARDENING

## 🧠 CODEx

- Redis caching layer expansion
- DB indexing review
- WebSocket scaling optimization
- logging + monitoring
- rate limiting

---

## Architecture guidance

- optimize HOT PATHS:
  - fetch thoughts
  - live rooms
- everything else can be lazy loaded
- use pagination everywhere

---

## 🎨 CLAUDE

- design:
  - micro-interactions polish pass
  - motion consistency system
  - global design system cleanup

---

# FINAL SYSTEM INSIGHT

This app succeeds if:

> The reading experience feels like a **shared emotional journey through time**, not a content platform.

The engineering must support:
- real-time social context
- structured reading navigation
- extremely low-friction expression

While maintaining:
- cost efficiency
- simple backend architecture
- strong client-side UX performance

---