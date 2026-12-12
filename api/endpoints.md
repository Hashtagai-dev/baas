# Endpoints

Every request carries `apikey: <anon or service key>`; user requests add `Authorization:
Bearer <user JWT>`.

## Data (`/rest/v1`)

| Method & path | Notes |
|---|---|
| `GET /rest/v1/:table?select=&<col>=<op>.<value>&or=()&order=&limit=&offset=` | `Range: 0-19`; `Prefer: count=exact` → `Content-Range` |
| `POST /rest/v1/:table` | Insert (array for bulk); `Prefer: return=representation`, `resolution=merge-duplicates` (upsert), `on_conflict=` |
| `PATCH /rest/v1/:table?<filters>` | Filters required |
| `DELETE /rest/v1/:table?<filters>` | Filters required |
| `POST /rest/v1/rpc/:function` | JSON body = named arguments |
| `GET /rest/v1/` | OpenAPI of the exposed schema |

## Auth (`/auth/v1`)

| Method & path | Notes |
|---|---|
| `POST /signup` · `POST /token?grant_type=password\|refresh_token\|pkce` · `POST /logout` | |
| `POST /otp` (magic link / SMS) · `POST /verify` | |
| `GET /authorize?provider=google&redirect_to=&code_challenge=` · `GET /callback` | OAuth with PKCE |
| `GET /user` · `PUT /user` (email/password/metadata) | |
| `POST /factors` · `POST /factors/:id/challenge` · `POST /factors/:id/verify` | MFA |
| `GET /.well-known/jwks.json` | When asymmetric keys are used |
| Admin (service key): `GET/POST/PUT/DELETE /admin/users` | |

## Storage (`/storage/v1`)

| Method & path | Notes |
|---|---|
| `POST /object/:bucket/:path` (+ resumable via TUS at `/upload/resumable`) · `PUT` (upsert) | Policy `INSERT`/`UPDATE` on `storage.objects` |
| `GET /object/public/:bucket/:path` · `GET /object/authenticated/:bucket/:path` | |
| `POST /object/sign/:bucket/:path` (`{ expiresIn }`) → signed URL | |
| `GET /render/image/public/:bucket/:path?width=&height=&resize=&format=` | Transformations (imgproxy), cached |
| `POST /object/list/:bucket` (`{ prefix, limit, offset }`) · `DELETE /object/:bucket` (`{ prefixes }`) · `POST /object/move` | |

## Realtime (`wss://…/realtime/v1/websocket`)

`phx_join` on `realtime:<topic>` with config `{ postgres_changes: [{ event, schema, table,
filter }], broadcast: { self }, presence: { key } }`; events `postgres_changes`, `broadcast`,
`presence_state`/`presence_diff`; `access_token` message to refresh the JWT.

## Functions (`/functions/v1/:name`)

Any method; the JWT is forwarded; functions use the SDK with the caller's token or the
service key.
