# Contributing

Thanks for helping improve `blazium-games/scripted_api_examples`.

## Pull request flow

1. Fork or branch from `master` (never push directly to `master` after initial setup).
2. Keep every recipe focused, self-contained, and compliant with [AGENTS.md](./AGENTS.md):
   - Only use globals and methods declared in [`types/sapi.d.luau`](./types/sapi.d.luau).
   - Never include real keys, secrets, internal hostnames, or IP addresses. Use RFC 2606 `.invalid` placeholder domains (for example `https://api.example.invalid/...`) in HTTP/webhook examples and `curl` snippets.
   - Include a `*.test.luau` test file and short `README.md` in every folder under `examples/`.
3. Run the local checks before opening a PR:
   - `luau-analyze` (pinned Luau `0.743`) on all `.luau` scripts (excluding `types/sapi.d.luau`)
   - `python3 scripts/check_payloads.py`
   - `python3 scripts/scan_public.py`
   - If you have a `SapiServer` build (via WSL2/Linux or `chauffeur sapi test`), also run `--validate` and `--test` against `base/` and each folder in `examples/`.

## Syncing `base/` and `types/` from `games_sapi`

`base/*.luau`, `base/lib/*.luau`, and `types/sapi.d.luau` mirror the upstream engine templates and type definitions. Do not hand-edit the mirrored `.luau` files in `base/` or `types/sapi.d.luau`; update them via:

```bash
python3 scripts/sync_from_games_sapi.py --source /path/to/games_sapi
```

Then update any affected `base/<feature>/README.md` or `payloads/routes/<feature>.json` files, re-run `scripts/sync_from_games_sapi.py` and verify `git diff --exit-code` on the mirrored files, and run `scripts/check_payloads.py`.
