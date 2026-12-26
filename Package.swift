// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VICECore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "VICECore", targets: ["VICECore"])
    ],
    targets: [
        .target(name: "VICECore"),
        .testTarget(name: "VICECoreTests", dependencies: ["VICECore"])
    ]
)
