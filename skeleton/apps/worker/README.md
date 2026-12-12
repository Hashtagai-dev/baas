# apps/worker

The background job process (pg-boss by default). Same modules as the API, separate entrypoint.

**Jobs** (`src/jobs/`):
- `projects.provision`
- `backups.nightly + PITR (WAL archiving)`
- `storage.transform cache cleanup`
- `functions.deploy`
- `auth.cleanup (expired sessions, unconfirmed users)`
- `usage.meter`

**Rules** (`guides/async-work.md`):
- Jobs are idempotent and receive ids, not whole objects.
- Retries with backoff, then a dead-letter state.
- No personal data in payloads or logs.
