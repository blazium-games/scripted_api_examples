# `progress-and-stats` — Achievements, Stats & Funnel Events (`progress.*`)

Demonstrates all three `progress` bridge methods (`uses = { "progress" }`):

- `progress.unlock(slug, options?)` — unlocks a game achievement.
- `progress.stat(slug, value, { mode = "set" | "add" | "max" | "min" })` — updates numeric player stats.
- `progress.event(name, fields?)` — emits an analytics funnel event (fields up to 4 KiB JSON).

> Effects are queued and flushed after the handler commits (at most 32 platform effects per request).
