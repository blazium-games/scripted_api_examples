# `chests` — Star & Milestone Chests

Source: [`../chests.luau`](../chests.luau) · Tests: [`../chests.test.luau`](../chests.test.luau) · Payloads: [`../../payloads/routes/chests.json`](../../payloads/routes/chests.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/chests/status` | Signed-in user | Returns total `stars` and `milestones` with `earned` / `claimed` flags. |
| `POST` | `/v1/{game_uid}/chests/add_stars` | `service` / `platform` (or player if `client_add_stars = true`) | Adds `{ "stars": n }` to the player's progress. |
| `CALL` | `chests/add_stars` | `api.call` / `service` / `platform` | Internal star grant (for example from quests or leaderboards). |
| `POST` | `/v1/{game_uid}/chests/claim` | Signed-in user | Opens earned milestone `{ "milestone": index }`. |
| `CALL` | `chests/merge` | `api.call` / `service` / `platform` | Sums `stars` and unions `claimed` milestones. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "progress" }` (writes `chest_stars` stat with `mode = "max"`)
- `data`: `{ read = { "user" }, write = { "user" } }`
- `rate`: `{ per_user = 30, window = 60 }`

## State keys

- User key: `"chests:state"` → `{ v, stars, claimed }`
- Remote config: `"chests_config"` → `{ milestones = {...}, client_add_stars = false, client_add_max = 3 }`
  - Plan limit: `milestones` (`5` Free / `10` Grow / `20` Scale)

## Rewards

- Milestones pay `coins`, `gems`, or items through `reward.give(m.reward)` when claimed.

## Which logics it calls

- `reward.give` calls `api.call("economy/grant", ...)` and optionally `api.call("lives/grant", ...)`.

## How to adapt

- Keep `client_add_stars = false` when a game server or another script awards stars. If a solo/offline client must report stars, set `chests_config.client_add_stars = true` with a tight `client_add_max`.
- Resetting chests for seasonal passes can be implemented by adding a `season` field to `chests:state` or adding a `POST:reset` action guarded by `guard.server`.
