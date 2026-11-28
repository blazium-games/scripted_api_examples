# Base Feature Pack (`base/`)

This folder is a byte-for-byte mirror of the ten ready-made Scripted API features and shared `lib/` modules from `games_sapi` (pinned commit recorded in [`SOURCE.json`](./SOURCE.json)).

Do not edit `base/*.luau` or `base/lib/*.luau` directly. To update from `games_sapi`, run `scripts/sync_from_games_sapi.py`. To customize a feature for your own game, copy the files you need or follow [`examples/extend-base-feature`](../examples/extend-base-feature/README.md).

## Included modules & features

| Component | Script | Docs | Purpose |
|---|---|---|---|
| Shared helpers | [`lib/`](./lib) | [lib README](./lib/README.md) | `router`, `guard`, `state`, `plan`, `reward` |
| `hub` | [`hub.luau`](./hub.luau) | [hub README](./hub/README.md) | Session bootstrap across enabled features + account merge |
| `daily` | [`daily.luau`](./daily.luau) | [daily README](./daily/README.md) | Daily login ladder, streaks, cooldown dispensers |
| `wheel` | [`wheel.luau`](./wheel.luau) | [wheel README](./wheel/README.md) | Weighted lucky-spin wheel (free + paid extra spins) |
| `chests` | [`chests.luau`](./chests.luau) | [chests README](./chests/README.md) | Star accumulation and milestone chests |
| `quests` | [`quests.luau`](./quests.luau) | [quests README](./quests/README.md) | Deterministic daily/weekly quest rotation |
| `leaderboards` | [`leaderboards.luau`](./leaderboards.luau) | [leaderboards README](./leaderboards/README.md) | Ranked boards, daily seed, single-use anti-cheat run tickets |
| `competitions` | [`competitions.luau`](./competitions.luau) | [competitions README](./competitions/README.md) | Weekly bracket competitions |
| `economy` | [`economy.luau`](./economy.luau) | [economy README](./economy/README.md) | Wallets, shop cosmetics/boosters, upgrades, gacha, run settlement (sensitive) |
| `lives` | [`lives.luau`](./lives.luau) | [lives README](./lives/README.md) | Regenerating lives/energy, continues, heart gifts (requires `economy`) |
| `meta` | [`meta.luau`](./meta.luau) | [meta README](./meta/README.md) | Stat-backed achievement bounties and rank ladder |

## Enabling features on Blazium

Adding feature files to a pack does not turn them on automatically. The game owner enables each feature in the **Scripted API → Features** tab (or inspects state with `chauffeur sapi features` / `get_sapi_features`). Calling a disabled feature returns `403` (`4323` `feature_disabled`).
