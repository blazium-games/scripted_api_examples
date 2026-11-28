# `submit-score` — Validated Score Submission

Validates `{ score, mode? }` with `std.validate`, updates per-mode personal bests in `data.user`, writes to `board(...)`, and updates `progress.unlock` and `progress.stat`.

## Files

- [`submit_score.luau`](./submit_score.luau)
- [`submit_score.test.luau`](./submit_score.test.luau)

## Manifest highlights

- `auth = "user"`, `rate = { per_user = 30, window = 60 }`
- `uses = { "boards", "progress" }`
- `data = { read = { "user" }, write = { "user" } }`
