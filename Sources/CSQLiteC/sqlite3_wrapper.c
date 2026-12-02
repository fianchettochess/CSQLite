/*
 * Portable wrapper around the untouched upstream SQLite amalgamation.
 * Suppresses clang's Darwin-module MIN/MAX macro-ambiguity diagnostic without
 * modifying sqlite3.c or passing unsafe compiler flags in Package.swift.
 */
#if defined(__clang__)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wambiguous-macro"
#endif

#include "sqlite3.c"

#if defined(__clang__)
#pragma clang diagnostic pop
#endif
