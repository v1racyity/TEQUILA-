import Foundation
#if canImport(UIKit)
import UIKit
#endif
#if canImport(Metal)
import Metal
#endif

/// Diagnostic information exposed by public Apple APIs.
/// This is not a console compatibility or game-performance estimate.
public struct VICEDeviceReport: Codable, Equatable {
    public let operatingSystem: String
    public let deviceModel: String
    public let processorCount: Int
    public let physicalMemoryBytes: UInt64
    public let metalAvailable: Bool
    public let metalDeviceName: String?

    public static func collect() -> VICEDeviceReport {
        let info = ProcessInfo.processInfo
        let version = info.operatingSystemVersion
        let os = "\(info.operatingSystemVersionString) (\(version.majorVersion).\(version.minorVersion).\(version.patchVersion))"

        #if canImport(UIKit)
        let model = UIDevice.current.model
        #else
        let model = "Apple platform"
        #endif

        #if canImport(Metal)
        let gpu = MTLCreateSystemDefaultDevice()
        let gpuName = gpu?.name
        #else
        let gpuName: String? = nil
        #endif

        return VICEDeviceReport(
            operatingSystem: os,
            deviceModel: model,
            processorCount: info.processorCount,
            physicalMemoryBytes: info.physicalMemory,
            metalAvailable: gpuName != nil,
            metalDeviceName: gpuName
        )
    }
}
