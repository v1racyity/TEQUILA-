import Foundation
#if canImport(Metal)
import Metal
#endif

/// Result of compiling a tiny runtime Metal shader.
/// A successful result confirms basic Metal shader/pipeline creation only;
/// it does not measure game compatibility or sustained GPU performance.
public struct VICEGraphicsReport: Codable, Equatable {
    public let metalAvailable: Bool
    public let deviceName: String?
    public let commandQueueAvailable: Bool
    public let shaderCompilationSucceeded: Bool
    public let renderPipelineCreationSucceeded: Bool
    public let diagnostic: String

    public init(
        metalAvailable: Bool,
        deviceName: String?,
        commandQueueAvailable: Bool,
        shaderCompilationSucceeded: Bool,
        renderPipelineCreationSucceeded: Bool,
        diagnostic: String
    ) {
        self.metalAvailable = metalAvailable
        self.deviceName = deviceName
        self.commandQueueAvailable = commandQueueAvailable
        self.shaderCompilationSucceeded = shaderCompilationSucceeded
        self.renderPipelineCreationSucceeded = renderPipelineCreationSucceeded
        self.diagnostic = diagnostic
    }

    /// Runs a small, local Metal setup check using public Apple APIs.
    public static func runProbe() -> VICEGraphicsReport {
        #if canImport(Metal)
        guard let device = MTLCreateSystemDefaultDevice() else {
            return VICEGraphicsReport(
                metalAvailable: false,
                deviceName: nil,
                commandQueueAvailable: false,
                shaderCompilationSucceeded: false,
                renderPipelineCreationSucceeded: false,
                diagnostic: "No Metal device is available on this system."
            )
        }

        guard device.makeCommandQueue() != nil else {
            return VICEGraphicsReport(
                metalAvailable: true,
                deviceName: device.name,
                commandQueueAvailable: false,
                shaderCompilationSucceeded: false,
                renderPipelineCreationSucceeded: false,
                diagnostic: "Metal device found, but command queue creation failed."
            )
        }

        let shaderSource = """
        #include <metal_stdlib>
        using namespace metal;

        struct VICEVertexOut {
            float4 position [[position]];
            float4 color;
        };

        vertex VICEVertexOut vice_vertex(uint vertexID [[vertex_id]]) {
            constexpr float2 positions[3] = {
                float2(0.0, 0.65),
                float2(-0.65, -0.55),
                float2(0.65, -0.55)
            };
            constexpr float4 colors[3] = {
                float4(1.0, 0.25, 0.55, 1.0),
                float4(0.25, 0.75, 1.0, 1.0),
                float4(0.75, 0.45, 1.0, 1.0)
            };

            VICEVertexOut out;
            out.position = float4(positions[vertexID], 0.0, 1.0);
            out.color = colors[vertexID];
            return out;
        }

        fragment float4 vice_fragment(VICEVertexOut in [[stage_in]]) {
            return in.color;
        }
        """

        do {
            let library = try device.makeLibrary(source: shaderSource, options: nil)
            guard
                let vertex = library.makeFunction(name: "vice_vertex"),
                let fragment = library.makeFunction(name: "vice_fragment")
            else {
                return VICEGraphicsReport(
                    metalAvailable: true,
                    deviceName: device.name,
                    commandQueueAvailable: true,
                    shaderCompilationSucceeded: true,
                    renderPipelineCreationSucceeded: false,
                    diagnostic: "Shader library compiled, but expected shader functions were not found."
                )
            }

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertex
            descriptor.fragmentFunction = fragment
            descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm

            _ = try device.makeRenderPipelineState(descriptor: descriptor)

            return VICEGraphicsReport(
                metalAvailable: true,
                deviceName: device.name,
                commandQueueAvailable: true,
                shaderCompilationSucceeded: true,
                renderPipelineCreationSucceeded: true,
                diagnostic: "Metal device, shader compilation, and render pipeline creation succeeded."
            )
        } catch {
            return VICEGraphicsReport(
                metalAvailable: true,
                deviceName: device.name,
                commandQueueAvailable: true,
                shaderCompilationSucceeded: false,
                renderPipelineCreationSucceeded: false,
                diagnostic: "Metal probe failed: \(error.localizedDescription)"
            )
        }
        #else
        return VICEGraphicsReport(
            metalAvailable: false,
            deviceName: nil,
            commandQueueAvailable: false,
            shaderCompilationSucceeded: false,
            renderPipelineCreationSucceeded: false,
            diagnostic: "Metal is not available in this build environment."
        )
        #endif
    }
}
