# skeleton/

The folder tree of the **project you will create**, with the README of each folder at the same
path (`skeleton/apps/api/README.md` → `apps/api/README.md`). `PROJECT_README.md` becomes the
root `README.md`. Skill: `folder-readmes`.

The default stack is shown. For other stacks, keep the same folders and rules
(`start/stack.md` maps them).

```
<project>/
├── README.md                    ← PROJECT_README.md
├── apps/
│   ├── studio/                  Angular 20+: projects, table editor, SQL editor, auth users, storage browser, logs, settings
│   ├── gateway/                 one entry: API keys → routes to data-api, auth, storage, realtime, functions
│   ├── data-api/                REST over the project database (PostgREST-like)
│   ├── auth/                    users, sessions, JWT, OAuth, MFA
│   ├── storage/                 buckets, objects, signed URLs, image transforms
│   ├── realtime/                WebSocket: postgres changes, broadcast, presence
│   ├── functions/               runtime for user functions (isolates)
│   └── control-plane/           create/delete projects, keys, limits, backups, billing hooks
├── packages/
│   ├── sdk-js/                  client SDK
│   ├── pg-meta/                 read the catalog: tables, columns, relations, policies, functions
│   ├── shared/
│   └── db/                      control-plane schema
├── e2e/
├── infra/
└── specs/
```
