# `leaderboards` — Ranked Boards, Daily Seed & Run Tickets

Source: [`../leaderboards.luau`](../leaderboards.luau) · Tests: [`../leaderboards.test.luau`](../leaderboards.test.luau) · Payloads: [`../../payloads/routes/leaderboards.json`](../../payloads/routes/leaderboards.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/leaderboards/top` | Public (`auth = "anonymous"`) | Top entries `?board=main&n=10&offset=1` and total `count`. |
| `GET` | `/v1/{game_uid}/leaderboards/around` | Signed-in user | Caller's rank and nearby entries `?board=main&n=5`. |
| `GET` | `/v1/{game_uid}/leaderboards/profile` | Public (`?user=`) or signed-in user | Player's rank, score, and stored run `details`. |
| `GET` | `/v1/{game_uid}/leaderboards/daily_seed` | Public (`auth = "anonymous"`) | Deterministic UTC daily seed (`seed`, `day`, `resets_in`). |
| `POST` | `/v1/{game_uid}/leaderboards/start_run` | Signed-in user | Issues a single-use `run_ticket` for `{ "board?": "main" }`. |
| `POST` | `/v1/{game_uid}/leaderboards/submit` | `service` / `platform` (`guard.server`, needs `X-Sapi-User`) | Verifies ticket, range, and `min_run_sec`, then submits `{ board, score, run_ticket, details? }`. |
| `CALL` | `leaderboards/merge` | `api.call` / `service` / `platform` | Sums `runs` across merged accounts. |

## Manifest

- `auth`: `"anonymous"` (player-sensitive actions explicitly call `guard.user` or `guard.server`)
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "boards", "progress" }`
- `data`: `{ read = { "channel", "user" }, write = { "channel", "user" } }`
- `rate`: `{ per_user = 60, window = 60, per_ip = 120 }`

## State keys

- User key: `"lb:state"` → `{ v, runs, tid, tb, ts }` (active run ticket, board, start timestamp)
- Channel key: `"lb_meta:" .. board .. ":" .. user_id` → `{ score, details, at }` (when JSON size `<= details_bytes` cap: `128` Free / `512` Grow / `1024` Scale)
- Boards: `board(name)` (default `"main"`, `"weekly"`; plan cap `2` Free / `20` Grow / `100` Scale)
- Remote config: `"leaderboards_config"` → `{ boards = {...}, ticket_ttl_sec = 3600 }`

## Rewards

- None directly; records `best_<board>` stat via `progress.stat`.

## Which logics it calls

- None.

## How to adapt

- Set `"leaderboards_config"` to define speedrun (`mode = "lowest"`) or cumulative (`mode = "sum"`) boards alongside `"best"`.
- Notice that `POST:submit` requires a game server (`X-Sapi-Key` + `X-Sapi-User`) so modified clients cannot forge high scores. For solo games without a dedicated server, add a signed or validated custom score endpoint.
