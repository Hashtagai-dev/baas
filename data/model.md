# Data model

Two levels:

**Control plane** (the platform's own database): `organizations`, `members`, `projects`
(`ref`, region, plan, status, db host, secrets in the KMS), `api_keys`, `usage_daily`,
`audit_log`.

**Each project database** (what `data/schema.sql` shows):

```
auth.users 1─* auth.sessions 1─* auth.refresh_tokens · auth.identities (OAuth) · auth.mfa_factors
storage.buckets 1─* storage.objects (RLS)
public.* — the developer's tables, with RLS
```

| Entity | Key fields | Rules |
|---|---|---|
| **auth.users** | `id`, `email`, `phone`, `encrypted_password`, `email_confirmed_at`, `raw_app_meta_data` (roles, provider — only the server writes), `raw_user_meta_data` (the user can write), `banned_until`, `is_anonymous` | |
| **auth.refresh_tokens** | `token_hash`, `session_id`, `parent`, `revoked`, `created_at` | Rotation chain |
| **storage.buckets** | `id`, `public`, `file_size_limit`, `allowed_mime_types` | |
| **storage.objects** | `bucket_id`, `name` (path), `owner`, `metadata` (size, mime, etag), `created_at` | Unique `(bucket_id, name)`; RLS |
