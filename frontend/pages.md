# Screens (studio)

Every screen lists its components (`guides/components.md`) and its states.

| Route | Components | Loading | Empty | Error |
|---|---|---|---|---|
| `/projects` | `ProjectGrid` → `ProjectCard` (name, region, status: provisioning/active/paused, plan), `NewProjectDialog` (name, region, database password generator) | Skeleton cards | "Create your first project" | Provisioning failure with retry |
| `/p/:ref` | `ProjectHome`: `ConnectPanel` (URL, anon key, code snippets per SDK), `UsageTiles` (API requests, DB size, storage, MAU), `GettingStarted` | Skeleton | — | — |
| `/p/:ref/tables` | `SchemaSelect`, `TableList`, `GridToolbar` (filter builder, sort, insert row/column), `DataGrid` (virtual, cell editors per type, FK lookups), `RowDrawer`, `ColumnDialog` (name, type, default, nullable, unique, FK), `RlsBanner` ("RLS enabled, 0 policies: no API access" / "RLS disabled: anyone with the anon key can read and write") | Skeleton rows | "Create a table" + templates | Postgres error with code and hint |
| `/p/:ref/sql` | `SqlEditor` (CodeMirror, autocomplete from catalog, ⌘↵ run selection), `ResultGrid`, `QueryHistory`, `SavedSnippets`, `ExplainView`, `RoleSelect` ("run as: postgres / anon / authenticated user X") | Running indicator with elapsed time + cancel | — | Error with line marker |
| `/p/:ref/auth/policies` | `PolicyList` per table, `PolicyEditor` (template picker, command, roles, USING, WITH CHECK, preview SQL), `PolicyTester` (impersonate a user, run a query) | Skeleton | "No policies on this table" + templates | SQL error inline |
| `/p/:ref/auth/users` | `UserTable` (email, provider, last sign in, confirmed), `UserDrawer` (metadata, sessions, MFA factors, ban, delete), `InviteUserDialog` | Skeleton | "No users yet" | — |
| `/p/:ref/storage` | `BucketList`, `FileBrowser` (folders, upload dropzone, preview, copy URL, signed URL dialog), `BucketPolicies` | Skeleton | "Create a bucket" | Upload errors per file |
| `/p/:ref/functions` | `FunctionList`, `FunctionDetail` (invocations chart, logs tail, secrets, deploy history) | Skeleton | "Deploy with the CLI: hai functions deploy" | — |
| `/p/:ref/logs` | `LogExplorer` (source: api, postgres, auth, storage, realtime, functions; filters; time range), `LogDetail` | Skeleton | "No logs in this range" | — |
