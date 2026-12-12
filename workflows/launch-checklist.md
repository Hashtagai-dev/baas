# Launch checklist

- [ ] RLS test suite: anon, user A, user B, service role across tables, storage and realtime (no leaks).
- [ ] Fuzzing the REST query parser finds no SQL injection (sqlmap + property tests).
- [ ] Project isolation: one project cannot see another's data, files or logs (pentest).
- [ ] Backups restore to a new project; PITR to a timestamp works.
- [ ] Rate limits and resource limits (connections, statement timeout, storage quota) per plan.
- [ ] Key rotation without downtime (old and new JWT secrets accepted during rotation).
- [ ] Every screen has loading, empty, error and content states. Keyboard and contrast are
      checked.
- [ ] Backups with a tested restore. Error tracking, uptime checks and alerts on failed jobs.
- [ ] `guides/security.md` release checklist is done.
