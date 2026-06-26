# DSA Guru

A fun, interactive Flutter app (iOS + Android) that teaches Data Structures &
Algorithms from zero to advanced. The goal: through **daily usage** and a
spaced-repetition **pattern memory engine**, users become interview-ready and
*remember* DSA problem patterns long-term.

Zero auth — all progress, streaks, and review state live on-device.

## Layout

```
dsa_guru_app/   Flutter app (UI / Logic / Data layers; Riverpod + go_router)
backend/        Fastify + TypeScript content API serving JSON datasets
DESIGN.md       Source of truth for all UI (PostHog-style design system)
CLAUDE.md       Engineering + UI guidelines (always follow DESIGN.md)
```

## Run the app

```bash
cd dsa_guru_app
flutter pub get
flutter run                 # uses bundled JSON content — works fully offline
```

To point the app at the live backend instead of bundled assets:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:8787
```

The app prefers the API when `API_BASE_URL` is set and reachable, and
automatically falls back to the JSON bundled in `assets/data/`.

## Run the backend

Built on **Hono** and runs on the **Cloudflare Workers** runtime (workerd) — both
locally and in production.

```bash
cd backend
npm install
npm run dev                 # wrangler dev → Workers runtime on http://localhost:8787
```

Routes: `GET /curriculum`, `GET /topics/:id`, `GET /problems?topic=:id`,
`GET /patterns`, `GET /health`.

Content lives as static JSON in `backend/data/`, imported and bundled into the
worker (Workers have no filesystem), and is also mirrored into
`dsa_guru_app/assets/data/` for the app's offline use.

### Deploy to Cloudflare

```bash
cd backend
npx wrangler login          # one-time, opens a browser
npm run deploy              # wrangler deploy
```

## Tests

```bash
cd dsa_guru_app && flutter test     # SM-2 scheduler, content parsing, quiz feedback
cd backend && npm run typecheck
```

## What's built

**Engine:** four interactive drill types (multiple-choice, predict-output,
fill-in-the-blank, spot-the-pattern), animated CustomPainter visualizers (array
indexing, two-pointer sweep, stack/queue, linked list, binary-tree DFS, bubble
sort, hash map), XP / streaks / daily goal, and an SM-2 spaced-repetition review
deck that resurfaces solved patterns.

**Curriculum (8 topics, zero → advanced):** Arrays & Two Pointers, Hashing &
Frequency Maps, Sliding Window, Stacks & Queues, Linked Lists, Binary Trees &
DFS, Graphs & BFS, Dynamic Programming — each with lessons (concept cards,
visualizers, callouts, checkpoint quizzes) and real-world-framed problems.

**Problem bank ("Practice by Pattern"):** 11 pattern collections (~30 problems)
covering Two Pointers, Hashing, Sliding Window, Binary Search, Linked Lists,
Trees, Graphs, DP, Greedy, Intervals, and Heap — each with an original JS/TS
solution + walkthrough, feeding the review deck.

All content is original / paraphrased and license-safe — see [`CREDITS.md`](CREDITS.md).
A content test (`flutter test`) parses every topic and bank collection to validate
quiz answers, solutions, and unique problem ids.
