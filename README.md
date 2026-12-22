<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/banner-dark.svg">
    <img src="docs/brand/banner-light.svg" alt="CSQLite" width="100%">
  </picture>
</p>

Self-contained SQLite 3 amalgamation Swift package for Apple, Linux, Android, and Windows (`x86_64-unknown-windows-msvc`). It owns the vendored upstream C amalgamation and cross-platform SwiftPM build flags; it intentionally leaves higher-level SQLite wrappers, migrations, and domain storage to callers such as [FianchettoKit](https://github.com/fianchettochess/FianchettoKit).

## Why it exists

System SQLite headers and build options differ widely across Apple SDKs, Linux distributions, Android NDKs, and Windows toolchains. Bundling the untouched official amalgamation with fixed compile-time flags (`SQLITE_THREADSAFE=1`, `SQLITE_DQS=0`, `SQLITE_DEFAULT_WAL_SYNCHRONOUS=2`, `SQLITE_OMIT_LOAD_EXTENSION`, `SQLITE_ENABLE_API_ARMOR`; serialize/deserialize are on by default since SQLite 3.36, and FTS5 is not compiled) gives every Fianchetto face identical SQLite behavior with zero `.unsafeFlags` and zero warnings under Xcode Clang modules.

## Symbol visibility and version tags

On ELF targets (Linux, Android) `sqlite3_*` symbols are hidden (`Sources/CSQLiteC/sqlite3_wrapper.c`), so a Fianchetto shared object never interposes with the system `libsqlite3` that GTK loads. Apple and Windows are unchanged.

The embedded SQLite version is in `.upstream-version` and `sqlite3_libversion()`. A package tag's patch number may run ahead of it when only this package changed: tags 3.54.2 and 3.54.3 shipped the 3.54.1 amalgamation (sqlite.org has published no later release than 3.54.1), and 3.54.4 is a package revision of the same amalgamation. Trust `.upstream-version`, not the tag.

## Requirements

| Requirement | Version / Support |
|---|---|
| Swift | 6.0+ (`swift-tools-version: 6.0`) |
| Platforms | macOS 13+, iOS 15+, Linux (`x86_64`), Android, Windows (`x86_64-unknown-windows-msvc`) |
| Dependencies | None (platform-guarded `-lm` on Linux and Android) |

## Installation

Add `CSQLite` to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/fianchettochess/CSQLite.git", from: "3.54.4")
```

## Products

- **`CSQLite`** — Swift re-export of the `CSQLiteC` C amalgamation target (`sqlite3.h`).

## Build & Test

```bash
python3 Tools/check-upstream-version.py
swift test
```

## Upstream Watch & Security Update Workflow

Modeled after `SwiftStockfish` and `SwiftReckless`:

1. **Daily Upstream Watch (`.github/workflows/upstream-watch.yml`)** — checks the official machine-readable `PRODUCT,...` catalog on `https://www.sqlite.org/download.html` daily against `.upstream-version`. When a new upstream SQLite release appears, it opens one idempotent `upstream-update` tracking issue (`.github/upstream-watch-issue.md`) with links to the official release log, `https://www.sqlite.org/cves.html`, and the published SHA3-256 digest. It never auto-mutates the repo.
2. **SHA3-256 Verified Update Script (`Tools/update-sqlite.sh`)** — run `Tools/update-sqlite.sh --check` to inspect status or `Tools/update-sqlite.sh <X.Y.Z>` to download the official amalgamation zip from `sqlite.org`, verify its exact byte size and SHA3-256 digest before touching the tree, replace `Sources/CSQLiteC/sqlite3.c` and `include/sqlite3.h`, update `.upstream-version` and `THIRD_PARTY_NOTICES.md`, and run `Tools/check-upstream-version.py`.
3. **Cross-Platform CI (`.github/workflows/ci.yml`)** — verifies version/notices agreement and runs `swift test` on Linux (`x86_64`), macOS, and Windows (`x86_64-msvc`) on every push and pull request.

## License

The vendored SQLite amalgamation is in the Public Domain; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for upstream provenance and license details.
