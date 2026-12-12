# Workflow: new project from this Blueprint

1. **Questionnaire** (`start/questionnaire.md`). Record the answers in
   `specs/000-foundation/spec.md`.
2. **Foundation:**
   - Pick the stack (`start/stack.md`).
   - Scaffold with the official generators.
   - Copy the skeleton READMEs (skill `folder-readmes`).
   - Set up lint, format, tests, CI and docker compose.
3. **Data:** migrations from `data/schema.sql`, plus a seed with realistic sample data.
4. **Slices, in order.** Each one is a spec, then tasks, then verification (`start/spec-driven.md`):
   1. Control plane: create a project (database + roles + keys).
   2. Data API: REST for tables with filters (+ RLS via JWT claims).
   3. Auth: email/password, JWT, refresh tokens; `auth.uid()` in policies.
   4. Studio: table editor, SQL editor, policy editor.
   5. Storage with policies + signed URLs.
   6. Realtime: postgres changes with RLS, broadcast, presence.
   7. Functions.
   8. OAuth providers, MFA, image transforms, backups/PITR, SDKs for mobile.
5. **Verify each slice:**
   - lint, test, build;
   - open every screen in its four states;
   - test permissions with a second user.
6. Then `launch-checklist.md`.
