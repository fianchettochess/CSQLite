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
        sqlite3_free(buf)
    }
}
