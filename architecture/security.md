# Security model

The baseline is in `guides/security.md`.

## Layers

1. **Gateway:**
   - the API key and JWT verification;
   - rate limits per IP and per key;
   - the request size limits;
   - CORS per project.
2. **Database roles:**
   - `anon` and `authenticated` have only the grants the project gives (default: USAGE on
     `public`, the table privileges on new tables, RLS on);
   - `service_role` bypasses RLS.
3. **RLS policies:**
   - written by the project developer;
   - the studio provides templates ("users can read their own rows", "public read", "team
     members").
4. **Statement timeouts and limits:**
   - `statement_timeout` per role (anon 3 s, authenticated 8 s);
   - the max rows per response;
   - the connection pool per project.

## Auth service

- **Passwords:** argon2id; breached-password check (k-anonymity API) optional.
- **Refresh tokens:**
  - rotating;
  - reuse detection (a reused token revokes the family);
  - the access tokens short (1 h).
- **Email confirmation, magic links, OTP:** single-use, expiring, rate-limited per address and
  IP.
- **OAuth:**
  - PKCE;
  - `state` and `nonce`;
  - the redirect URLs allowlisted per project.
- **MFA:** TOTP and WebAuthn; the `aal` claim usable in policies (`auth.jwt()->>'aal' =
  'aal2'`).

## Platform

- **Project isolation:** a separate database (or a cluster) per project, separate roles and
  secrets, the storage prefixes per project with the IAM scoped to the service.
- **Functions:**
  - isolates with CPU/memory/time limits;
  - outbound network allowed but private ranges blocked;
  - the secrets injected as env vars, never logged.
- **Studio access:** the platform accounts with 2FA; the org roles; an audit log of the SQL
  run in the studio.
