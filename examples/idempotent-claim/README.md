# `idempotent-claim` — Safe Retries & One-Time Grants

Combines two complementary idempotency mechanisms:

1. **HTTP `Idempotency-Key` header**: send `Idempotency-Key: <uuid>` on `POST` requests so network retries within 24 hours replay the exact stored response (`Idempotent-Replayed: true`). Passing the same key while the first request is in flight returns `409` (`4318` `idempotency_conflict`).
2. **State-level `data.user:get_versioned` + `data.user:cas`**: guarantees a named reward can only ever be granted once, even across separate requests without the same `Idempotency-Key`.

## Usage

```bash
curl -sS -X POST "https://api.example.invalid/v1/my-game/claim" \
  -H "Authorization: Bearer <player-token>" \
  -H "Idempotency-Key: 550e8400-e29b-41d4-a716-446655440000" \
  -H "Content-Type: application/json" \
  -d '{"reward_id":"welcome_pack"}'
```
