# `secrets-and-config` — Live Config & Write-Only Secrets

Shows `config.get(name, default)` for live-tunable game settings and `secrets.get(name)` (`uses = { "secrets" }`) for encrypted write-only credentials.

- `config.get` needs no extra `uses` entry and falls back to `default` when unset or in offline tests.
- `secrets.get` requires `"secrets"` in `uses` and never returns plaintext to clients; any secret 4+ bytes long is also scrubbed from script logs.

## Files

- [`settings.luau`](./settings.luau)
- [`settings.test.luau`](./settings.test.luau)
