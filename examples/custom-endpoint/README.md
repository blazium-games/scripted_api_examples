# `custom-endpoint` — A Normal Endpoint Next to the Features

A custom route that is not one of the ready-made features. A top-level `.luau` file is a route named after the file, so `emote.luau` answers at `/v1/{game_uid}/emote`.

- `GET /emote` reads a per-player counter.
- `POST /emote/wave` validates a body with `router.body` and bumps the counter.
- `POST /emote/reset` is for a game server (`guard.server`); the player is named with `X-Sapi-User`.
- Extra actions are just more `actions["<METHOD>:<action>"]` entries. An unknown one answers `404 unknown_action`.

## Do not name it after a feature

A file named `daily`, `wheel`, `chests`, `quests`, `leaderboards`, `competitions`, `economy`, `lives`, `meta` or `hub` is switched on and off by that feature. The game owner has to turn the feature on, or players get `feature_disabled`. A custom endpoint needs another name. `chauffeur sapi logic add` refuses a feature id, and `chauffeur sapi feature add` is how you add the features themselves.

## Scaffold one

```bash
chauffeur sapi logic add emote --dir sapi            # emote.luau, emote.test.luau and lib/ if missing
chauffeur sapi logic add nightly_cleanup --schedule "0 3 * * *" --dir sapi   # a scheduled job
chauffeur sapi logics --dir sapi                     # custom, feature or scheduled, with auth and methods
chauffeur sapi test --dir sapi
chauffeur sapi publish --dir sapi --channel stable --activate
```

## Call it from automation

```bash
export BLAZIUM_SAPI_KEY=...                           # a game server key; never a flag value
chauffeur sapi call emote/reset --method POST --body '{}' --user player-42 --game <game uid>
```

`sapi call` sends the key only to the Scripted API host, prints the answer, and exits 2 on a 4xx or 5xx.

## Files

- [`emote.luau`](./emote.luau)
- [`emote.test.luau`](./emote.test.luau)
- [`lib/router.luau`](./lib/router.luau) and [`lib/guard.luau`](./lib/guard.luau), copied from [`base/lib`](../../base/lib/README.md)