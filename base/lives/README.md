# `lives` — Server-Clock Energy, Continues & Heart Gifts

Source: [`../lives.luau`](../lives.luau) · Tests: [`../lives.test.luau`](../lives.test.luau) · Payloads: [`../../payloads/routes/lives.json`](../../payloads/routes/lives.json)

> **Requires**: `economy` (enforced by feature management).

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/lives/status` | Signed-in user | Computes regenerated `lives`, `max`, `unlimited`, `unlimited_left`, `next_in`, and `gifts_sent_today`. |
| `POST` | `/v1/{game_uid}/lives/spend` | Signed-in user | Spends 1 life unless `unlimited` is active (`402` `no_lives` when empty). |
| `POST` | `/v1/{game_uid}/lives/refill` | Signed-in user | Refills to `max` by charging `refill_cost` via `economy/debit`. |
| `POST` | `/v1/{game_uid}/lives/continue` | Signed-in user | Pays `continue_cost` via `economy/debit` and increments `continues_used`. |
| `POST` | `/v1/{game_uid}/lives/gift_send` | Signed-in user | Sends a heart `{ to }` (capped daily per plan: `5` / `10` / `20`). |
| `POST` | `/v1/{game_uid}/lives/gift_claim` | Signed-in user | Claims queued hearts from `data.channel` up to `max`. |
| `CALL` | `lives/grant` | `api.call` / `service` / `platform` | Grants `{ n?, unlimited_sec? }`. |
| `CALL` | `lives/merge` | `api.call` / `service` / `platform` | Merges life count (clamped to `max`), unlimited pass, and daily gift count. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "progress" }` (writes `continues_used` stat)
- `data`: `{ read = { "user", "channel" }, write = { "user", "channel" } }`
- `rate`: `{ per_user = 60, window = 60 }`

## State keys

- User key: `"lives:state"` → `{ v, n, t, unl, gday, gsent }`
- Channel keys: `"gift:" .. recipient_id .. ":" .. day .. ":" .. sender_id` → `{ from, at }` (`ttl = 172800` / 2 days)
- Remote config: `"lives_config"` → `{ max = 5, regen_sec = 1800, refill_cost = { coins = 50 }, continue_cost = { gems = 1 }, gift_ttl_sec = 172800 }`
  - Plan limits: `max_lives` (`5` Free / `10` Grow / `20` Scale), `gifts_per_day` (`5` Free / `10` Grow / `20` Scale)

## Rewards

- Grants lives or timed unlimited passes via `CALL:grant`; charges `refill_cost` and `continue_cost` through `reward.charge`.

## Which logics it calls

- `reward.charge` calls `api.call("economy/debit", ...)` on `POST:refill` and `POST:continue`.

## How to adapt

- Override `lives_config` to adjust `regen_sec`, `max`, `refill_cost`, and `continue_cost`.
- Because regeneration derives lazily from `std.time.now()`, no cron job is needed to tick lives.
