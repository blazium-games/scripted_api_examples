# Shared Base Modules (`base/lib/`)

All ten base features share these five helper modules under `lib/`. Files in subdirectories are not exposed as HTTP routes; logic files load them via `require("lib.<name>")`.

| Module | File | Role |
|---|---|---|
| `lib.router` | [`router.luau`](./router.luau) | Standard JSON envelopes (`router.ok`, `router.fail`, `router.bad_request`, `router.plan_limit`), `std.validate` wrapper (`router.body`), and `METHOD:action` dispatcher (`router.dispatch`). |
| `lib.guard` | [`guard.luau`](./guard.luau) | Caller authorization helpers (`guard.user`, `guard.internal`, `guard.server`, `guard.count`, `guard.merge`). |
| `lib.state` | [`state.luau`](./state.luau) | Compact per-feature JSON state helpers (`state.load`, `state.save`, `state.day`, `state.week`, `state.config`) plus guest-to-account merge combiners (`state.combine`, `state.merge_user`). |
| `lib.plan` | [`plan.luau`](./plan.luau) | Plan-aware presets (`free`, `premium`/Grow, `business`/Scale) and `plan.cap` / `plan.clamp` / `plan.take`. |
| `lib.reward` | [`reward.luau`](./reward.luau) | Atomic payouts (`reward.give` → `economy/grant` + `lives/grant`) and charges (`reward.charge` → `economy/debit`). Tolerates missing `economy`/`lives` on `reward.give` and reports them in `missing`. |
