# `paid-endpoint` — HTTP 402 & Payment Channel Metering

A custom Scripted API route that requires a **$0.05** (`price_cents = 5`) payment per request before the Luau handler runs.

## How payment gating works

1. Declare `payment = { price_cents = 5, mode = "402" }` in the logic manifest:
   - `price_cents` — integer from `1` ($0.01) to `50000` ($500.00).
   - `mode` — `"402"` (default: accepts MPP `Authorization: Payment ...`, x402 `PAYMENT-SIGNATURE`, or Solana Payment Channel vouchers) or `"channel"` (requires a pre-funded Solana Payment Channel voucher).
2. Unpaid calls receive **HTTP `402 Payment Required`** with `WWW-Authenticate: Payment ...` and `Payment-Required` headers before Luau executes (so failed/unpaid requests never mutate state or consume script execution time).
3. Once payment settles, the Scripted API forwards sanitized metadata into `req.headers`:
   - `x-payment-verified`: `"true"`
   - `x-payment-price-cents`: `"5"`
   - `x-payment-protocol`: `"mpp"`, `"x402"`, or `"channel"`
   - `x-payment-method`: `"solana"`, `"tempo"`, `"stripe"`, `"x402"`, or `"channel"`
   - `x-payment-ref`: transaction signature / charge ID / voucher ID
   - `x-payment-channel`: Payment Channel UID (for `"channel"` or MPP `"session"` intent)
4. Revenue settles to the game owner's earnings balance (subject to platform fee and payout settlement windows).

> **Note:** Unit tests via `t.call` invoke the Luau handler directly without the HTTP 402 edge gate. Live HTTP payment enforcement is covered by `chauffeur` (`chauffeur pay`) or an HTTP client sending an unpaid request first:

```bash
curl -i -X POST https://api.example.invalid/v1/<game_uid>/paid_oracle \
  -H 'Content-Type: application/json' \
  -d '{"prompt":"forecast"}'
```

Or pay automatically from a local wallet or Payment Channel with `chauffeur`:

```bash
chauffeur pay https://api.example.invalid/v1/<game_uid>/paid_oracle \
  --method POST --body '{"prompt":"forecast"}'
```

## Files

- [`paid_oracle.luau`](./paid_oracle.luau)
- [`paid_oracle.test.luau`](./paid_oracle.test.luau)
- [`lib/router.luau`](./lib/router.luau) and [`lib/guard.luau`](./lib/guard.luau), copied from [`base/lib`](../../base/lib/README.md)
