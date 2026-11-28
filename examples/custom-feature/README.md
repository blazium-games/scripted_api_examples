# `custom-feature` — Writing a New Feature Alongside Base Features

Demonstrates adding a brand-new `crafting` feature next to the mirrored base pack (`lib/*` + `economy.luau`):

- Uses `lib.router` (`router.dispatch`, `router.body`, `router.ok`, `router.fail`).
- Uses `lib.guard` (`guard.user`, `guard.internal`, `guard.merge`).
- Uses `lib.state` (`state.config`, `state.load`, `state.save`, `state.merge_user`, `state.combine`).
- Uses `lib.reward` (`reward.charge` → `economy/debit`, `reward.give` → `economy/grant`) inside a single atomic transaction.
- Implements `CALL:merge` so account upgrades work seamlessly.
