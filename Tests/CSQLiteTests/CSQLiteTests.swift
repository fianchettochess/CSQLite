import Testing
import CSQLite

@Suite("CSQLite smoke tests")
struct CSQLiteTests {
    @Test func versionThreadsafeAndSerializeRoundTrip() {
        let version = String(cString: sqlite3_libversion())
        #expect(version == "3.54.1")
        #expect(sqlite3_threadsafe() == 1)

        var db: OpaquePointer?
        #expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)
        defer { sqlite3_close_v2(db) }
        #expect(sqlite3_exec(db, "CREATE TABLE t(k TEXT PRIMARY KEY, v INT); INSERT INTO t VALUES ('a', 42);", nil, nil, nil) == SQLITE_OK)

        var size: sqlite3_int64 = 0
        let buf = sqlite3_serialize(db, "main", &size, 0)
        #expect(buf != nil && size > 0)
        // The kit's backup path calls sqlite3_deserialize; it must work with no
        // SQLITE_ENABLE_DESERIALIZE define (default-on since 3.36).
        var copy: OpaquePointer?
        #expect(sqlite3_open_v2(":memory:", &copy, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)
        defer { sqlite3_close_v2(copy) }
        if let buf {
            let rc = sqlite3_deserialize(copy, "main", buf, size, size,
                                         UInt32(SQLITE_DESERIALIZE_FREEONCLOSE | SQLITE_DESERIALIZE_RESIZEABLE))
            #expect(rc == SQLITE_OK)
            var stmt: OpaquePointer?
            #expect(sqlite3_prepare_v2(copy, "SELECT v FROM t WHERE k='a'", -1, &stmt, nil) == SQLITE_OK)
            #expect(sqlite3_step(stmt) == SQLITE_ROW && sqlite3_column_int(stmt, 0) == 42)
            sqlite3_finalize(stmt)
        }
    }
}
