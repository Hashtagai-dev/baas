# apps/data-api

The auto-generated REST API. Behaviour in the Blueprint's `architecture/decisions/001-data-api.md`.

| Folder | Does |
|---|---|
| `catalog/` | Load tables, columns, keys, functions; cache; reload on NOTIFY |
| `query/` | `select.ts` (from `backend/modules/data-api/examples/query-to-sql.ts`), `embed.ts`, `mutate.ts`, `rpc.ts` |
| `execute/` | Transaction with role + claims; error mapping |

**Tests:** a property-based fuzzer for the query parser; a snapshot of the generated SQL per
grammar feature; RLS integration tests (`skills/rls-test`).
