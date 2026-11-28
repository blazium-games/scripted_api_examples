# Route & Error Payloads

Structured JSON contracts and `curl` examples for every base feature route and every platform error code (`4300`–`4324`).

> All examples use the RFC 2606 placeholder host `https://api.example.invalid` and placeholder credentials (`<player-token>`, `<service-key>`). Replace `https://api.example.invalid` with your deployment base URL (`https://sapi.blazium.online` in production).

## Envelope Formats

### Base Feature Success Envelope (`lib/router.ok`)

```json
{
  "ok": true,
  "data": {},
  "server_time": 1764300000,
  "state_version": 1
}
```

### Base Feature Error Envelope (`lib/router.fail`)

```json
{
  "ok": false,
  "error": {
    "key": "already_claimed",
    "message": "today's reward was already claimed",
    "next_claim_in": 43200
  }
}
```

### Platform Error Envelope (`4300`–`4324`)

```json
{
  "ok": false,
  "error": {
    "code": 4323,
    "key": "feature_disabled",
    "message": "the economy feature is not enabled for this game",
    "feature": "economy"
  }
}
```

## Files

- [`errors.json`](./errors.json) — Platform error codes `4300`–`4324`
- [`routes/hub.json`](./routes/hub.json)
- [`routes/daily.json`](./routes/daily.json)
- [`routes/wheel.json`](./routes/wheel.json)
- [`routes/chests.json`](./routes/chests.json)
- [`routes/quests.json`](./routes/quests.json)
- [`routes/leaderboards.json`](./routes/leaderboards.json)
- [`routes/competitions.json`](./routes/competitions.json)
- [`routes/economy.json`](./routes/economy.json)
- [`routes/lives.json`](./routes/lives.json)
- [`routes/meta.json`](./routes/meta.json)
