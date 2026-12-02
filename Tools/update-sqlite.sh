#!/usr/bin/env bash
#
# Re-vendor the official SQLite C amalgamation from sqlite.org at a verified
# release version.
#
# WHY THIS EXISTS:
# CSQLite keeps the official SQLite amalgamation (`sqlite3.c` + `sqlite3.h`)
# in-tree so SwiftPM builds identically across macOS, iOS, visionOS, Linux,
# Android, and Windows MSVC without relying on OS-bundled SQLite builds (which
# vary in version, compile options, and security patch level).
#
# SECURITY:
# Downloads are verified against the official SHA3-256 digest published in the
# machine-readable `PRODUCT,...` table on https://www.sqlite.org/download.html
# before any file in `Sources/CSQLiteC/` is replaced.
#
# Usage:
#   Tools/update-sqlite.sh             -> fetch the latest release on sqlite.org
#   Tools/update-sqlite.sh <X.Y.Z>     -> fetch a specific release (e.g. 3.55.0)
#   Tools/update-sqlite.sh --check     -> print pinned vs latest upstream without modifying files
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

DOWNLOAD_INDEX="https://www.sqlite.org/download.html"
DEST_C="Sources/CSQLiteC/sqlite3.c"
DEST_H="Sources/CSQLiteC/include/sqlite3.h"
VERSION_FILE=".upstream-version"
NOTICES_FILE="THIRD_PARTY_NOTICES.md"

for tool in curl python3 unzip; do
  command -v "$tool" >/dev/null 2>&1 || { echo "error: '$tool' is required on PATH" >&2; exit 1; }
done

mode="update"
requested_version=""
if [ "${1:-}" = "--check" ]; then
  mode="check"
elif [ -n "${1:-}" ]; then
  requested_version="$1"
fi

pinned="$(tr -d '[:space:]' < "$VERSION_FILE")"

work="$(mktemp -d)"
cleanup() { rm -rf "$work"; }
trap cleanup EXIT

echo "==> Fetching release catalog from ${DOWNLOAD_INDEX}"
curl -fsSL "$DOWNLOAD_INDEX" -o "$work/download.html"

meta="$(python3 - "$work/download.html" "$requested_version" <<'PY'
import re, sys

html = open(sys.argv[1], encoding="utf-8", errors="replace").read()
requested = sys.argv[2].strip()

# Official sqlite.org machine-readable block:
# PRODUCT,3.54.1,2026/sqlite-amalgamation-3540100.zip,2894123,<64-hex-sha3-256>
matches = re.findall(
    r"^PRODUCT,(\d+\.\d+\.\d+),(\d{4}/sqlite-amalgamation-\d+\.zip),(\d+),([0-9a-fA-F]{64})\s*$",
    html,
    re.MULTILINE,
)
if not matches:
    sys.exit("error: could not parse sqlite-amalgamation entry from download.html")

if requested:
    picked = [m for m in matches if m[0] == requested]
    if not picked:
        available = ", ".join(m[0] for m in matches)
        sys.exit(f"error: SQLite {requested} not listed on download.html (listed: {available})")
    version, relpath, size, sha3 = picked[0]
else:
    version, relpath, size, sha3 = matches[0]

print(f"{version}\t{relpath}\t{size}\t{sha3.lower()}")
PY
)"

IFS=$'\t' read -r latest relpath expected_size expected_sha3 <<< "$meta"
echo "    pinned=${pinned}  target=${latest}  archive=${relpath}"

if [ "$mode" = "check" ]; then
  if [ "$pinned" = "$latest" ]; then
    echo "Up to date (SQLite ${pinned})."
  else
    echo "Update available: ${pinned} -> ${latest} (sha3-256: ${expected_sha3})"
  fi
  exit 0
fi

archive_url="https://www.sqlite.org/${relpath}"
zip_path="$work/amalgamation.zip"
echo "==> Downloading ${archive_url}"
curl -fsSL "$archive_url" -o "$zip_path"

echo "==> Verifying file size and SHA3-256 digest"
python3 - "$zip_path" "$expected_size" "$expected_sha3" <<'PY'
import hashlib, os, sys

path, expected_size, expected_sha3 = sys.argv[1], int(sys.argv[2]), sys.argv[3].lower()
actual_size = os.path.getsize(path)
if actual_size != expected_size:
    sys.exit(f"error: size mismatch: expected {expected_size} bytes, got {actual_size}")

h = hashlib.sha3_256()
with open(path, "rb") as f:
    for chunk in iter(lambda: f.read(1 << 20), b""):
        h.update(chunk)
actual_sha3 = h.hexdigest().lower()
if actual_sha3 != expected_sha3:
    sys.exit(f"error: SHA3-256 mismatch:\n  expected: {expected_sha3}\n  actual:   {actual_sha3}")
print(f"    SHA3-256 verified: {actual_sha3}")
PY

echo "==> Extracting sqlite3.c and sqlite3.h"
unzip -q "$zip_path" -d "$work/extracted"
extracted_c="$(find "$work/extracted" -name 'sqlite3.c' -print -quit)"
extracted_h="$(find "$work/extracted" -name 'sqlite3.h' -print -quit)"
if [ -z "$extracted_c" ] || [ -z "$extracted_h" ]; then
  echo "error: sqlite3.c or sqlite3.h missing from downloaded archive" >&2
  exit 1
fi

cp "$extracted_c" "$DEST_C"
cp "$extracted_h" "$DEST_H"

echo "==> Updating ${VERSION_FILE} and ${NOTICES_FILE} to ${latest}"
printf '%s\n' "$latest" > "$VERSION_FILE"
python3 - "$NOTICES_FILE" "$latest" <<'PY'
import pathlib, re, sys

p = pathlib.Path(sys.argv[1])
version = sys.argv[2]
text = p.read_text(encoding="utf-8")
updated, count = re.subn(
    r"\*\*Upstream Version:\*\* `[^`]+`",
    f"**Upstream Version:** `{version}`",
    text,
)
if count != 1:
    sys.exit(f"error: expected 1 Upstream Version line in {p}, found {count}")
p.write_text(updated, encoding="utf-8")
PY

echo "==> Verifying version consistency"
python3 Tools/check-upstream-version.py

cat <<DONE

Done — SQLite amalgamation updated to ${latest} (SHA3-256 verified).

Next steps:
  1. Review changes & release log: https://www.sqlite.org/releaselog/${latest//./_}.html
  2. Run tests:                    swift test
  3. Commit and push to main, wait for CI (Linux, macOS, Windows) to pass.
  4. Tag release:                  git tag ${latest} && git push origin ${latest}
  5. Bump FianchettoKit/Package.swift to from: "${latest}" and run StoreEngineTests.
DONE
