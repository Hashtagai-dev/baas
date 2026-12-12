---
name: rls-test
description: Write and run a Row Level Security test matrix for a BaaS project - for each table, storage bucket and realtime channel, check what anon, the owner, another user, a team member and the service role can select, insert, update and delete, using real JWT claims.
---

# RLS test matrix

1. **Inventory:** the tables in the exposed schemas with their RLS status and policies (`pg_policies`),
   the storage buckets and their policies, the realtime publications.
2. **Personas:** `anon`, `userA`, `userB` (no relation), `teamMember` (if teams), `service_role`.
   Create the users through the auth admin API; get the real JWTs.
3. **For each table × persona × command:**
   - **SELECT:** the rows visible (count and which);
   - **INSERT:** with `owner_id` set to self and to someone else;
   - **UPDATE:** own row, other's row, changing `owner_id`;
   - **DELETE:** own, other's.
   Write the expected result in a table first; run through the REST API (not SQL as postgres).
4. **Storage:** upload/download/list/delete in own and others' folders.
5. **Realtime:** subscribe as userB, change userA's row → no event.
6. **Report:** a matrix with ✓/✗ vs expected; any mismatch is a bug. Keep the script in
   `e2e/rls/` and run it in CI.
