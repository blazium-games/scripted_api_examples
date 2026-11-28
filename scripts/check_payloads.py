#!/usr/bin/env python3
"""Validate JSON syntax, error code completeness (4300-4324), route payload parity, and example structure."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

BASE_FEATURES = [
    "hub",
    "daily",
    "wheel",
    "chests",
    "quests",
    "leaderboards",
    "competitions",
    "economy",
    "lives",
    "meta",
]

ACTION_RE = re.compile(r'actions\["(GET|POST|CALL):([^"]+)"\]\s*=')
FAIL_RE = re.compile(r'router\.fail\(\s*(\d+)\s*,\s*"([^"]+)"')
TEST_CALL_RE = re.compile(r't\.call\(\s*"([a-z0-9_-]+)/([a-z0-9_/-]+)"')


def check_all_json(errors: list[str]) -> None:
    for path in sorted(ROOT.rglob("*.json")):
        if ".git" in path.parts or "node_modules" in path.parts:
            continue
        try:
            json.loads(path.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"invalid JSON in {path.relative_to(ROOT)}: {exc}")

    luaurc = ROOT / ".luaurc"
    if luaurc.exists():
        try:
            json.loads(luaurc.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"invalid JSON in .luaurc: {exc}")


def check_platform_errors(errors: list[str]) -> None:
    path = ROOT / "payloads" / "errors.json"
    if not path.exists():
        errors.append("missing payloads/errors.json")
        return
    doc = json.loads(path.read_text(encoding="utf-8"))
    entries = doc.get("errors", [])
    seen_codes: set[int] = set()
    for item in entries:
        code = item.get("code")
        key = item.get("key")
        status = item.get("http_status")
        ex = item.get("example", {})
        if not isinstance(code, int) or not isinstance(key, str) or not isinstance(status, int):
            errors.append(f"malformed entry in payloads/errors.json: {item!r}")
            continue
        seen_codes.add(code)
        if ex.get("ok") is not False:
            errors.append(f"payloads/errors.json {code} example.ok must be false")
        ex_err = ex.get("error", {})
        if ex_err.get("code") != code or ex_err.get("key") != key:
            errors.append(f"payloads/errors.json {code} example mismatch: {ex_err!r}")
    expected = set(range(4300, 4325))
    missing = sorted(expected - seen_codes)
    extra = sorted(seen_codes - expected)
    if missing:
        errors.append(f"payloads/errors.json missing codes: {missing}")
    if extra:
        errors.append(f"payloads/errors.json unexpected codes: {extra}")


def check_feature_routes(errors: list[str]) -> None:
    for feature in BASE_FEATURES:
        luau_path = ROOT / "base" / f"{feature}.luau"
        json_path = ROOT / "payloads" / "routes" / f"{feature}.json"
        if not luau_path.exists():
            errors.append(f"missing {luau_path.relative_to(ROOT)}")
            continue
        if not json_path.exists():
            errors.append(f"missing {json_path.relative_to(ROOT)}")
            continue

        luau_text = luau_path.read_text(encoding="utf-8")
        doc = json.loads(json_path.read_text(encoding="utf-8"))

        if doc.get("feature") != feature:
            errors.append(f"{json_path.relative_to(ROOT)}: feature field must be {feature!r}")

        luau_http_actions: set[str] = set()
        luau_call_actions: set[str] = set()
        for method, action in ACTION_RE.findall(luau_text):
            tag = f"{method}:{action}"
            if method == "CALL":
                luau_call_actions.add(tag)
            else:
                luau_http_actions.add(tag)

        doc_http_actions: set[str] = set()
        doc_errors_by_pair: set[tuple[int, str]] = set()
        for route in doc.get("routes", []):
            tag = route.get("action")
            if not isinstance(tag, str):
                errors.append(f"{json_path.relative_to(ROOT)}: route missing action string")
                continue
            doc_http_actions.add(tag)
            env = route.get("success", {}).get("envelope", {})
            if env.get("ok") is not True or "data" not in env:
                errors.append(f"{json_path.relative_to(ROOT)} {tag}: invalid success envelope")
            curl = route.get("curl", "")
            if not curl or "https://api.example.invalid/" not in curl:
                errors.append(f"{json_path.relative_to(ROOT)} {tag}: curl must use https://api.example.invalid/")
            for err in route.get("errors", []):
                st = err.get("status")
                k = err.get("key")
                if isinstance(st, int) and isinstance(k, str):
                    doc_errors_by_pair.add((st, k))
                    eenv = err.get("envelope", {})
                    if eenv.get("ok") is not False or eenv.get("error", {}).get("key") != k:
                        errors.append(f"{json_path.relative_to(ROOT)} {tag}: error envelope mismatch for {k}")

        doc_call_actions: set[str] = set()
        for act in doc.get("internal_actions", []):
            tag = act.get("action")
            if isinstance(tag, str):
                doc_call_actions.add(tag)
            for err in act.get("errors", []):
                st = err.get("status")
                k = err.get("key")
                if isinstance(st, int) and isinstance(k, str):
                    doc_errors_by_pair.add((st, k))

        if luau_http_actions != doc_http_actions:
            errors.append(
                f"{feature}: HTTP actions mismatch: luau={sorted(luau_http_actions)} json={sorted(doc_http_actions)}"
            )
        if luau_call_actions != doc_call_actions:
            errors.append(
                f"{feature}: CALL actions mismatch: luau={sorted(luau_call_actions)} json={sorted(doc_call_actions)}"
            )

        for status_s, key in FAIL_RE.findall(luau_text):
            pair = (int(status_s), key)
            if pair not in doc_errors_by_pair:
                errors.append(f"{feature}: router.fail{pair} in base/{feature}.luau is not documented in {json_path.name}")

        test_path = ROOT / "base" / f"{feature}.test.luau"
        if test_path.exists():
            test_text = test_path.read_text(encoding="utf-8")
            known_actions = {a.split(":", 1)[1] for a in (doc_http_actions | doc_call_actions)}
            for target_feat, target_act in TEST_CALL_RE.findall(test_text):
                if target_feat == feature and target_act != "nope" and target_act not in known_actions:
                    errors.append(f"{test_path.name} calls unknown {feature}/{target_act}")


def check_examples(errors: list[str]) -> None:
    examples_dir = ROOT / "examples"
    if not examples_dir.is_dir():
        errors.append("missing examples/ directory")
        return
    for folder in sorted(p for p in examples_dir.iterdir() if p.is_dir()):
        luau_files = [p for p in folder.glob("*.luau") if not p.name.endswith(".test.luau")]
        test_files = list(folder.glob("*.test.luau"))
        readme = folder / "README.md"
        if not luau_files:
            errors.append(f"examples/{folder.name}: missing top-level logic .luau file")
        if not test_files:
            errors.append(f"examples/{folder.name}: missing *.test.luau file")
        if not readme.is_file():
            errors.append(f"examples/{folder.name}: missing README.md")


def main() -> int:
    errors: list[str] = []
    check_all_json(errors)
    check_platform_errors(errors)
    check_feature_routes(errors)
    check_examples(errors)
    if errors:
        for e in errors:
            print(f"ERROR: {e}", file=sys.stderr)
        return 1
    print(f"OK: JSON, error codes (4300-4324), {len(BASE_FEATURES)} base feature payload maps, and examples validated.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
