# `webhook-send` — Post-Commit Outbound Webhooks (`webhook.send`)

Queues HTTPS webhooks using `webhook.send(url, body, options?)`.

- Webhooks only dispatch **after** the request commits successfully (if the handler raises or returns an error before committing, queued effects are discarded).
- Requires `"webhook"` in `uses` and the target host in `http.allow`.
- Pass `{ secret = "webhook_signing_key" }` (and add `"secrets"` to `uses`) to sign webhook payloads with a write-only game secret.

## Files

- [`notify.luau`](./notify.luau)
- [`webhook_send.test.luau`](./webhook_send.test.luau)
