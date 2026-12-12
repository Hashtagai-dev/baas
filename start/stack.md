# Stack: what can be used, and when

## Default: Node services around PostgreSQL

| Part | Choice | Notes |
|---|---|---|
| Studio | **Angular 20+** | Table grid (virtual), SQL editor (CodeMirror 6 + SQL autocomplete from the catalog) |
| Gateway | Node (Fastify) or **Kong/Envoy** | API key → project → service routing; rate limits |
| Data API | Node (Fastify) building SQL from the catalog, or **PostgREST** itself (Haskell, proven) | `decisions/001` |
| Auth | Node service (own) or **GoTrue** (Supabase's, Go) | JWT (HS256 per project, or asymmetric with JWKS) |
| Storage | Node + S3-compatible backend; **imgproxy** for transforms | Metadata + policies in Postgres |
| Realtime | Node/Elixir WebSocket reading **logical replication** (`pgoutput`) | `decisions/003` |
| Functions | **Deno** (isolates, TypeScript, permission flags) or Node in Firecracker/gVisor sandboxes | |
| DB | **PostgreSQL 16** per project + `pgvector`, `pg_cron`, `pg_net` extensions | |

## Track B: Next.js studio

Next.js 15+ (Supabase Studio's stack). Same services.

## Other options

| Option | Notes |
|---|---|
| PocketBase-style (Go + SQLite, one binary) | Tiny deployments, rules as expressions instead of RLS |
| Appwrite-style (collections over MariaDB, many services) | Document-like API instead of SQL |
| Hasura / PostGraphile | GraphQL over Postgres |

## Not recommended

| Option | Why |
|---|---|
| Building authorization in the API layer only | Every new endpoint is a chance to forget a check; RLS covers all paths |
| One shared database with a `project_id` column for tenant data | One bad query leaks across customers; noisy neighbours |
| Polling tables for realtime | Load and latency; use logical replication |
