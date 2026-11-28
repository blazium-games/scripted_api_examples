# `leaderboard` — Read Top N, Rank & Around

Reads leaderboard slices (`top`, `rank`, `around`, and `count`) from `board(...)` without requiring login, plus a `service`-only [`seed.luau`](./seed.luau) helper for server/test submissions.

## Files

- [`leaderboard.luau`](./leaderboard.luau)
- [`seed.luau`](./seed.luau)
- [`leaderboard.test.luau`](./leaderboard.test.luau)

## Usage

```bash
curl -sS "https://api.example.invalid/v1/my-game/leaderboard?board=high&limit=10&user=ada&around=2"
```
