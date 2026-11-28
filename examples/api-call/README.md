# `api-call` — Calling Between Logics (`api.call`)

Demonstrates intra-pack calls using `api.call(target, body?, options?)`:

- `api.call("ledger/credit", { coins = 50 })` invokes `ledger.luau` with `req.method = "CALL"` and `req.action = "credit"` (unreachable by public HTTP requests).
- `api.call("ledger/balance", nil, { method = "GET" })` invokes `ledger.luau`'s `GET` action (requires `"GET"` in `ledger`'s `methods`).
- Both caller and callee share the same atomic transaction (`data.*` commits once when the outer handler returns) and nesting is capped at 4 levels.

## Files

- [`match_end.luau`](./match_end.luau)
- [`ledger.luau`](./ledger.luau)
- [`api_call.test.luau`](./api_call.test.luau)
