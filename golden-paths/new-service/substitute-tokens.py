#!/usr/bin/env python3
"""
pike-platform :: golden-paths/new-service/substitute-tokens.py

Replaces __TOKEN__ placeholders (see golden-paths/new-service/templates/
*/README.md's substitution convention) in every text file under a
directory, given a JSON file of {"TOKEN_NAME": "value"} pairs.

Deliberately does NOT fail if a value is missing for a token that
appears in the files — BACKLOG.md S19.3's design is "fail safe, don't
guess": whichever domain values genuinely aren't known yet (e.g. no
Container Apps environment provisioned for this domain, or E18's
registry work not done) should stay as visible __TOKEN__ placeholders,
not be replaced with an empty string or invented value. Instead, this
prints (as JSON, to stdout) which tokens actually got substituted and
which remain — the caller (github-repo-request-fulfillment.yml)
decides whether remaining tokens block the commit or just get flagged.

Usage:
  substitute-tokens.py <directory> <values.json>

Exit codes: 0 always, on a normal run — this script reports, it
doesn't judge whether remaining tokens are acceptable. A non-zero exit
means a real usage error (bad args, directory/file not found), not
"some tokens weren't substituted."
"""

import json
import re
import sys
from pathlib import Path

TOKEN_PATTERN = re.compile(r"__([A-Z][A-Z0-9_]*)__")

# Binary/large files this shouldn't touch even if they somehow contain
# a __LOOKS_LIKE_A_TOKEN__ byte sequence by coincidence.
SKIP_SUFFIXES = {".png", ".jpg", ".jpeg", ".gif", ".ico", ".woff", ".woff2", ".ttf"}


def is_text_file(path: Path) -> bool:
    if path.suffix.lower() in SKIP_SUFFIXES:
        return False
    try:
        path.read_text(encoding="utf-8")
        return True
    except (UnicodeDecodeError, IsADirectoryError):
        return False


def substitute_in_directory(directory: Path, values: dict) -> dict:
    substituted = set()
    remaining = set()

    for path in directory.rglob("*"):
        if not path.is_file() or not is_text_file(path):
            continue

        original = path.read_text(encoding="utf-8")

        def replace(match: "re.Match") -> str:
            token_name = match.group(1)
            if token_name in values and values[token_name] is not None:
                substituted.add(token_name)
                return str(values[token_name])
            remaining.add(token_name)
            return match.group(0)

        updated = TOKEN_PATTERN.sub(replace, original)
        if updated != original:
            path.write_text(updated, encoding="utf-8")

    return {
        "substituted": sorted(substituted),
        "remaining": sorted(remaining),
    }


def main() -> int:
    if len(sys.argv) != 3:
        print("Usage: substitute-tokens.py <directory> <values.json>", file=sys.stderr)
        return 1

    directory = Path(sys.argv[1])
    values_path = Path(sys.argv[2])

    if not directory.is_dir():
        print(f"::error::No such directory: {directory}", file=sys.stderr)
        return 1
    if not values_path.is_file():
        print(f"::error::No such values file: {values_path}", file=sys.stderr)
        return 1

    values = json.loads(values_path.read_text(encoding="utf-8"))
    result = substitute_in_directory(directory, values)
    print(json.dumps(result))
    return 0


if __name__ == "__main__":
    sys.exit(main())
