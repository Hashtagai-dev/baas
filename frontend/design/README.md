# Design

The tokens and general rules are in `guides/frontend.md`. This product's specifics:

- **A developer tool:**
  - dense;
  - dark theme first-class;
  - monospace for SQL, keys, ids, JSON;
  - copy buttons everywhere.
- **Danger is explicit:**
  - RLS-off tables get a red "Unrestricted" badge;
  - the service key hidden by default with a warning on reveal;
  - destructive SQL (DROP, TRUNCATE, DELETE without WHERE) needs a confirmation with the
    statement shown.
- **Data grid:** type icons in the headers, NULL shown as a grey `NULL`, JSON cells
  expandable, the foreign keys as links.
- **Status colours:** provisioning (blue, animated), healthy (green), paused (grey), issues
  (amber/red) — always with the text.
