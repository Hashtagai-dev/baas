# References

What was studied to write this Blueprint, and what was taken. No code was copied.

| Source | Taken |
|---|---|
| [supabase/supabase](https://github.com/supabase/supabase) | Architecture around Postgres (gateway, PostgREST, GoTrue, storage, realtime, edge functions), anon/service keys as JWTs, `auth.uid()`/`auth.jwt()` helpers in policies, storage objects as rows with RLS, realtime authorization via RLS, studio features |
| [PostgREST](https://postgrest.org) | Query string grammar (`eq.`, `in.()`, `or=()`, `order=`, `select=` with embedding), role switching with `request.jwt.claims`, `Prefer` headers, `Content-Range` |
| [appwrite/appwrite](https://github.com/appwrite/appwrite) | Permissions model per document/file, many SDK platforms, functions runtimes |
| [pocketbase/pocketbase](https://github.com/pocketbase/pocketbase) | Single-binary simplicity, API rules as filter expressions, realtime via SSE |
| PostgreSQL docs | Row Level Security, `SET LOCAL`, logical replication, `SECURITY DEFINER` hardening |
