# LudoArena backend

Cloudflare Worker + SQLite-backed Durable Objects for private multiplayer room creation and live room membership.

## Endpoints
- GET /health
- POST /api/rooms with { "name": "Player" } — create a six-character room
- POST /api/rooms/{CODE}/join with { "name": "Player" } — join (max four players)
- GET /api/rooms/{CODE} — read room state
- WebSocket /api/rooms/{CODE}/ws?playerId=... — receive live room-state updates; send {"type":"ping"} for keepalive

## Deployed endpoint

`https://ludoarena-backend.pickbetter.workers.dev`

The Flutter app now calls this service to create/join rooms and listen for live room membership updates.

## Current scope
This is the first backend milestone: room creation, joining, capacity checks, player sessions, and WebSocket room-state broadcasts. It does not yet implement authenticated accounts, authoritative dice/move validation, matchmaking, reconnect tokens, or a complete online Ludo match. Do not expose this as finished multiplayer gameplay until those are implemented The Flutter client is connected to room creation/joining and live membership updates, but not yet to full match gameplay.

## Deploy
From this directory:
\`npx wrangler deploy\`

The Worker uses a SQLite-backed Durable Object migration. Do not remove or rename the existing migration tag after deployment.
