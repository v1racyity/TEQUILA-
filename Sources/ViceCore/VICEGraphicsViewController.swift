#if canImport(UIKit) && canImport(MetalKit)
import UIKit
import MetalKit

/// A minimal local Metal rendering test for PROJECT VICE.
/// Presents a rotating colored triangle; it is not a game emulator.
public final class VICEGraphicsViewController: UIViewController, MTKViewDelegate {
    private var metalView: MTKView!
    private var commandQueue: MTLCommandQueue?
    private var pipelineState: MTLRenderPipelineState?
    private var startTime = CACurrentMediaTime()

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue() else {
            showUnavailableMessage()
            return
        }

        commandQueue = queue
        let rendererView = MTKView(frame: view.bounds, device: device)
        rendererView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        rendererView.colorPixelFormat = .bgra8Unorm
        rendererView.clearColor = MTLClearColor(red: 0.025, green: 0.035, blue: 0.075, alpha: 1)
        rendererView.preferredFramesPerSecond = 60
        rendererView.delegate = self
        view.addSubview(rendererView)
        metalView = rendererView

        do {
            try buildPipeline(device: device, pixelFormat: rendererView.colorPixelFormat)
        } catch {
            showUnavailableMessage()
        }
    }

    private func buildPipeline(device: MTLDevice, pixelFormat: MTLPixelFormat) throws {
        let shader = """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexOut {
            float4 position [[position]];
            float3 color;
        };

        vertex VertexOut vice_vertex(uint id [[vertex_id]], constant float &angle [[buffer(0)]]) {
            constexpr float2 points[3] = {
                float2(0.0, 0.62),
                float2(-0.58, -0.48),
                float2(0.58, -0.48)
            };
            constexpr float3 colors[3] = {
                float3(1.0, 0.25, 0.62),
                float3(0.35, 0.55, 1.0),
                float3(0.55, 1.0, 0.82)
            };

            float c = cos(angle);
            float s = sin(angle);
            float2 p = points[id];
            float2 rotated = float2(p.x * c - p.y * s, p.x * s + p.y * c);

            VertexOut out;
            out.position = float4(rotated, 0.0, 1.0);
            out.color = colors[id];
            return out;
        }

        fragment float4 vice_fragment(VertexOut in [[stage_in]]) {
            return float4(in.color, 1.0);
        }
        """

        let library = try device.makeLibrary(source: shader, options: nil)
        guard let vertex = library.makeFunction(name: "vice_vertex"),
              let fragment = library.makeFunction(name: "vice_fragment") else {
            throw NSError(domain: "PROJECT_VICE", code: 1)
        }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertex
        descriptor.fragmentFunction = fragment
        descriptor.colorAttachments[0].pixelFormat = pixelFormat
        pipelineState = try device.makeRenderPipelineState(descriptor: descriptor)
    }

    public func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let pass = view.currentRenderPassDescriptor,
              let queue = commandQueue,
              let pipeline = pipelineState,
              let commandBuffer = queue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else {
            return
        }

        var angle = Float(CACurrentMediaTime() - startTime) * 0.55
        encoder.setRenderPipelineState(pipeline)
        encoder.setVertexBytes(&angle, length: MemoryLayout<Float>.size, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }

    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    private func showUnavailableMessage() {
        let label = UILabel()
        label.text = "Metal is unavailable on this device."
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.frame = view.bounds
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(label)
    }
}
#endif
