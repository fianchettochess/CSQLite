/*
 * Portable wrapper around the untouched upstream SQLite amalgamation.
 * Suppresses clang's Darwin-module MIN/MAX macro-ambiguity diagnostic without
 * modifying sqlite3.c or passing unsafe compiler flags in Package.swift.
 */
#if defined(__clang__)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wambiguous-macro"
#endif

/*
 * ELF only (Linux, Android): do not export sqlite3_* from the final binary.
 * A shared object that exports them interposes with, or is interposed by, the
 * system libsqlite3 that GTK and other libraries load into the same process.
 * Hidden symbols still resolve at static link time inside this package's
 * consumers. sqlite3.h defaults SQLITE_API to nothing, so defining it here,
 * before the amalgamation includes the header, hides every public entry point.
 * Mach-O and PE are untouched (Apple behaviour unchanged).
 */
#if defined(__ELF__) && !defined(SQLITE_API)
#define SQLITE_API __attribute__((visibility("hidden")))
#endif

#include "sqlite3.c"

#if defined(__clang__)
#pragma clang diagnostic pop
#endif
