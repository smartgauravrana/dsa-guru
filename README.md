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

## Install on a physical iPhone / iPad

Tested on a real iPhone 17 (iOS 26.5) with a **free Apple ID** (no paid Developer
account needed). A free account signs apps for **7 days** — after that the app
stops opening and you just re-run to refresh.

### One-time setup

1. **On the device:** Settings → Privacy & Security → **Developer Mode → On**
   (restart when prompted). Plug into the Mac via USB, unlock, tap **Trust**.
2. **Signing in Xcode** — open `ios/Runner.xcworkspace`, select the **Runner**
   target → **Signing & Capabilities**:
   - **Automatically manage signing** = on, pick your **Team** (add your Apple ID
     via Xcode → Settings → Accounts to create a free "Personal Team").
   - **Bundle Identifier** must be unique, e.g. `com.<you>.dsaguru`.
   - This project is already configured with `CODE_SIGN_STYLE = Automatic` on the
     Runner target in `ios/Runner.xcodeproj/project.pbxproj`. **This line is
     required** — without it, command-line builds fail with *"automatic signing
     is disabled and unable to generate a profile."*

### Register the device + generate the provisioning profile

`flutter run` does **not** pass the flags that register a new device or mint a
profile, so the very first install of a new bundle id / device must be done with
`xcodebuild` directly (or once via Xcode's **Product → Run**). Find your device id
with `flutter devices`, your team id in Xcode → Settings → Accounts → your team →
**Team ID**, then:

```bash
cd dsa_guru_app
xcodebuild \
  -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'id=<DEVICE_ID>' \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  CODE_SIGN_STYLE=Automatic DEVELOPMENT_TEAM=<TEAM_ID> \
  build
```

A macOS keychain prompt ("codesign wants to access key…") may appear — click
**Always Allow**. `** BUILD SUCCEEDED **` means the device is registered and the
profile is cached.

### Install & launch

```bash
flutter run -d <DEVICE_ID> --release
```

The app **installs** but the first launch is blocked until you trust the cert:
on the device go to **Settings → General → VPN & Device Management → Developer App
→ <your Apple ID> → Trust**, then tap the **DSA Guru** icon to open it.

### Deploy wirelessly (after the USB setup above)

In Xcode → **Window → Devices and Simulators** → select the iPhone (while plugged
in) → check **"Connect via network"**, then unplug. With both devices on the same
Wi-Fi, `flutter devices` shows the iPhone as wireless and `flutter run -d <id>
--release` deploys over the air.

> No backend is needed on device — all content is bundled and runs offline.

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
