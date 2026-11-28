# `starter` — Official Starter Pack

Verbatim copy of the upstream starter pack from `games_sapi/examples/starter/`.

## Files

- [`hello.luau`](./hello.luau) — Minimal `anonymous` `GET` route (`GET /v1/{game_uid}/hello?name=Ada`).
- [`submit_score.luau`](./submit_score.luau) — Authenticated `POST` score submission using `std.validate`, `data.user`, `board:submit`, `progress.unlock`, and `progress.stat`.
- [`leaderboard.luau`](./leaderboard.luau) — Anonymous `GET` leaderboard reader using `board:top` and `board:count`.
- [`daily_reset.luau`](./daily_reset.luau) — Scheduled (`0 0 * * *`) UTC season reset using `board:reset` and `data.global:incr`.
- [`lib/scores.luau`](./lib/scores.luau) — Shared score schema and board name helper.
- [`scores.test.luau`](./scores.test.luau) — Unit tests using `t.call`, `t.eq`, and `t.ok`.

## Run locally (requires `SapiServer`)

```bash
chauffeur sapi validate --dir examples/starter --plan free
chauffeur sapi test --dir examples/starter
```
