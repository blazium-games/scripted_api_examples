# `quests` — Deterministic Daily & Weekly Quests

Source: [`../quests.luau`](../quests.luau) · Tests: [`../quests.test.luau`](../quests.test.luau) · Payloads: [`../../payloads/routes/quests.json`](../../payloads/routes/quests.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/quests/status` | Signed-in user | Lists today's daily and this week's weekly quests with `progress`, `done`, and `claimed`. |
| `POST` | `/v1/{game_uid}/quests/progress` | `service` / `schedule` / `admin` / `platform` (`guard.server`, needs `X-Sapi-User`) | Increments progress for `{ "event": "...", "amount?": n }`. |
| `CALL` | `quests/event` | `api.call` / `service` / `platform` | Internal event hook called by other pack scripts. |
| `POST` | `/v1/{game_uid}/quests/claim` | Signed-in user | Claims reward for a finished quest `{ "id": "..." }`. |
| `CALL` | `quests/merge` | `api.call` / `service` / `platform` | Merges daily/weekly quest progress and claimed flags. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "progress" }` (writes `quests_done` stat on claim)
- `data`: `{ read = { "user" }, write = { "user" } }`
- `rate`: `{ per_user = 60, window = 60 }`

## State keys

- User key: `"quests:state"` → `{ v, d, w, dp, dc, wp, wc }` (resets `dp`/`dc` at 00:00 UTC and `wp`/`wc` on Monday 00:00 UTC)
- Remote config: `"quests_pool"` → array of `{ id, kind = "daily"|"weekly", event, target, reward }`
  - Plan limits: `daily_slots` (`3` Free / `4` Grow / `6` Scale), `weekly_slots` (`2` Free / `3` Grow / `5` Scale)

## Rewards

- Pays quest `reward` tables through `reward.give(q.reward)` when claimed.

## Which logics it calls

- `reward.give` calls `api.call("economy/grant", ...)` and optionally `api.call("lives/grant", ...)`.

## How to adapt

- Override `"quests_pool"` in remote config to customize events and rewards. Because `std.random.new(seed)` deterministically shuffles `quests_pool` using the UTC day/week number, all players receive the same rotation without cron jobs or global writes.
- Wire game scripts (such as `leaderboards` or a custom match-end handler) to call `api.call("quests/event", { event = "run_finished", amount = 1 })`.
