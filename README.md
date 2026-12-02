# CSQLite

Portable Swift Package Manager wrapper around the untouched upstream SQLite C amalgamation for macOS, iOS, visionOS, Linux, Android, and Windows (`x86_64-unknown-windows-msvc`).

## Highlights
- `swift-tools-version: 6.0` with **zero `.unsafeFlags`** (eligible as a version-pinned SPM dependency).
- Safe cross-platform compile defaults: `SQLITE_THREADSAFE=1`, `SQLITE_DQS=0`, `SQLITE_DEFAULT_WAL_SYNCHRONOUS=2`, `SQLITE_OMIT_LOAD_EXTENSION`, `SQLITE_ENABLE_DESERIALIZE`, `SQLITE_ENABLE_FTS5`, `SQLITE_ENABLE_API_ARMOR`.
- Platform-guarded `.linkedLibrary("m", .when(platforms: [.linux, .android]))` so Windows MSVC links cleanly without `m.lib`.
- Compiles with zero warnings under Xcode Clang modules and multi-target Xcode code-coverage builds.

## Upstream Watch & Security Update Workflow

Modeled after `SwiftStockfish` and `SwiftReckless`:

1. **Daily Upstream Watch (`.github/workflows/upstream-watch.yml`)** — checks the official machine-readable `PRODUCT,...` catalog on `https://www.sqlite.org/download.html` daily against `.upstream-version`. When a new upstream SQLite release appears, it opens one idempotent `upstream-update` tracking issue (`.github/upstream-watch-issue.md`) with links to the official release log, `https://www.sqlite.org/cves.html`, and the published SHA3-256 digest. It never auto-mutates the repo.
2. **SHA3-256 Verified Update Script (`Tools/update-sqlite.sh`)** — run `Tools/update-sqlite.sh --check` to inspect status or `Tools/update-sqlite.sh <X.Y.Z>` to download the official amalgamation zip from `sqlite.org`, verify its exact byte size and SHA3-256 digest before touching the tree, replace `Sources/CSQLiteC/sqlite3.c` and `include/sqlite3.h`, update `.upstream-version` and `THIRD_PARTY_NOTICES.md`, and run `Tools/check-upstream-version.py`.
3. **Cross-Platform CI (`.github/workflows/ci.yml`)** — verifies version/notices agreement and runs `swift test` on Linux (`x86_64`), macOS, and Windows (`x86_64-msvc`) on every push and pull request.
