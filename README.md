# Stride: a native iPhone running app on Spaceboy

Stride is a running app. The iPhone app (SwiftUI) tracks a run with GPS, draws the route live on a map, shows pace, and records a split every kilometre. When you finish, the run saves to your account and appears in a feed alongside your friends' runs. The same feed is on the web.

Built with Spaceboy — https://spaceboy.ai

![Web feed showing runs with route thumbnails and km splits](docs/images/web-feed.png)

The people in the screenshot are made-up test accounts on example.com addresses.

## What is in here

- `ios/` — the SwiftUI app. Run screen and feed: `ios/App/View/Run/`; GPS, pace and splits: `ios/App/Store/RunStore.swift` and the Run component.
- `firebase/functions/src/Services/Runs/` — the backend `Runs` domain (runs, follows, feed). SQL migrations are in `firebase/functions/migrations/`.
- `Graphql/` — the API schema (`runFeed`, `createRun`, `followRunner`, ...).
- `web/app/src/View/Feed/` — the web feed.
- Everything else (sign-in, Postgres, Identity, the other domains, Android) comes from the Spaceboy full-stack starter. The starter's original README is `docs/STARTER-README.md`.

## Run it yourself

Needs Node.js 20+ and git (and Xcode for the iPhone app). Starting a project creates your own copy on Spaceboy; this repo is for reading and for your agent to copy from.

```bash
npx @spaceboy-ai/cli start
```

`start` logs you in (you approve a link once), creates a project and downloads the full-stack starter. Then give your coding agent this repo's URL and ask it to build the same app, or copy the files above into your project and ship them:

```bash
spaceboy push --no-wait --json
spaceboy deploys wait <deployId> --json
```

A push takes about five minutes and prints your development URL. To run locally instead: `npm install && npm run dev:up`. Agent docs: https://spaceboy.ai/llms.txt

## Honest note

This is a demo built by a coding agent (Claude) from one prompt in about 40 minutes, then tidied for publishing. It is not a production running app: GPS handling was tested with the iOS Simulator's City Run scenario, not on real runs, and the web feed refreshes by polling every few seconds. Private project ids, URLs and config were removed or left empty, so the iOS config needs your own `GRAPHQL_URL`.

License: MIT
