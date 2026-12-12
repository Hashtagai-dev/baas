# modules/

This Blueprint splits the backend into services under `apps/` (gateway, data-api, auth,
storage, realtime, functions, control-plane) instead of one API with modules. Each service is
described in the Blueprint's `backend/modules/<name>/README.md` or `backend/README.md`.
