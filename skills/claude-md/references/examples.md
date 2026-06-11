# CLAUDE.md — Worked Examples

Three complete examples to adapt. Each obeys the core rules: under ~200 lines, WHY/WHAT/HOW order, non-default conventions only, progressive disclosure for anything detailed.

## Table of contents
1. Single-project CLAUDE.md
2. Monorepo — root + child files
3. API-integration project

---

## 1. Single-project CLAUDE.md

A typical web app. Notice it leads with one line of context, lists only the commands Claude actually runs, maps the directories, and states just the conventions Claude couldn't guess.

````markdown
# Acme Dashboard

Internal analytics dashboard. React + Vite frontend, Express API, Postgres.

## Commands
```bash
npm run dev       # Vite dev server + API on :3000
npm run test      # Vitest
npm run build     # Production build
npm run lint      # ESLint + Prettier check
```

## Project Structure
```
src/
  routes/         # Express API endpoints
  components/     # React components
  stores/         # Zustand state stores
  lib/            # Shared utilities
tests/            # Vitest specs
```

## Conventions
- Use Zustand for state management, never Redux or Context for app state
- All API responses use the `{ success, data, error }` shape
- Database migrations go in src/database/migrations/ (run via `npm run migrate`)
- IMPORTANT: run `npm run sync-pricing` before any build — the build reads
  generated pricing data that is gitignored

## Reference Documents
### API Architecture — `@docs/api-architecture.md`
**Read when:** Adding or modifying API endpoints
Route patterns, request/response shapes, auth middleware
````

---

## 2. Monorepo — root + child files

In a monorepo, shared conventions live in the root; service-specific context lives in child directories that Claude loads when working there.

### `./CLAUDE.md` (root — committed)

````markdown
# TurboDocx

SaaS document-automation platform. TypeScript monorepo:
backend (Express), frontend (React), docs (Docusaurus), shared SDKs.

## Commands (run from repo root)
```bash
npm run dev       # All services in watch mode
npm run test      # Full test suite
npm run build     # Build all packages
```

## Workspace Layout
```
packages/
  backend/        # Express API     (see packages/backend/CLAUDE.md)
  frontend/       # React app       (see packages/frontend/CLAUDE.md)
  docs/           # Docusaurus site
  sdk/            # Published TypeScript SDK
```

## Shared Conventions
- Branch naming: feat/JIRA-123-description
- All packages use the workspace tsconfig; don't add per-package compiler flags
- Commits follow Conventional Commits (feat:, fix:, chore:, …)

## Reference Documents
### Deployment Playbook — `@docs/DEPLOYMENT.md`
**Read when:** Releasing or rolling back any package
### Content SEO SOP — `@docs/CONTENT-SEO-SOP.md`
**Read when:** Creating or editing ANY content/marketing page
````

### `packages/backend/CLAUDE.md` (child — committed)

````markdown
# Backend (Express API)

REST API for TurboDocx. Express + Objection.js (ORM) on MySQL.

## Conventions
- Migrations go in src/database/migrations/ — never edit a shipped migration,
  add a new one
- Business logic lives in src/handlers/; keep route files thin
- All endpoints return `{ success, data, error }`

## Reference Documents
### API Architecture — `@./docs/api-architecture.md`
**Read when:** Adding or modifying endpoints
Route patterns, request/response shapes, auth middleware
````

### `packages/frontend/CLAUDE.md` (child — committed)

````markdown
# Frontend (React)

## Conventions
- Use Zustand stores for state, never Redux
- Components are function components with hooks; no class components
- Co-locate component styles; no global CSS except the design-token sheet
````

---

## 3. API-integration project

The point of this one: document the conventions *around* the API (auth, errors, retries, webhooks), and link out for the API reference itself.

````markdown
# Invoice Sync Service

Node worker that syncs invoices between our DB and the TurboDocx API.

## Commands
```bash
npm run dev       # Run worker locally against staging
npm run test      # Jest
```

## API Integrations
- TurboDocx API: REST, Bearer token auth, base URL in TURBODOCX_API_URL
  - SDK: @turbodocx/sdk (TypeScript) — always prefer the SDK over raw fetch
  - Docs: https://docs.turbodocx.com/API
  - Webhooks: POST to /webhooks/turbodocx, verify the X-Signature header

## Error Handling Conventions
- All external API calls wrapped in try/catch
- Retry transient errors (429, 503) with exponential backoff
- Log API errors to the structured logger — never swallow silently
- Return a standardized error shape: { code, message, retryable }

## Reference Documents
### Webhook Verification — `@docs/webhooks.md`
**Read when:** Touching any /webhooks/ handler
Signature scheme, replay protection, retry semantics
````

---

## Adapting these

- Delete any section that doesn't apply — an empty Conventions section is worse than none.
- Replace every value with the project's real commands, paths, and rules; don't ship the placeholders.
- Re-run the "test for every line": if a line wouldn't prevent a mistake, cut it.
- Push anything long or detailed into `@imports`, `.claude/rules/`, or `docs/` with a "Read when" trigger rather than inlining it.
