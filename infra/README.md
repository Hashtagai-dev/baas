# infra/

General rules are in `guides/deploy.md`.

| Process | Notes |
|---|---|
| `studio` | SPA |
| `gateway` | Edge; TLS; per-project routing by subdomain (`<ref>.your-baas.dev`) |
| `data-api`, `auth`, `storage`, `realtime`, `functions` | Stateless (realtime has per-node connections + Redis); scale independently |
| `control-plane` | Provisioning workflows |
| Postgres | **Per project:** a dedicated instance/container for paid plans; a shared cluster with one database per project for free plans |
| Connection pooler | **PgBouncer/Supavisor** in transaction mode in front of each database (`SET LOCAL` is compatible) |

- **Self-hosted:** one `docker compose` with all services + one Postgres; the keys generated
  by a setup script.
- **Backups:**
  - nightly `pg_dump` (small) or base backups + WAL archiving (PITR) for paid plans;
  - a restore into a new project tested weekly.
- **Limits per plan:**
  - the connections;
  - the database size;
  - storage;
  - egress;
  - the functions invocations;
  - realtime connections/messages;
  - enforced in the gateway and the control plane.
- **Pausing:** free projects inactive for 7 days are paused (the database stopped); resumed on
  demand.
- **Monitoring per project:**
  - the request rate/latency/errors;
  - the database CPU/connections/slow queries;
  - the replication slot lag;
  - the storage usage.
