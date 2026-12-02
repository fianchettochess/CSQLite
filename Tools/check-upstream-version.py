#!/usr/bin/env python3
"""Verify `.upstream-version`, `sqlite3.h`, and `THIRD_PARTY_NOTICES.md` agree."""
from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
VERSION_FILE = ROOT / ".upstream-version"
HEADER_FILE = ROOT / "Sources" / "CSQLiteC" / "include" / "sqlite3.h"
NOTICES_FILE = ROOT / "THIRD_PARTY_NOTICES.md"


def main() -> int:
    pinned = VERSION_FILE.read_text(encoding="utf-8").strip()
    if not re.fullmatch(r"\d+\.\d+\.\d+", pinned):
        print(f"error: invalid .upstream-version value: {pinned!r}", file=sys.stderr)
        return 1

    header_text = HEADER_FILE.read_text(encoding="utf-8", errors="replace")
    match = re.search(r'^#define\s+SQLITE_VERSION\s+"([^"]+)"', header_text, re.MULTILINE)
    if not match:
        print(f"error: could not find SQLITE_VERSION in {HEADER_FILE}", file=sys.stderr)
        return 1
    header_version = match.group(1)
    if header_version != pinned:
        print(
            f"error: version mismatch: .upstream-version={pinned} vs sqlite3.h={header_version}",
            file=sys.stderr,
        )
        return 1

    notices_text = NOTICES_FILE.read_text(encoding="utf-8")
    expected_notice = f"**Upstream Version:** `{pinned}`"
    if expected_notice not in notices_text:
        print(
            f"error: {NOTICES_FILE.name} must contain {expected_notice!r}",
            file=sys.stderr,
        )
        return 1

    print(f"OK: .upstream-version, sqlite3.h, and THIRD_PARTY_NOTICES.md all match SQLite {pinned}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
