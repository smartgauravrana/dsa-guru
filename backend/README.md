# DSA Guru — Backend

Content API for DSA Guru: **Hono on Cloudflare Workers**, serving curriculum,
topics, problems and patterns as JSON. CORS is open (`app.use('*', cors())`) so
the static web app can call it directly from any origin.

## Endpoints

| Method | Path             | Description                          |
| ------ | ---------------- | ------------------------------------ |
| GET    | `/health`        | `{ "ok": true }`                     |
| GET    | `/curriculum`    | Tracks → topics                      |
| GET    | `/bank`          | Problem bank (curriculum-shaped)     |
| GET    | `/patterns`      | Pattern list                         |
| GET    | `/topics/:id`    | A single topic (404 if missing)      |
| GET    | `/problems?topic=:id` | Problems for a topic            |

## Develop

```bash
npm install
npm run dev          # wrangler dev → http://localhost:8787
npm run typecheck    # tsc --noEmit
```

## Deploy

```bash
npx wrangler login   # one-time
npm run deploy       # wrangler deploy
```

Deploys to `https://dsa-guru-backend.<account>.workers.dev` (configured as
`name: dsa-guru-backend` in `wrangler.jsonc`). Note the URL — the web app's
`VITE_API_BASE_URL` must point at it (HTTPS, never `http://localhost`, or the
deployed site can't reach it; see `../web/README.md`).
