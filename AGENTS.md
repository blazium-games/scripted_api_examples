# AGENTS.md — Authoring Rules for Scripted API (`games_sapi`)

Follow these rules whenever creating, editing, or reviewing Luau scripts in this repository.

## 1. Runtime & Sandbox Rules

- **Custom endpoints vs features**: add a custom route with `chauffeur sapi logic add <name>` (see `examples/custom-endpoint`). Never give a custom file a feature id as its name (`hub`, `daily`, `wheel`, `chests`, `quests`, `leaderboards`, `competitions`, `economy`, `lives`, `meta`): such a file is switched on and off by that feature. Use `chauffeur sapi feature add` for the features and `chauffeur sapi call` to smoke-test a route with a game server key.
- **Luau only**: top-level files are HTTP routes (`1-64` chars of `a-z 0-9 _ -`); files in folders (such as `lib/`) are modules loaded with `require("lib.name")`; `*.test.luau` files are test suites and are never served over HTTP.
- **Forbidden globals & APIs**: `os`, `debug`, `loadstring`, `getfenv`, `setfenv`, `collectgarbage`, and `newproxy` are removed and rejected by static linting. There is no filesystem access.
- **Time, crypto, validation**: use `std.time`, `std.crypto`, `std.random`, `std.validate`, `std.ratelimit`, `std.json` / `api.json`, and `log`.

## 2. Manifest Declarations (`return { ... }`)

Every top-level logic file must return a manifest table with `handler` and only known keys (`auth`, `methods`, `data`, `uses`, `rate`, `schedule`, `http`, `signed`, `payment`, `description`):

- **Declare every bridge in `uses`**: `boards`, `secrets`, `progress`, `items`, `http`, `webhook`, `lobby`. Undeclared access raises `not_declared`.
- **Metered HTTP 402 & Payment Channels (`payment`)**: set `payment = { price_cents = 5, mode = "402" }` (`price_cents` 1–50000; `mode` `"402"` or `"channel"`) to require MPP, x402 V2, or Solana Payment Channel settlement before `handler` executes (see `examples/paid-endpoint`). Verified settlement metadata is passed via `req.headers["x-payment-*"]`.
- **Only use bridges present in `types/sapi.d.luau`**: verify every global and method against [`types/sapi.d.luau`](./types/sapi.d.luau) before writing code.
- **Declare every `data` scope**: `data = { read = { "global", "channel", "user" }, write = { "user" } }`. Write implies read. Undeclared scope access raises `not_declared`.
- **HTTPS allowlist required**: any logic with `"http"` or `"webhook"` in `uses` must declare `http = { allow = { "api.example.invalid" } }`. Plain `http://` and private/loopback/reserved IPs are rejected.
- **Never call platform internals from public scripts**: do not reference staff-only routes, admin routes, or real deployment hostnames/keys. Use RFC 2606 `.invalid` placeholder hosts in examples, tests, and `curl` snippets.
- **Keep secrets out of code**: read write-only secrets via `secrets.get("name")` (`uses = { "secrets" }`). Never hardcode API keys, signing secrets, or tokens.

## 3. Caller Safety & Atomic Writes

- Never trust player clients for scores, match outcomes, or currency grants unless intentionally capped (for example `economy/settle`). Use `auth = "service"` or `guard.server(req)` for server-only routes, and `CALL:<action>` with `guard.internal(req)` for intra-pack `api.call` actions.
- All `data.*` mutations in a request commit atomically when `handler` returns; raising an error discards all writes and queued `progress` / `items.grant` / `webhook` effects.
- `api.call` nests at most **4** levels deep (`kCallDepthMax = 4`).

## 4. Plan Limits by Tier

Respect the hard ceilings for the target plan (`free`, `premium` = Grow, `business` = Scale):

| Limit | Free | Grow (`premium`) | Scale (`business`) |
|---|---|---|---|
| Pack size / logic files | 1 MiB / 64 files | 4 MiB / 200 files | 16 MiB / 500 files |
| Value size | 4 KiB | 32 KiB | 128 KiB |
| Global data | 256 KiB, 250 keys | 4 MiB, 4,000 keys | 16 MiB, 16,000 keys |
| Channel data | 256 KiB, 250 keys (2 channels) | 2 MiB, 2,000 keys (8 channels) | 8 MiB, 8,000 keys (25 channels) |
| User data | 16 KiB, 32 keys | 128 KiB, 200 keys | 512 KiB, 1,000 keys |
| Stored data per game | 50 MiB | 2 GiB | 25 GiB |
| Requests / min (game / player) | 600 / 30 | 6,000 / 120 | 30,000 / 300 |
| Concurrent requests | 4 | 16 | 48 |
| Data ops per request | 16 | 64 | 128 |
| Time / Heap per request | 500 ms / 4 MiB | 1.5 s / 12 MiB | 3 s / 16 MiB |
| Outbound HTTP (`api.http` / `webhook.send`) | 2/req, 120/hr, 3 s, 64 KiB | 4/req, 5,000/hr, 5 s, 256 KiB | 8/req, 50,000/hr, 8 s, 1 MiB |
| Schedules (count / min interval) | 5 / 1 hour | 20 / 5 minutes | 100 / 1 minute |
| Secrets / Config values | 10 / 100 | 50 / 1,000 | 200 / 4,000 |
| Leaderboards (boards / entries each) | 2 / 1,000 | 20 / 50,000 | 100 / 250,000 |
| Log retention | 1,000 lines, 1 day | 20,000 lines, 7 days | 100,000 lines, 30 days |

## 5. Testing with `t`

Every recipe must include a `*.test.luau` file returning `{ test_name = function() ... end }`:

- Use `t.call(target, { user?, service?, method?, body?, query? })` to invoke routes and `CALL:*` actions (`method = "CALL"`).
- Use `t.clock.set(unix_sec)` / `t.clock.advance(sec)` for cooldowns, UTC day rollovers, and seasons.
- Assert with `t.eq(actual, expected, msg?)` and `t.ok(cond, msg?)`.
- Generate unique player ids per test (`"u" .. std.crypto.random_hex(6)`) because storage persists across tests within a run.
