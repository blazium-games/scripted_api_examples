# `hub` — Session Bootstrap & Account Merge

Source: [`../hub.luau`](../hub.luau) · Tests: [`../hub.test.luau`](../hub.test.luau) · Payloads: [`../../payloads/routes/hub.json`](../../payloads/routes/hub.json)

## Routes

| Method | Path / Target | Caller | Purpose |
|---|---|---|---|
| `GET` | `/v1/{game_uid}/hub/bootstrap` | Signed-in user (`guard.user`) | Collects status from every installed and enabled feature in one request, plus `plan` and `channel`. |
| `POST` | `/v1/{game_uid}/hub/merge` | `service` or `platform` (`guard.internal`) | Moves guest player state into the signed-in account across all enabled features in one transaction. |
| `CALL` | `hub/merge` | `api.call` / `service` / `platform` | Same as `POST:merge`. |

## Manifest

- `auth`: `"user"`
- `methods`: `{ "GET", "POST" }`
- `uses`: none
- `data`: none (`hub` delegates state storage to the individual feature scripts)
- `rate`: `{ per_user = 30, window = 60 }`

## State keys

- `hub` stores **no** `data.*` keys of its own.
- Reads optional remote config `"hub_config"` (`{ features = { { id = "...", action = "..." }, ... } }`).

## Rewards

- None directly.

## Which logics it calls

- `GET:bootstrap` calls `GET <feature>/<action>` via `api.call` for each entry in `hub_config.features` or `DEFAULT_FEATURES`:
  - `economy/state`, `daily/status`, `lives/status`, `wheel/status`, `chests/status`, `quests/status`, `meta/status`, `competitions/status`, `leaderboards/daily_seed`
  - Missing or disabled features are caught with `pcall` and listed in `absent`; responsive features populate `features[id]` and `enabled`.
- `merge` calls `CALL <feature>/merge` in `MERGE_ORDER`:
  - `economy`, `daily`, `lives`, `wheel`, `chests`, `quests`, `meta`, `competitions`, `leaderboards`

## How to adapt

- Configure `hub_config` via `chauffeur sapi config set hub_config '{"features":[{"id":"economy","action":"state"},{"id":"daily","action":"status"}]}'` to limit bootstrap to only the features your game uses (saving `data_ops_per_request` on the Free plan).
- Add custom feature entries (for example `{ id = "crafting", action = "status" }`) when you add custom features alongside the base pack.
