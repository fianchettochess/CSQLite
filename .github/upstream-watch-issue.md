The upstream watcher found a newer **SQLite** release.

|  | version |
|---|---|
| Pinned here (`.upstream-version`) | `@PINNED@` |
| Latest upstream release | [`@LATEST@`](https://www.sqlite.org/releaselog/@LATEST_UNDERSCORE@.html) |
| Official amalgamation archive | `https://www.sqlite.org/@ARCHIVE@` |
| Official SHA3-256 | `@SHA3@` |
| SQLite CVE tracker | [sqlite.org/cves.html](https://www.sqlite.org/cves.html) |

CSQLite vendors the official SQLite C amalgamation under `Sources/CSQLiteC/` so every Fianchetto face (macOS, iOS, visionOS, Linux, Android, Windows MSVC) compiles the exact same version and compile-time hardening flags. Ingesting a new version is a deliberate, verified step — this issue is a reminder + checklist, not an automated change.

### Update checklist
- [ ] Review release notes ([`releaselog/@LATEST_UNDERSCORE@.html`](https://www.sqlite.org/releaselog/@LATEST_UNDERSCORE@.html)) and [CVE table](https://www.sqlite.org/cves.html) for security urgency and compile-option changes
- [ ] Re-vendor with SHA3-256 verification: `Tools/update-sqlite.sh @LATEST@`
- [ ] Run `swift test` locally (confirm 0 warnings on `sqlite3_wrapper.c` and passing smoke tests)
- [ ] Open a PR or push to `main` and confirm CI passes across Linux, macOS, and Windows
- [ ] Tag `@LATEST@` (matching the upstream SQLite version; use a patch bump only for wrapper-only fixes)
- [ ] Bump `FianchettoKit/Package.swift` + `Package.resolved` to `from: "@LATEST@"` and verify `StoreEngineTests` + Apple Xcode build

<sub>`Tools/update-sqlite.sh` verifies the official SHA3-256 digest and updates `.upstream-version` + `THIRD_PARTY_NOTICES.md` automatically.</sub>

<sub>Opened automatically by `.github/workflows/upstream-watch.yml`; it will not be re-created for `@LATEST@`.</sub>
