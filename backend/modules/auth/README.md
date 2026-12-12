# auth module

**Owns:** the `auth` schema. See `decisions/002-auth-and-rls.md` and `architecture/security.md`.

- **Access token claims:** `sub`, `role`, `email`, `aal`, `session_id`, `app_metadata`, `user_metadata`, `exp` (1 h).
- **Refresh:**
  - exchange a refresh token → a new pair;
  - the old one marked revoked with `parent_id` linking;
  - a revoked token presented again → revoke the whole session (theft detection).
- **Hooks** (optional): a custom access-token hook (a Postgres function) to add claims such as the team ids.
