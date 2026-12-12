# 001: The auto-generated REST API

**Status:** accepted

- **Catalog:**
  - `pg-meta` reads the tables, the columns, the types, the primary keys, the foreign keys and
    the functions of the exposed schemas;
  - cached;
  - reloaded on `NOTIFY pgrst, 'reload schema'` (sent by an event trigger on DDL).
- **Read:** `GET /rest/v1/<table>?<filters>` → `buildSelect`
  (`examples/query-to-sql.ts`):
  - the filters (`eq`, `neq`, `gt`, `gte`, `lt`, `lte`, `like`, `ilike`, `in`, `is`, `not.`);
  - `or=()` / `and=()`;
  - `select=` columns;
  - `order=`;
  - `limit/offset` (or the `Range` header).
  **Embedding** (`select=*,author:users(name)`) follows the foreign keys from the catalog → a
  lateral subquery with `json_agg`.
- **Write:**
  - `POST` (insert; `Prefer: resolution=merge-duplicates` for upsert);
  - `PATCH` (update with the filters — **refuse without filters** unless `Prefer:
    allow-unfiltered`);
  - `DELETE` (same);
  - `Prefer: return=representation` returns the rows.
- **RPC:** `POST /rest/v1/rpc/<function>` with named arguments from the JSON body; only
  functions in the exposed schemas; `GET` allowed for `STABLE`/`IMMUTABLE` functions.
- **Counts:** `Prefer: count=exact|planned|estimated` → the `Content-Range` header.
- **Errors:** Postgres error codes mapped to HTTP (`23505` → 409, `42501` → 403, `PGRST`-style
  codes for parse errors) with `{ code, message, details, hint }`.
- **OpenAPI:** generated from the catalog for the studio's API docs and the SDK type
  generation (`hai gen types`).
