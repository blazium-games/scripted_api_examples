# `competitions` — Asynchronous Brackets & Weekly Seasons

Source: [`../competitions.luau`](../competitions.luau) · Tests: [`../competitions.test.luau`](../competitions.test.luau) · Payloads: [`../../payloads/routes/competitions.json`](../../payloads/routes/competitions.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/competitions/status` | Signed-in user | Returns current `season`, `joined`, `ends_in`, `bracket`, `points`, and sorted `standings`. |
| `POST` | `/v1/{game_uid}/competitions/join` | Signed-in user | Places the player into an open weekly bracket (`409` `already_joined` on repeat). |
| `POST` | `/v1/{game_uid}/competitions/report_match` | `service` / `platform` (needs `X-Sapi-User`) | Records `{ match_id, result = "win" | "draw" | "loss" }`. |
| `CALL` | `competitions/report_match` | `api.call` / `service` / `platform` | Internal match report from another script in the pack. |
| `POST` | `/v1/{game_uid}/competitions/claim_season` | Signed-in user | Claims tier rewards for an ended `{ "season": n }`. |
| `CALL` | `competitions/merge` | `api.call` / `service` / `platform` | Merges season, bracket, points, and claimed flags. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "progress" }` (writes `competition_points` stat)
- `data`: `{ read = { "channel", "user" }, write = { "channel", "user" } }`
- `rate`: `{ per_user = 30, window = 60 }`

## State keys

- User key: `"comp:state"` → `{ v, season, g, pts, played, day, today, seen, claimed, prev }`
- Channel keys:
  - `"comp:" .. season .. ":open"` → `{ g, n }` (`ttl = 21 days`)
  - `"comp:" .. season .. ":g" .. g` → map of `{ [user_id] = points }` (`ttl = 28 days`)
- Remote config: `"competitions_config"` → `{ win = 3, draw = 1, max_matches_per_day = 20, rewards = { { rank, reward }, ... } }`
  - Plan limit: `bracket_size` (`8` Free / `32` Grow / `128` Scale)

## Rewards

- Season finish tiers pay via `reward.give(won)` when `claim_season` runs after the week closes.

## Which logics it calls

- `reward.give` calls `api.call("economy/grant", ...)` and optionally `api.call("lives/grant", ...)`.

## How to adapt

- Customize `competitions_config.rewards` (ordered from top rank threshold to broadest rank threshold, e.g. `rank = 1`, `rank = 3`, `rank = 8`) and `max_matches_per_day`.
- Keep `report_match` server- or internal-only so players cannot self-report match wins.
