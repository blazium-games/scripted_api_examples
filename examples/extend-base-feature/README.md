# `extend-base-feature` — Extending a Base Feature (`daily`)

Shows how to copy [`base/daily.luau`](../../base/daily.luau) alongside [`base/lib/`](../../base/lib/README.md) and [`base/economy.luau`](../../base/economy.luau), customize its default reward ladder (`100` → `1000` coins + gems), and add a new `GET /v1/{game_uid}/daily/ladder` action while keeping `CALL:merge` intact.

## When to copy code vs use remote config

- Use `chauffeur sapi config set daily_config '{...}'` when only tuning numbers or dispenser cooldowns.
- Copy and modify the `.luau` file (as shown here) when changing code defaults or adding custom routes.
