# <Product name>

<One sentence: which developers build on this backend platform.>

## Run locally

```bash
pnpm install
docker compose -f infra/docker-compose.yml up -d
pnpm db:migrate && pnpm db:seed
pnpm dev
```

## Map

| Folder | What it is |
|---|---|
| `apps/studio` | Admin studio |
| `apps/gateway` | API gateway |
| `apps/data-api` | Auto REST API |
| `apps/auth` | Authentication |
| `apps/storage` | Files |
| `apps/realtime` | Realtime |
| `apps/functions` | User functions |
| `apps/control-plane` | Projects and keys |
| `specs/` | What we build and why |

Each folder has its own README. Read it before changing that folder.

## Rules

- Postgres RLS is the security boundary.
- RLS on by default.
- Catalog identifiers + parameters only.
- Service keys never in browsers.
- Realtime respects RLS.
- Pages compose components. Every screen has loading, empty, error and content states.
