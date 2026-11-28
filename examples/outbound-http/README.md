# `outbound-http` — Allowlisted HTTPS Requests (`api.http`)

Calls an external JSON API using `api.http(...)`, enforces `uses = { "http" }` + `http = { allow = { ... } }`, and catches both manifest rejections (`bad_value` on plain HTTP, `not_declared` on unallowlisted hosts) and network/upstream failures (`res.ok == false`).

## Plan Limits (outbound calls cover `api.http` and `webhook.send` together)

- **Free**: 2 per request, 120 per hour, 3 s timeout, 64 KiB response max
- **Grow (`premium`)**: 4 per request, 5,000 per hour, 5 s timeout, 256 KiB response max
- **Scale (`business`)**: 8 per request, 50,000 per hour, 8 s timeout, 1 MiB response max

> Placeholder `.invalid` hostnames are used here per RFC 2606; replace `api.example.invalid` with your real HTTPS API domain in production.
