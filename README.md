# WARDROBE SENSE

**Know Your Wardrobe. Dress Smarter. Shop Better.**

WARDROBE SENSE is an AI-powered personal wardrobe, fashion assistant and fashion-commerce platform.

## Core Product Loop

WHAT I OWN
→ HOW I DRESS
→ WHAT I SHOULD WEAR
→ WHAT MY WARDROBE IS MISSING
→ WHAT I COULD BUY
→ PURCHASE
→ WHAT I BOUGHT
→ HOW I USE IT
→ SMARTER FUTURE RECOMMENDATIONS

## Architecture

Flutter Mobile
    ↓
NestJS + Fastify
    ↓
PostgreSQL + Redis
    ↓
Prisma

## Current Foundation

- Flutter 3.47.5
- Dart 3.13.4
- Riverpod 3
- go_router
- Dio
- Drift
- NestJS 12
- Fastify
- TypeScript
- PostgreSQL 18.6
- Redis 8.10.2
- Prisma 7.10.0
- Docker Desktop / WSL2

## Local Services

Backend:
http://localhost:3000

Liveness:
GET /api/v1/health

Readiness:
GET /api/v1/health/ready

Docker PostgreSQL:
127.0.0.1:5433

Docker Redis:
127.0.0.1:6379

The existing Windows PostgreSQL service on port 5432 is intentionally untouched.

## Start Infrastructure

docker compose -f infrastructure\docker\compose.yaml up -d

## Start Backend

cd backend
npm run start:dev

## Start Flutter

cd mobile
flutter run -d web-server

## Engineering Principles

- UI never accesses databases directly.
- UI never calls AI providers directly.
- Backend owns authoritative commerce state.
- PostgreSQL is authoritative backend storage.
- Drift is the mobile offline/local store.
- AI output is schema validated.
- Recommendation logic combines deterministic scoring and AI reasoning.
- Payment state is server verified.
- Inventory is server authoritative.
- Orders preserve historical snapshots.
- The application remains useful when AI is unavailable.

## Documentation

- docs/architecture.md
- docs/security.md
- docs/development-roadmap.md

## Status

Phase 1 — Project Foundation: COMPLETE