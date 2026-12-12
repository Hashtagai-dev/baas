# Overview

```
 SDK / app ──► gateway (apikey: anon or service → project; JWT from auth) ──┬─► data-api ──► SET ROLE authenticated; set request.jwt.claims ──► SQL (RLS)
                                                                            ├─► auth (users, sessions, OAuth)
                                                                            ├─► storage (objects table + RLS, S3)
                                                                            ├─► realtime (WAL → RLS check → WebSocket)
                                                                            └─► functions (isolates; call back via SDK)
 studio ──► control-plane (projects, keys) + pg-meta (catalog) + the same services with the service role
```

## Concepts

| Concept | Meaning |
|---|---|
| **Project** | A database + auth config + storage buckets + functions + keys; a `ref` id and a URL |
| **anon key** | A JWT with `role: anon`, safe to embed in apps |
| **service key** | A JWT with `role: service_role` (bypasses RLS), server-only |
| **User JWT** | Issued by auth after login: `sub` (user id), `role: authenticated`, `email`, `aal`, custom claims |
| **Roles** | Postgres roles `anon`, `authenticated`, `service_role`; the API switches to one per request |
| **Policy** | `CREATE POLICY … USING (owner_id = auth.uid())` — row filters per command |
| **Bucket / object** | Storage containers and files; objects are rows in `storage.objects` with RLS |
| **Channel** | A realtime topic: postgres changes for a table/filter, broadcast messages, presence |

## The request path (data API)

1. The gateway resolves the project from the host/key; verifies the JWT (the project secret).
2. The data API opens a transaction on a pooled connection:
   - `SET LOCAL ROLE <claims.role>`;
   - `set_config('request.jwt.claims', <json>, true)`.
3. Run the generated SQL (`examples/query-to-sql.ts`).
4. Commit; return JSON (with `Content-Range` for counts).
