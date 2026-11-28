# `internal-only` — Internal-Only Logic (`CALL` vs Public HTTP)

Shows how to create a logic that external HTTP clients can never call directly:

1. Manifest sets `auth = "service"`, blocking anonymous and player tokens before the script runs.
2. Handler checks `req.method ~= "CALL"` and rejects HTTP requests with `403` `forbidden`—only `api.call("grant_bonus", ...)` from another script inside the pack can invoke it (HTTP requests can never send method `CALL`).

## Files

- [`grant_bonus.luau`](./grant_bonus.luau)
- [`trigger_bonus.luau`](./trigger_bonus.luau)
- [`internal_only.test.luau`](./internal_only.test.luau)
