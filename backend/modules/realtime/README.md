# realtime module

**Owns:** realtime. See `decisions/003-realtime.md`.

- **Replication consumer** per project (one slot) → decode the changes → match the subscriptions (table, event, simple filters `col=eq.v`).
- **RLS check:** for the matched subscribers, group by the role + claims → `SELECT pk FROM table WHERE pk = ANY($ids)` as each → deliver to those who see it.
- **Backpressure:** the per-connection queues capped; slow clients are disconnected with a reason.
