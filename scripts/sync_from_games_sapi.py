#!/usr/bin/env python3
"""Sync mirrored base feature scripts and Luau type definitions from games_sapi."""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parent.parent


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def run_git(source: Path, args: list[str]) -> str:
    proc = subprocess.run(
        ["git", "-C", str(source), *args],
        capture_output=True,
        check=True,
    )
    return proc.stdout.decode("utf-8").strip()


def run_git_bytes(source: Path, args: list[str]) -> bytes:
    proc = subprocess.run(
        ["git", "-C", str(source), *args],
        capture_output=True,
        check=True,
    )
    return proc.stdout


def collect_from_git(source: Path, ref: str) -> tuple[str, dict[str, bytes], bytes]:
    sha = run_git(source, ["rev-parse", ref])
    tree_out = run_git(source, ["ls-tree", "-r", "--name-only", sha, "templates"])
    templates: dict[str, bytes] = {}
    for line in tree_out.splitlines():
        rel = line.strip()
        if not rel.startswith("templates/"):
            continue
        sub = rel[len("templates/") :]
        if sub.endswith(".luau") or sub.endswith(".lua"):
            templates[sub] = run_git_bytes(source, ["show", f"{sha}:{rel}"])
    types_bytes = run_git_bytes(source, ["show", f"{sha}:types/sapi.d.luau"])
    return sha, templates, types_bytes


def collect_from_fs(source: Path, ref: str) -> tuple[str, dict[str, bytes], bytes]:
    templates_dir = source / "templates"
    types_file = source / "types" / "sapi.d.luau"
    if not templates_dir.is_dir():
        raise FileNotFoundError(f"Missing templates directory: {templates_dir}")
    if not types_file.is_file():
        raise FileNotFoundError(f"Missing types file: {types_file}")

    sha = "unknown"
    if (source / ".git").exists():
        sha = run_git(source, ["rev-parse", ref])

    templates: dict[str, bytes] = {}
    for path in sorted(templates_dir.rglob("*")):
        if path.is_file() and (path.suffix in {".luau", ".lua"}):
            rel = path.relative_to(templates_dir).as_posix()
            templates[rel] = path.read_bytes()
    types_bytes = types_file.read_bytes()
    return sha, templates, types_bytes


def sync(source: Path, ref: str, from_fs: bool, check_only: bool) -> int:
    if not from_fs and (source / ".git").exists():
        sha, templates, types_bytes = collect_from_git(source, ref)
    else:
        sha, templates, types_bytes = collect_from_fs(source, ref)

    base_dir = REPO_ROOT / "base"
    types_dest = REPO_ROOT / "types" / "sapi.d.luau"
    source_json_dest = base_dir / "SOURCE.json"

    header = f"-- Source: blazium-games/games_sapi@{sha}\n".encode("utf-8")
    expected_types = header + types_bytes

    file_hashes = {
        rel: sha256_bytes(content) for rel, content in sorted(templates.items())
    }
    source_payload = {
        "repository": "blazium-games/games_sapi",
        "branch": ref,
        "commit": sha,
        "templates_path": "templates",
        "types_path": "types/sapi.d.luau",
        "types_sha256": sha256_bytes(types_bytes),
        "files": file_hashes,
    }
    expected_source_json = (
        json.dumps(source_payload, indent=2, sort_keys=True) + "\n"
    ).encode("utf-8")

    if check_only:
        errors: list[str] = []
        existing_luau = {
            p.relative_to(base_dir).as_posix()
            for p in base_dir.rglob("*")
            if p.is_file() and p.suffix in {".luau", ".lua"}
        }
        missing = sorted(set(templates) - existing_luau)
        extra = sorted(existing_luau - set(templates))
        if missing:
            errors.append(f"Missing mirrored files in base/: {missing}")
        if extra:
            errors.append(f"Unexpected .luau/.lua files in base/: {extra}")
        for rel, content in sorted(templates.items()):
            dest = base_dir / rel
            if dest.is_file() and dest.read_bytes() != content:
                errors.append(f"Byte mismatch in base/{rel}")
        if not types_dest.is_file() or types_dest.read_bytes() != expected_types:
            errors.append("types/sapi.d.luau does not match source")
        if (
            not source_json_dest.is_file()
            or source_json_dest.read_bytes() != expected_source_json
        ):
            errors.append("base/SOURCE.json does not match source")
        if errors:
            for err in errors:
                print(f"ERROR: {err}", file=sys.stderr)
            return 1
        print(f"OK: base/ and types/sapi.d.luau match games_sapi@{sha}")
        return 0

    base_dir.mkdir(parents=True, exist_ok=True)
    types_dest.parent.mkdir(parents=True, exist_ok=True)

    # Remove stale mirrored Luau scripts if any disappeared upstream, keeping READMEs.
    for existing in list(base_dir.rglob("*")):
        if existing.is_file() and existing.suffix in {".luau", ".lua"}:
            rel = existing.relative_to(base_dir).as_posix()
            if rel not in templates:
                existing.unlink()

    for rel, content in sorted(templates.items()):
        dest = base_dir / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(content)

    types_dest.write_bytes(expected_types)
    source_json_dest.write_bytes(expected_source_json)
    print(
        f"Synced {len(templates)} template files and types/sapi.d.luau from games_sapi@{sha}"
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Sync base/ and types/sapi.d.luau from a games_sapi checkout."
    )
    parser.add_argument(
        "--source",
        type=Path,
        default=REPO_ROOT.parent / "games_sapi",
        help="Path to the games_sapi repository (default: ../games_sapi)",
    )
    parser.add_argument(
        "--ref",
        default="master",
        help="Git ref/branch in games_sapi to read from (default: master)",
    )
    parser.add_argument(
        "--from-fs",
        action="store_true",
        help="Read files from the working tree instead of git show",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify byte-for-byte parity without writing files",
    )
    args = parser.parse_args()
    return sync(args.source.resolve(), args.ref, args.from_fs, args.check)


if __name__ == "__main__":
    raise SystemExit(main())
