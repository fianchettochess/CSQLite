# CSQLite

Portable Swift Package Manager wrapper around the untouched upstream SQLite 3.54.1 C amalgamation for macOS, iOS, Linux, Android, and Windows (`x86_64-unknown-windows-msvc`).

## Highlights
- `swift-tools-version: 6.0` with **zero `.unsafeFlags`** (eligible as a version-pinned SPM dependency).
- Safe cross-platform compile defaults: `SQLITE_THREADSAFE=1`, `SQLITE_DQS=0`, `SQLITE_DEFAULT_WAL_SYNCHRONOUS=2`, `SQLITE_OMIT_LOAD_EXTENSION`, `SQLITE_ENABLE_DESERIALIZE`, `SQLITE_ENABLE_FTS5`, `SQLITE_ENABLE_API_ARMOR`.
- Platform-guarded `.linkedLibrary("m", .when(platforms: [.linux, .android]))` so Windows MSVC links cleanly without `m.lib`.
- Compiles with zero warnings under Xcode Clang modules.
