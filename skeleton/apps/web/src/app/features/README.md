# features/

| Folder | Routes | Owns |
|---|---|---|
| `projects/` | `/projects` | Project list and creation |
| `tables/` | `/p/:ref/tables` | Table editor |
| `sql/` | `/p/:ref/sql` | SQL editor |
| `auth/` | `/p/:ref/auth` | Users, providers, policies |
| `storage/` | `/p/:ref/storage` | Buckets and files |
| `functions/` | `/p/:ref/functions` | Functions and logs |
| `logs/` | `/p/:ref/logs` | API, database, auth logs |
| `settings/` | `/p/:ref/settings/*` | Keys, limits, backups, domains |

Each feature has:
- `<feature>.routes.ts`;
- `pages/` (routed screens: data + four states);
- `components/` (presentational);
- `<feature>.service.ts`.

A feature never imports another feature.
