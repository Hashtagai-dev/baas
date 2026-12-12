# 003: Realtime

**Status:** accepted

- **Postgres changes:**
  - a publication `realtime` with the tables the developer enables;
  - the realtime service consumes logical replication (`pgoutput`) through a replication slot
    per project;
  - the slot lag monitored (an unconsumed slot fills the disk: alert and drop after a limit).
- **Authorization per change:**
  - for each subscriber whose filter matches (`table`, `event`, `filter: 'room_id=eq.5'`), run
    `SELECT 1 FROM <table> WHERE <pk> = $1` **as that subscriber** (the role + claims) — batched
    per change;
  - only the ones who can see the row receive it.
  - DELETE events carry only the primary key (the row is gone; RLS can't be evaluated) unless
    `REPLICA IDENTITY FULL` and the developer opts in.
- **Broadcast:**
  - client-to-client messages on a channel;
  - authorization via the policies on a `realtime.messages` table (who can send/receive on
    which topics).
- **Presence:**
  - each client tracks a state (`{ user, online_at }`);
  - the server merges and syncs the diffs (CRDT-like map per channel);
  - multi-node via Redis/PG pub-sub.
- **Protocol:** WebSocket with join/leave/heartbeat, the access token refresh on the open
  connection, a reconnect with backoff in the SDK.
