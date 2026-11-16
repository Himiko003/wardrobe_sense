# WARDROBE SENSE — Architecture

## Product

WARDROBE SENSE is an AI-powered personal wardrobe, styling and fashion-commerce platform.

Core loop:

WHAT I OWN
→ HOW I DRESS
→ WHAT I SHOULD WEAR
→ WHAT MY WARDROBE IS MISSING
→ WHAT I COULD BUY
→ PURCHASE
→ WHAT I BOUGHT
→ HOW I USE IT
→ SMARTER FUTURE RECOMMENDATIONS

## System Architecture

Flutter Mobile
        |
        | HTTPS / REST
        v
NestJS + Fastify
        |
        +--------------------+
        |                    |
        v                    v
   PostgreSQL              Redis
        |
      Prisma

Additional services:
- Gemini AI
- Xendit
- Shipping provider
- Object storage
- Background workers

## Architectural Style

The backend is a modular monolith.

We are intentionally not using microservices during the initial product stages.

The system is divided by business domain rather than infrastructure technology.

Primary backend domains:

- auth
- users
- onboarding
- wardrobe
- outfits
- styling
- recommendations
- ai
- catalog
- inventory
- wishlist
- cart
- checkout
- payments
- orders
- shipping
- reviews
- promotions
- analytics
- notifications
- media
- admin

## Mobile Architecture

Widget
→ Riverpod Notifier
→ Repository
→ Remote / Local Data Source

The UI does not directly access databases, HTTP clients or AI providers.

Riverpod is used for:

- application state
- dependency injection
- repository wiring
- service wiring
- async state

go_router is used for:

- nested navigation
- shell navigation
- redirects
- future deep links

Drift is the local operational/cache database.

PostgreSQL remains authoritative for commerce.

## Backend Architecture

HTTP Controller
→ Application Service
→ Domain Service
→ Repository
→ Prisma

Controllers do not contain database queries.

Commerce calculations are server-authoritative.

## AI Architecture

Flutter
→ Backend AI API
→ ContextBuilder
→ deterministic recommendation services
→ GeminiAIService
→ validated structured output

AI is an enhancement to deterministic logic, not the application's source of truth.

## Recommendation Architecture

Recommendation pipeline:

Context
→ Candidate Generation
→ Hard Filtering
→ Feature Scoring
→ Diversification
→ Optional AI Reasoning / Explanation

Factors may include:

- style compatibility
- color compatibility
- occasion compatibility
- weather compatibility
- personal preference
- recent wear
- wardrobe diversity
- wardrobe gap value
- budget
- duplicate penalty

## Commerce Authority

The backend is authoritative for:

- prices
- inventory
- promotions
- shipping
- cart validation
- checkout totals
- payment status
- order state

The mobile client must never be trusted for these values.

## Offline Architecture

Wardrobe features are designed to remain useful offline.

Flutter
→ Repository
→ Drift

Synchronizable data may later use:

- local mutation state
- server timestamps
- reconciliation
- retry queues

Checkout/payment/order operations always require server validation.

## Phase 1 Runtime

Local development:

Flutter
→ localhost:3000
→ NestJS

NestJS
→ localhost:5433
→ Docker PostgreSQL 18

NestJS
→ localhost:6379
→ Docker Redis

Existing host PostgreSQL on port 5432 is intentionally left untouched.

## Health Endpoints

GET /api/v1/health

Liveness:
The process is running.

GET /api/v1/health/ready

Readiness:
PostgreSQL and Redis are available.

## Security Boundaries

Private user wardrobe images:
- private object storage
- authenticated access
- signed URLs where appropriate

Secrets:
- never committed
- never embedded in Flutter
- backend-only for AI/payment providers

## Design Rules

1. UI never accesses databases.
2. UI never calls AI providers directly.
3. UI never owns authoritative commerce calculations.
4. Backend owns commerce state.
5. PostgreSQL is authoritative backend storage.
6. Drift is local/offline/cache storage.
7. AI output is schema validated.
8. Payment state is server verified.
9. Inventory is server authoritative.
10. Orders preserve historical snapshots.
11. Recommendations combine deterministic logic and AI.
12. The product remains useful when AI is unavailable.