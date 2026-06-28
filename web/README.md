# DSA Guru — Web App

A React + Vite + TypeScript port of the DSA Guru Flutter app, deployed as a
static site on **Cloudflare Pages**. It mirrors the Flutter app's screens,
animations, and the 12 algorithm visualizers, and pulls all content from the
existing Hono backend on Cloudflare Workers (`../backend`). Progress and the
spaced-repetition review deck live in the browser's `localStorage`.

## Stack

- **React 18 + Vite 6 + TypeScript**
- **react-router-dom** — routing (same URLs as the Flutter `go_router`)
- **@tanstack/react-query** — content fetching/caching (replaces FutureProviders)
- **zustand** — local state for progress & review (replaces Riverpod notifiers)
- **framer-motion** — animations (replaces `flutter_animate`)

## Project layout

```
src/
  api/         types, fetch client, react-query hooks
  store/       progress, review, srs (SM-2), day utils (+ srs.test.ts)
  theme/       design tokens (from DESIGN.md) + global.css
  components/  AppCard, Button, CodeBlock, CalloutBanner, ProgressRing,
               Pills, Mascot (SVG), AsyncView, AppShell, TopBar, Icon
  features/    quiz (QuestionView, DrillRunner), lesson (ConceptCardView)
  visualizers/ useFrames hook + 12 animated visualizers
  routes/      Home, Curriculum, Topic, Lesson, Problem, Review, Progress, Bank
```

## Develop

The app is **API-only** — point it at a running backend via `VITE_API_BASE_URL`.

```bash
# 1) Start the content API (in ../backend)
cd ../backend && npm install && npm run dev   # http://localhost:8787

# 2) Start the web app (this folder)
npm install
npm run dev                                    # http://localhost:5173
```

`.env` defaults `VITE_API_BASE_URL` to `http://localhost:8787`.

## Test & build

```bash
npm run test     # vitest — SM-2 scheduler + day math
npm run build    # tsc + vite build → dist/
npm run preview  # serve the production build locally
```

## Deploy to Cloudflare Pages

> **The API URL must be the public HTTPS Worker — never `http://localhost`.** A
> deployed HTTPS page cannot fetch `http://localhost`: it's mixed content.
> Chrome silently exempts loopback (and shows a "local network" permission
> prompt), but Safari blocks it outright, so content hangs on a spinner forever.
> `.env.production` is committed with the Worker URL for exactly this reason —
> `vite build` uses it, `vite dev` keeps using `http://localhost:8787` from `.env`.

### CLI deploy (recommended)

```bash
# 1) Deploy the backend Worker first and note its URL.
cd ../backend && npm install && npm run deploy

# 2) Deploy this app. `deploy` builds with .env.production then uploads dist/.
cd ../web && npm install
npx wrangler login          # one-time
npm run deploy              # = vite build + wrangler pages deploy dist
```

First run creates the `dsa-guru-web` Pages project. Override the API URL ad hoc with
`VITE_API_BASE_URL=https://… npm run deploy`.

### Dashboard deploy (Git-connected)

1. Deploy the backend Worker (`cd ../backend && npm run deploy`) and note its URL.
2. Create a Cloudflare Pages project pointing at this `web/` directory:
   - **Build command:** `npm run build`
   - **Build output directory:** `dist`
   - **Environment variable:** `VITE_API_BASE_URL=<your HTTPS Worker URL>` (set
     for both Production and Preview). This overrides `.env.production`.
3. `public/_redirects` (`/* /index.html 200`) is included so client-side routes
   resolve on hard refresh.

The Worker already enables CORS (`app.use('*', cors())`), so the static Pages
origin can call it directly.

After deploying, confirm the localhost URL is gone from the bundle:

```bash
grep -r localhost:8787 dist && echo "BAD — rebuild with the Worker URL" || echo "OK"
```
