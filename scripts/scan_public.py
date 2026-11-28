#!/usr/bin/env python3
"""Scan the repository to ensure no secrets, internal hostnames, IPs, or staff-only routes leak."""

from __future__ import annotations

import ipaddress
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SKIP_DIRS = {".git", "__pycache__", "node_modules", ".luau-analyze"}
SKIP_SUFFIXES = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".exe", ".dll", ".zip"}

# Constructed via concatenation so this scanner can scan every file, including itself.
BANNED_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("blazium_api_key", re.compile(r"\b" + "bgames" + r"_")),
    ("stripe_live_key", re.compile(r"\b" + "sk" + r"_live")),
    ("stripe_test_key", re.compile(r"\b" + "sk" + r"_test")),
    ("webhook_secret", re.compile(r"\b" + "whsec" + r"_")),
    ("github_pat", re.compile(r"\b(?:ghp|gho|ghu|ghs)_[A-Za-z0-9]{10,}|\bgithub_pat_[A-Za-z0-9_]{10,}")),
    ("aws_access_key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("internal_route", re.compile(r"(?<!examples)(?:/" + "internal" + r"(?:/|(?![A-Za-z0-9_-])))")),
    ("admin_mail_route", re.compile(r"(?:/" + "admin" + r"/mail\b|mail/" + r"send\b)")),
    ("internal_hostname", re.compile(r"\b(?!guard\." + "internal" + r"\b)[a-z0-9-]+(?:\.[a-z0-9-]+)*\.(?:" + "internal" + r"|local|corp|lan)\b(?!\()", re.IGNORECASE)),
    ("docker_host", re.compile(r"\bhost\.docker\." + "internal" + r"\b", re.IGNORECASE)),
    ("localhost_ref", re.compile(r"\b" + "local" + r"host\b", re.IGNORECASE)),
    ("ipv6_literal", re.compile(r"(?<![A-Za-z0-9_:])" + ":" + r":1(?![A-Za-z0-9_:])|\b(?:fe80|fc00|fd00):[0-9a-f:]+|\b2001:db8:[0-9a-f:]+", re.IGNORECASE)),
]

IPV4_RE = re.compile(r"\b(\d{1,3}(?:\.\d{1,3}){3})\b")

# Byte-identical upstream mirror comment line in base/hub.luau (also mirrored in public games_cli).
ALLOWLISTED_LINES: dict[str, set[str]] = {
    "base/hub.luau": {
        "-- callers only: POST /" + "internal" + "/games/{game}/merge-user runs it after a guest signs in. A feature that is not in the pack or",
    },
}


def check_ipv4(rel: str, lineno: int, line: str, findings: list[str]) -> None:
    for m in IPV4_RE.finditer(line):
        raw = m.group(1)
        try:
            ipaddress.IPv4Address(raw)
        except ValueError:
            continue
        findings.append(f"{rel}:{lineno}: IPv4 address literal not allowed ({raw})")


def scan_file(path: Path, findings: list[str]) -> None:
    rel = path.relative_to(ROOT).as_posix()
    try:
        text = path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        return

    allowed = ALLOWLISTED_LINES.get(rel, set())
    for lineno, line in enumerate(text.splitlines(), start=1):
        if line in allowed:
            continue
        for label, pat in BANNED_PATTERNS:
            if pat.search(line):
                findings.append(f"{rel}:{lineno}: disallowed {label}: {line.strip()[:120]}")
        check_ipv4(rel, lineno, line, findings)


def main() -> int:
    findings: list[str] = []
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file():
            continue
        if any(part in SKIP_DIRS for part in path.parts):
            continue
        if path.suffix.lower() in SKIP_SUFFIXES:
            continue
        scan_file(path, findings)

    if findings:
        for f in findings:
            print(f"FAIL: {f}", file=sys.stderr)
        return 1
    print("OK: public repository hygiene scan passed with 0 findings.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
