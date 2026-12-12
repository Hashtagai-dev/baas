# Blueprint: baas

A platform that gives app developers a ready backend:
- **projects**, each with its own **PostgreSQL database**;
- an **auto-generated REST API** for every table (filters, ordering, pagination, embedding
  related rows), plus **RPC** for SQL functions;
- **Row Level Security** policies decide who reads and writes which rows, enforced by
  Postgres itself;
- **auth**: email + password, magic links, OTP, OAuth (Google, GitHub, Apple), anonymous users,
  JWTs with refresh tokens, MFA;
- **storage**: buckets, uploads (resumable), image transformations, access policies;
- **realtime**: subscribe to row changes (respecting RLS), broadcast and presence channels;
- **functions**: server-side TypeScript triggered by HTTP, database events or schedules;
- **client SDKs** (JS, Dart, Swift, Kotlin) and an **admin studio** (table editor, SQL editor,
  logs, users).

> **You are the agent.** Read `start/how-to-work.md` once. It says how to read this Blueprint
> without wasting tokens, what you may decide alone and how to verify.

## Start here

| The request is… | Read, in this order |
|---|---|
| **A new BaaS** | `start/questionnaire.md` (ask) → `start/spec-driven.md` → `start/stack.md` → `architecture/` → `skeleton/README.md` → `data/` → `api/` → `backend/` → `frontend/` |
| The auto REST API | `architecture/decisions/001-data-api.md` → `backend/modules/data-api/examples/query-to-sql.ts` |
| Row Level Security and auth | `architecture/decisions/002-auth-and-rls.md` → `data/schema.sql` |
| Realtime | `architecture/decisions/003-realtime.md` |
| Storage | `backend/modules/storage/README.md` |
| Multi-tenant hosting | `infra/README.md` |

Always read `architecture/overview.md` and `architecture/anti-patterns.md` first.

## Map

```
baas/
├── start/          how to work · questionnaire · stack choices · spec-driven process
├── architecture/   overview · anti-patterns · security · references · decisions/
├── data/           data model + PostgreSQL schema
├── api/            endpoints · real-time
├── backend/        module structure · one README per module · examples of the hard parts
├── frontend/       screens with their components and states · design
├── infra/          processes, environments, deploy
├── skeleton/       the folder tree of the project you will create, with a README per folder
├── guides/         shared engineering guides (UI states, queues, data fetching, components…)
├── skills/         tasks the agent can run (installed into .claude/skills)
└── workflows/      new project · launch checklist
```

## Non-negotiable rules

1. **Postgres is the source of truth and the security boundary:** every API request runs as a database role with the user's JWT claims, and RLS policies decide access.
2. **Tables without policies expose nothing** (RLS on by default for new tables; the studio warns about tables with RLS off).
3. **Identifiers in generated SQL come from the catalog, values are parameters.** No string-built SQL from user input.
4. **Service keys bypass RLS and never reach a browser;** anon keys are public by design and only grant the `anon` role.
5. **Realtime only delivers changes the subscriber could SELECT.**
6. **Each project is isolated** (its own database or schema + roles), with resource limits and backups.
7. **Every screen has loading, empty, error and content states** (`guides/ui-states.md`).
8. **Componentize every screen and write human-readable code** (`guides/components.md`):
   - a page composes;
   - repeated items and named UI concepts are components;
   - full names, small functions, no clever one-liners.
9. **If no stack is requested**, use the defaults in `start/stack.md`.
