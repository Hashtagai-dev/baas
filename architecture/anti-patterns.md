# Anti-patterns

| Don't | Why it breaks | Do instead |
|---|---|---|
| Interpolating column names or operators from the URL | SQL injection | Allowlist from the catalog; parameters for values (`query-to-sql.ts`) |
| Connecting as a superuser for API requests | RLS doesn't apply to superusers/owners | `SET LOCAL ROLE anon/authenticated`; tables owned by another role; `FORCE ROW LEVEL SECURITY` where needed |
| `SECURITY DEFINER` functions without `search_path` set | Privilege escalation | `SET search_path = ''` and schema-qualified names |
| Policies that call slow functions per row | Full scans with function calls | `(select auth.uid())` (evaluated once), indexes on policy columns |
| Session-level `SET ROLE` on pooled connections | The next request inherits the role | `SET LOCAL` inside a transaction |
| Realtime broadcasting all changes to all subscribers | Data leaks | Per-change RLS check as the subscriber |
| Storing OAuth provider secrets in the project database | Readable by SQL users | The auth service's encrypted config |
| One giant `TableEditorPage` | Unreadable | `TableEditorPage` composes `TableList`, `GridToolbar` (filters, sort, insert), `DataGrid` → `CellEditor` per type, `RowDrawer`, `ColumnDialog`, `RlsBanner` |
| A spinner over the data grid | Slow-feeling | Skeleton rows matching the column layout |
