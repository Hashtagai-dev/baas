# 002: Auth and Row Level Security

**Status:** accepted

- **The auth service issues the JWTs** signed with the project's secret (HS256) or a key pair
  (ES256 with JWKS — preferred for new projects).
- **Every API request** sets the role and the claims inside its transaction; the helpers read
  them (`data/schema.sql`):
  - `auth.uid()` → the `sub` claim as uuid;
  - `auth.role()` → the `role` claim;
  - `auth.jwt()` → all the claims (jsonb).
- **New tables:**
  - an event trigger enables RLS automatically on `CREATE TABLE` in `public`;
  - the studio shows "RLS enabled, no policies — nobody can access this table via the API"
    until a policy is added.
- **Policy templates in the studio:**
  - owner-only (`owner_id = (select auth.uid())`);
  - public read + owner write;
  - team membership (`EXISTS (SELECT 1 FROM members WHERE team_id = … AND user_id = (select
    auth.uid()))`);
  - authenticated read.
- **The auth tables** live in the `auth` schema (not exposed by the data API); `public.profiles`
  is the recommended place for public user data, filled by a trigger on `auth.users`.
- **Testing policies:** the studio "impersonate user" runs the queries with that user's claims;
  the `rls-test` skill automates a matrix.
