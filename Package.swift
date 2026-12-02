// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CSQLite",
    platforms: [
        .iOS(.v15),
        .macOS(.v13),
    ],
    products: [
        .library(name: "CSQLite", targets: ["CSQLite"]),
    ],
    targets: [
        .target(
            name: "CSQLiteC",
            path: "Sources/CSQLiteC",
            exclude: ["sqlite3.c"],
            cSettings: [
                .define("SQLITE_THREADSAFE", to: "1"),
                .define("SQLITE_DQS", to: "0"),
                .define("SQLITE_DEFAULT_MEMSTATUS", to: "0"),
                .define("SQLITE_DEFAULT_WAL_SYNCHRONOUS", to: "2"),
                .define("SQLITE_LIKE_DOESNT_MATCH_BLOBS"),
                .define("SQLITE_OMIT_DEPRECATED"),
                .define("SQLITE_OMIT_SHARED_CACHE"),
                .define("SQLITE_OMIT_LOAD_EXTENSION"),
                .define("SQLITE_ENABLE_DESERIALIZE"),
                .define("SQLITE_ENABLE_FTS5"),
                .define("SQLITE_ENABLE_API_ARMOR"),
            ],
            linkerSettings: [
                .linkedLibrary("m", .when(platforms: [.linux, .android])),
            ]
        ),
        .target(
            name: "CSQLite",
            dependencies: ["CSQLiteC"],
            path: "Sources/CSQLite"
        ),
        .testTarget(
            name: "CSQLiteTests",
            dependencies: ["CSQLite"]
        ),
    ]
)
