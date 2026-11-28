# `wheel` — Weighted Lucky-Spin Wheel

Source: [`../wheel.luau`](../wheel.luau) · Tests: [`../wheel.test.luau`](../wheel.test.luau) · Payloads: [`../../payloads/routes/wheel.json`](../../payloads/routes/wheel.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/wheel/status` | Signed-in user | Returns `free_spins`, `extra_cost`, `extra_left`, and active `slices`. |
| `POST` | `/v1/{game_uid}/wheel/spin` | Signed-in user | Uses a daily free spin first; once exhausted, charges `extra_cost` up to the plan's `extra_spins` cap. |
| `CALL` | `wheel/merge` | `api.call` / `service` / `platform` | Merges `wheel:state` between accounts. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "progress" }` (writes `wheel_spins` stat)
- `data`: `{ read = { "user" }, write = { "user" } }`
- `rate`: `{ per_user = 20, window = 60 }`

## State keys

- User key: `"wheel:state"` → `{ v, day, used, extra }` (resets `used` and `extra` when `day ~= state.day()`)
- Remote config: `"wheel_config"` → `{ slices = { { weight, reward }, ... }, free_per_day = 1, extra_cost = { gems = 5 } }`
  - Plan limits: `slices` (`8` Free / `12` Grow / `16` Scale), `extra_spins` (`1` Free / `3` Grow / `5` Scale)

## Rewards

- Rolls weighted slice index using cryptographically secure `std.random.int(1, total)`.
- Default slices pay `coins`, `gems`, or `lives` via `reward.give(won)`.
- Extra spins charge `extra_cost` via `reward.charge(c.extra_cost)` before rolling.

## Which logics it calls

- `reward.charge` calls `api.call("economy/debit", ...)` (returns `501` `feature_missing` if `economy` is absent, or `402` `insufficient_funds`).
- `reward.give` calls `api.call("economy/grant", ...)` and optionally `api.call("lives/grant", ...)`.

## How to adapt

- Override `"wheel_config"` with custom weights, rewards, `free_per_day`, and `extra_cost`.
- Ensure the total weight of slices stays positive (`> 0`) after `plan.take(req, "wheel", "slices", c.slices)`.
