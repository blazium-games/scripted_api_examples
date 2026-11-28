# `meta` — Achievement Bounties & Rank Ladders

Source: [`../meta.luau`](../meta.luau) · Tests: [`../meta.test.luau`](../meta.test.luau) · Payloads: [`../../payloads/routes/meta.json`](../../payloads/routes/meta.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/meta/status` | Signed-in user | Returns local `stats`, `bounties` progress/claimed status, `points`, `rank`, and next rank threshold. |
| `POST` | `/v1/{game_uid}/meta/claim_bounty` | Signed-in user | Claims finished bounty `{ id }`, unlocks `bounty_<id>` achievement, and pays reward. |
| `POST` | `/v1/{game_uid}/meta/sync_rank` | Signed-in user | Recomputes rank tier from `points`; updates `rank` stat when promoted. |
| `CALL` | `meta/record` | `api.call` / `service` / `platform` | Updates a local stat `{ stat, value, mode? }` (`add`, `max`, `min`, `set`) and mirrors to `progress.stat`. |
| `CALL` | `meta/add_points` | `api.call` / `service` / `platform` | Adds `{ points }` to rank points. |
| `CALL` | `meta/merge` | `api.call` / `service` / `platform` | Sums stats and points, unions claimed bounties, takes max rank. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: `{ "progress" }` (writes `bounty_<id>` unlock, `rank` stat, and mirrored stat updates)
- `data`: `{ read = { "user" }, write = { "user" } }`
- `rate`: `{ per_user = 30, window = 60 }`

## State keys

- User key: `"meta:state"` → `{ v, stats, claimed, pts, rank }`
- Remote config: `"meta_config"` → `{ bounties = {...}, ranks = {...} }`
  - Plan limits: `bounties` (`20` Free / `50` Grow / `150` Scale), `ranks` (`10` Free / `25` Grow / `50` Scale)

## Rewards

- Pays bounty `reward` tables via `reward.give(b.reward)` and unlocks achievement `"bounty_" .. b.id`.

## Which logics it calls

- `reward.give` calls `api.call("economy/grant", ...)` and optionally `api.call("lives/grant", ...)`.

## How to adapt

- Configure `meta_config` with your game's stat milestones and rank curve.
- Call `api.call("meta/record", ...)` and `api.call("meta/add_points", ...)` from match-settlement or quest scripts so bounties stay authoritative.
