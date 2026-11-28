# `economy` — Wallets, Store, Boosters, Upgrades, Gacha & Run Settlement

Source: [`../economy.luau`](../economy.luau) · Tests: [`../economy.test.luau`](../economy.test.luau) · Payloads: [`../../payloads/routes/economy.json`](../../payloads/routes/economy.json)

> **Sensitive feature**: `economy` moves wallet value and uses `items`. The game owner must explicitly enable it in **Scripted API → Features**.

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/economy/state` | Signed-in user | Returns `wallet`, `owned`, `boosters`, `equipped`, `upgrades`, and optional `platform_items`. |
| `POST` | `/v1/{game_uid}/economy/purchase` | Signed-in user | Buys a catalog cosmetic or booster pack `{ item_id, quantity? }`. |
| `POST` | `/v1/{game_uid}/economy/consume_booster` | Signed-in user | Consumes one unit of `{ id }`. |
| `POST` | `/v1/{game_uid}/economy/equip` | Signed-in user | Equips an owned cosmetic `{ slot, item_id }`. |
| `POST` | `/v1/{game_uid}/economy/upgrade` | Signed-in user | Buys next upgrade level `{ id }`. |
| `POST` | `/v1/{game_uid}/economy/gacha` | Signed-in user | Spends `gacha.cost` and rolls a weighted reward. |
| `POST` | `/v1/{game_uid}/economy/settle` | Signed-in user | Claims client-reported run rewards `{ coins?, gems? }`, capped per call and per UTC day. |
| `CALL` | `economy/grant` | `api.call` / `service` / `platform` | Internal grant `{ reward = ... }` or `{ currency, amount }` or `{ item_id, quantity? }`. |
| `CALL` | `economy/debit` | `api.call` / `service` / `platform` | Internal charge `{ currency, amount }`. |
| `CALL` | `economy/merge` | `api.call` / `service` / `platform` | Sums wallets/boosters, unions cosmetics, takes max upgrade levels. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "items", "progress" }`
- `data`: `{ read = { "user" }, write = { "user" } }`
- `rate`: `{ per_user = 60, window = 60 }`

## State keys

- User key: `"econ:state"` → `{ v, w, own, boost, eq, up, day, settled }`
- Remote config: `"economy_config"` → `{ currencies, catalog, upgrades, gacha, settle_max, settle_daily }`
  - Plan limits: `currencies` (`2` Free / `6` Grow / `12` Scale), `catalog_items` (`25` Free / `100` Grow / `250` Scale)

## Rewards

- Pays out currencies/items in `CALL:grant`, `POST:gacha`, and `POST:settle`.
- Tracks `<currency>_spent` via `progress.stat` on every spend.

## Which logics it calls

- None (leaf payout service; other features call `economy/grant` and `economy/debit`).

## How to adapt

- Configure `economy_config` via `chauffeur sapi config set economy_config '{...}'` for live tuning without re-publishing code.
- If your game uses server-authoritative run rewards, restrict `POST:settle` with `guard.server(req)` or replace it with a server-signed action.
- Add custom actions (such as `POST:custom/craft`) right into `actions` using `lib/router` and `lib/state`.
