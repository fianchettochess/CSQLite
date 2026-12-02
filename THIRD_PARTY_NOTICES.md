# Third-Party Notices

This package vendors the official SQLite C amalgamation source (`sqlite3.c` and
`sqlite3.h`) under `Sources/CSQLiteC/`.

- **Component:** SQLite
- **Upstream Version:** `3.54.1` (pinned in `.upstream-version`)
- **Upstream URL:** https://www.sqlite.org/
- **License:** Public Domain (https://www.sqlite.org/copyright.html)
- **Update Procedure:** Run `Tools/update-sqlite.sh <version>` (verifies the
  official SHA3-256 digest published on `https://www.sqlite.org/download.html`).
