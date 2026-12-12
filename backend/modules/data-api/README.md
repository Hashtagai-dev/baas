# data-api module

**Owns:** `/rest/v1`. See `decisions/001-data-api.md`.

**Execution per request:**
1. Check out a connection from the project pool.
2. `BEGIN`.
3. `SET LOCAL ROLE <role from JWT>`, `SELECT set_config('request.jwt.claims', $1, true)`, `SET LOCAL statement_timeout`.
4. Run the SQL.
5. `COMMIT` (or `ROLLBACK` on error / for `Prefer: tx=rollback`).

The connection user owns nothing and only has `GRANT anon, authenticated, service_role`.
