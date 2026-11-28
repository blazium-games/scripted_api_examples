# `rate-limiting` — Manifest Rate & `std.ratelimit`

Demonstrates two rate-limiting tools:

1. **Manifest `rate = { per_user = 20, per_ip = ..., window = 60 }`**: enforced by the platform before your Luau VM runs (returns HTTP `429`, error `4307` `rate_limited`, plus `Retry-After`).
2. **`std.ratelimit(key, limit, window_sec)`**: custom sliding buckets inside your handler (up to 128-character keys and `1..86400` second windows).

> **Note on `SapiServer --test`**: offline `SapiServer --test` does not run a live `RateWindow` for `std.ratelimit`, so `std.ratelimit(...)` always returns `true` in unit tests; enforce critical throttles in production and keep manifest `rate` set on hot routes.

> **Base router option**: when building with [`base/lib/router.luau`](../../base/lib/router.luau), you can combine manifest `rate` with `router.fail(429, "rate_limited", ...)` in actions.
