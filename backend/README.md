# backend/

**Read when:** building any of the platform services.

```
apps/gateway/        project resolution, keys, JWT verify, rate limits, routing, CORS
apps/data-api/src/
├── catalog/         load + cache the schema (pg-meta), reload on NOTIFY
├── query/           query string → SQL (examples/query-to-sql.ts), embedding, writes, RPC
└── execute/         pooled connection → BEGIN; SET LOCAL ROLE; set_config(claims); run; COMMIT
apps/auth/src/       signup, password, OTP/magic link, OAuth (PKCE), sessions + rotating refresh tokens, MFA, admin
apps/storage/src/    objects API (checks RLS by running the SQL as the user), S3 streaming, TUS, signed URLs, transforms
apps/realtime/src/   replication consumer, subscription registry, per-change RLS check, broadcast, presence
apps/functions/      deploy (bundle), run in isolates, logs
apps/control-plane/  provision projects (create database, run data/schema.sql, generate keys), limits, backups
```

## Examples (the hard parts; type-checked and tested)

| File | Shows |
|---|---|
| `modules/data-api/examples/query-to-sql.ts` | PostgREST-style filters → parameterized SQL with catalog allowlists |
| `../data/schema.sql` | Roles, `auth.uid()`/`auth.jwt()`, RLS on by default (event trigger), storage objects with policies, an example table with owner policies |
