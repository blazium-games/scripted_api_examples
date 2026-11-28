# `daily-reset` — Cron Schedule & Global Reset

Runs a five-field UTC cron job (`schedule = { cron = "0 0 * * *" }`), resets `board("daily_high")`, and records the current season in `data.global`.

## Plan constraint

Free tier allows schedules with an interval of at least **1 hour** (`0 * * * *` or `0 0 * * *`). Grow allows 5 minutes; Scale allows 1 minute.

## Files

- [`daily_reset.luau`](./daily_reset.luau)
- [`daily_reset.test.luau`](./daily_reset.test.luau)
