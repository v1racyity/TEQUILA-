import XCTest
@testable import VICECore

final class VICECoreTests: XCTestCase {
    func testReportCanBeCreatedAndCompared() {
        let report = VICEDeviceReport(
            operatingSystem: "Test OS",
            deviceModel: "Test device",
            processorCount: 6,
            physicalMemoryBytes: 6_000_000_000,
            metalAvailable: true,
            metalDeviceName: "Test GPU"
        )

        XCTAssertEqual(report.deviceModel, "Test device")
        XCTAssertTrue(report.metalAvailable)
        XCTAssertEqual(report.metalDeviceName, "Test GPU")
    }
}
