## Summary

<!-- Describe what this PR adds or changes (new recipe, payload update, base sync, etc.). -->

## Checklist

- [ ] `luau-analyze` (`0.743`) passes on all `.luau` files (excluding `types/sapi.d.luau`)
- [ ] `python3 scripts/check_payloads.py` passes
- [ ] `python3 scripts/scan_public.py` passes
- [ ] New recipes include `*.luau`, `*.test.luau`, and `README.md`
- [ ] No secrets, real keys, internal hostnames, or IP literals added
- [ ] `base/` and `types/sapi.d.luau` were synced only via `scripts/sync_from_games_sapi.py` (if touched)
