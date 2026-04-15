# project_breakdown.md  
## Book Journey Social Reading App (Working Title)

---

# 1. Overview

This document defines the full technical and product architecture for a cross-platform reading application built in Flutter (iOS, Android, Web).

The app transforms reading into a **shared, chapter-aware or book-level social journey**, where users:
- track books they are reading
- share Chapter Thoughts (reflections, highlights, media, voice notes)
- participate in book clubs
- join live reading rooms
- optionally share thoughts publicly or privately with selected audiences

Core idea:
> Books become interactive emotional journeys, not static reading logs or social feeds.

---

# 2. Product Principles

## 2.1 Reader-first experience
- No social feed in v1
- Reading journey is the primary UI

## 2.2 Journey-based structure
- Books are navigated as a constellation-style path
- Chapters are nodes in a journey
- If no chapters exist → book-level journey

## 2.3 Low cognitive load UI outside books
- Simple dashboard
- Continue reading
- Book clubs

## 2.4 High emotional UI inside books
- immersive constellation / journey experience
- animated transitions
- chapter-based exploration

## 2.5 Real-time social layer
- book clubs + live reading rooms in v1
- WebSockets required for all live features

---

# 3. Core Concepts

## 3.1 Chapter Thought

A Chapter Thought is the core social object.

Supports:
- text reflection
- multiple highlights
- images (multiple)
- voice notes
- tags (emotion, theme)
- page number reference (optional)
- visibility controls

### Visibility options:
- private
- friends
- selected friends
- book club(s)
- public (optional toggle)

---

## 3.2 Book Journey

A book can be:
- chapter-based journey (preferred)
- book-level journey (fallback)

Rule:
> If chapters exist → use chapter nodes  
> If not → all thoughts attach to book-level node

---

## 3.3 Book Club

A Book Club is a persistent social group:
- shared books
- shared reading sessions
- shared visibility context

---

## 3.4 Live Reading Room

Real-time synchronized reading space:
- presence tracking
- live Chapter Thought streaming
- spoiler-free mode

---

# 4. Feature Specification (v1)

## 4.1 Authentication
- OAuth (Apple, Google)
- optional email/password fallback

---

## 4.2 Book System

Books include:
- metadata (title, author, cover)
- optional chapters
- fallback to book-level structure

---

## 4.3 ChapterThought System

Users can:
- create thoughts tied to chapter OR book
- attach media
- highlight text
- assign visibility
- tag emotions/themes

---

## 4.4 Book Clubs (v1)

- create/join clubs
- assign books
- club-based thought visibility
- optional club live reading sessions

---

## 4.5 Live Reading Rooms (v1)

- real-time presence
- chapter synchronization
- WebSocket streaming of thoughts
- spoiler-free mode

---

## 4.6 Spoiler-Free Mode

When ON:
- blur thought content
- show:
  - user
  - chapter/book
  - page number (if available)

When OFF:
- full real-time content visible

---

## 4.7 Achievements System

Fully dynamic system:

Tables:
- achievements
- user_achievements

Tracks:
- books read
- thoughts created
- streaks
- social engagement
- book club activity

---

## 4.8 Subscription System

Premium unlocks:
- theme customization (constellation styles, backgrounds)
- typography customization for thoughts
- voice effects
- analytics dashboard
- cosmetic progression system

---

# 5. Data Model (PostgreSQL)

## Users
- id
- name
- email
- avatar_url

---

## Books
- id
- title
- author
- cover_url
- has_chapters

---

## Chapters
- id
- book_id
- chapter_number
- title
- page_start (optional)
- page_end (optional)

---

## BookClubs
- id
- name
- owner_id

---

## BookClubMembers
- club_id
- user_id
- role

---

## ReadingProgress
- user_id
- book_id
- current_chapter_id
- current_page

---

## ChapterThoughts
- id
- user_id
- book_id
- chapter_id (nullable)
- page_number (nullable)
- text_content
- visibility_type
- visibility_targets (jsonb)
- created_at

---

## ThoughtMedia
- id
- thought_id
- type (image | voice)
- url

---

## Highlights
- id
- thought_id
- text
- start_index
- end_index

---

## Reactions
- id
- user_id
- thought_id
- type

---

## Achievements
- id
- code
- title
- description
- criteria_json

---

## UserAchievements
- user_id
- achievement_id
- progress
- unlocked_at

---

# 6. Backend Architecture

## Stack
- Node.js (NestJS recommended)
- PostgreSQL
- Redis (real-time state + caching)
- WebSockets for live systems
- S3 for media storage

---

## Real-time events

- join_room
- leave_room
- thought_created
- chapter_update
- presence_update
- spoiler_toggle_change

---

# 7. Flutter Frontend Architecture

## Framework
Flutter across iOS / Android / Web

## State Management
Bloc (flutter_bloc)

## Routing
go_router

Deep links:
- /book/:id
- /book/:id/chapter/:chapterId
- /book/:id/thought/:thoughtId
- /club/:clubId/book/:bookId

---

## UI Layers

### Global UI
- home dashboard
- continue reading
- book clubs

### Book Journey UI
- constellation map
- chapter nodes
- animated travel transitions

### Chapter View
- thoughts grouped by visibility
- live updates
- spoiler toggle

---

# 8. Book Data System

## External metadata sources

- Open Library API
- Google Books API

---

## Chapter ingestion system (critical)

Admin tool workflow:

1. Upload image (table of contents)
2. Vision LLM extracts chapters
3. Human review step
4. Save structured chapter data

---

## Fallback rule

If no chapter data:
> Book becomes single-node journey

---

# 9. Spoiler System

Each ChapterThought includes:
- chapter reference OR page number

### Spoiler modes:
- ON: blur future content
- OFF: full visibility

Enforced at:
- API level
- client UI level

---

# 10. Book Clubs

- group-based visibility layer
- shared reading sessions
- optional club chat (future enhancement)

---

# 11. Live Reading Rooms

- real-time synchronization
- chapter-based grouping
- presence indicators
- spoiler-aware streaming

---

# 12. Achievements System

Fully configurable:

### Achievement definition:
- code
- title
- description
- criteria_json

### User progress tracked separately:
- progress value
- unlock timestamp

---

# 13. Subscription System

## Free tier:
- reading
- thoughts
- book clubs
- live rooms

## Premium tier:
- themes (constellation styles)
- typography customization
- media enhancements
- analytics dashboard
- cosmetic upgrades

---

# 14. Security

- OAuth authentication
- server-side visibility enforcement
- media access control
- rate limiting on thought creation

---

# 15. Scaling Considerations

At 10k users:
- PostgreSQL is sufficient
- Redis handles real-time scaling
- S3 handles media storage

Main scaling concerns:
- WebSocket connections
- live room fanout
- media bandwidth

---

# 16. Future Phases

## v2
- AI reading companion
- sentiment analysis
- recommendations
- advanced club chat

## v3
- optional social feed
- creator ecosystem
- public discovery layer

---

# 17. Summary

This app is:

- reader-first
- journey-based
- emotionally expressive
- real-time collaborative
- structured but flexible

It replaces:
- reviews → emotional expression
- feeds → journeys
- posts → chapter-based context

Result:
> A shared emotional map of reading between friends and communities.