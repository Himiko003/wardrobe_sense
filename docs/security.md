# WARDROBE SENSE — Security Baseline

## Authentication

Planned production architecture:

- short-lived access tokens
- rotating refresh tokens
- server-side session records
- password hashing with Argon2id
- session revocation
- email verification
- password reset

## Authorization

Every private resource is scoped through the authenticated user.

Never trust a user ID supplied by the mobile client.

Ownership is verified server-side.

## Secrets

Secrets must never exist inside:

- Flutter source code
- committed `.env` files
- Git history
- application logs
- client-visible configuration

Provider credentials belong only on the backend.

## Payments

Flutter never receives payment provider secret keys.

Flow:

Flutter
→ Backend
→ Payment Provider

Payment success is established through provider verification/webhooks.

## Inventory

Inventory is server authoritative.

Client-provided:

- prices
- stock quantities
- totals

are never trusted.

## Idempotency

Idempotency is required for:

- order creation
- payment creation
- payment webhooks
- shipment creation

## File Uploads

User image uploads require:

- MIME validation
- size limits
- image decoding validation
- controlled object keys
- private storage

## Logging

Never log:

- passwords
- access tokens
- refresh tokens
- payment secrets
- raw private wardrobe images
- unnecessary sensitive AI context

## Transport

Production APIs require HTTPS.

## Database

Use:

- foreign keys
- least-privilege credentials
- transactions
- indexes
- controlled migrations
- audit logging for sensitive state changes

## Local Development

Development credentials are isolated from production.

The local PostgreSQL instance is exposed only on:

127.0.0.1:5433

Redis is exposed only on:

127.0.0.1:6379

The existing Windows PostgreSQL service on port 5432 is not modified by the Wardrobe Sense project.

## Environment Separation

Supported environments:

- development
- staging
- production

Production secrets must be managed through a secret-management system rather than committed files.

## Security Roadmap

Future hardening includes:

- rate limiting
- abuse protection
- dependency scanning
- SAST
- secret scanning
- signed uploads
- webhook verification
- session anomaly detection
- audit logging
- security headers
- centralized security monitoring