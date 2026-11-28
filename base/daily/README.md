# `daily` — Daily Rewards, Streaks & Dispensers

Source: [`../daily.luau`](../daily.luau) · Tests: [`../daily.test.luau`](../daily.test.luau) · Payloads: [`../../payloads/routes/daily.json`](../../payloads/routes/daily.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/daily/status` | Signed-in user | Returns `claimable`, current/next `streak`, `next_reward`, `ladder_index`, `next_claim_in`, and `dispensers` readiness. |
| `POST` | `/v1/{game_uid}/daily/claim` | Signed-in user | Claims today's UTC daily reward (`409` `already_claimed` if already claimed today). |
| `POST` | `/v1/{game_uid}/daily/dispenser` | Signed-in user | Claims a cooldown dispenser `{ "id": "free_chest" }` (`409` `cooling_down` or `404` `unknown_dispenser`). |
| `CALL` | `daily/merge` | `api.call` / `service` / `platform` | Merges `daily:state` from a guest account into a surviving account. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "progress" }` (writes `daily_streak` and `daily_claims` stats)
- `data`: `{ read = { "user" }, write = { "user" } }`
- `rate`: `{ per_user = 30, window = 60 }`

## State keys

- User key: `"daily:state"` → `{ v, last, streak, best, disp }`
  - `last`: UTC day number (`math.floor(now / 86400)`), `-1` initially
  - `disp`: map of dispenser id → last-claimed Unix timestamp
- Remote config: `"daily_config"` → `{ ladder = {...}, miss_resets = true, dispensers = {...} }`
  - Plan limits: `ladder_days` (`7` Free / `14` Grow / `30` Scale), `dispensers` (`2` Free / `6` Grow / `12` Scale)

## Rewards

- Pays ladder rewards (`coins`, `gems`, or custom reward tables) and dispenser rewards (`free_chest`: `25` coins every `4h`, `gem_drip`: `1` gem every `24h`) via `reward.give(r)`.
- Mirrors `daily_streak` (`set`) and `daily_claims` (`add`) to `progress.stat`.

## Which logics it calls

- `reward.give` calls `api.call("economy/grant", ...)` and (when `lives` is present in a reward) `api.call("lives/grant", ...)`. If `economy` or `lives` is absent, `daily` still succeeds and lists it in `missing`.

## How to adapt

- **Without editing code**: set `"daily_config"` via `chauffeur sapi config set daily_config '{...}'`.
- **In code**: edit `DEFAULTS.ladder` and `DEFAULTS.dispensers` (see [`examples/extend-base-feature`](../../examples/extend-base-feature/README.md)). Keep `CALL:merge` so guest-account merges continue to preserve the higher streak and latest dispenser cooldowns.
