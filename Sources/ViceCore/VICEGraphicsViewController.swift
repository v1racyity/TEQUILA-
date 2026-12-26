#if canImport(UIKit) && canImport(MetalKit)
import UIKit
import MetalKit

/// A minimal local Metal rendering test with a touch joystick.
/// This is a graphics/input prototype, not a game emulator.
public final class VICEGraphicsViewController: UIViewController, MTKViewDelegate {
    private var metalView: MTKView!
    private var commandQueue: MTLCommandQueue?
    private var pipelineState: MTLRenderPipelineState?
    private var startTime = CACurrentMediaTime()
    private var joystickVector = SIMD2<Float>(repeating: 0)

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
            addJoystick()
        } catch {
            showUnavailableMessage()
        }
    }

    private func addJoystick() {
        let joystick = VICEJoystickView()
        joystick.translatesAutoresizingMaskIntoConstraints = false
        joystick.onChange = { [weak self] vector in
            self?.joystickVector = vector
        }
        view.addSubview(joystick)

        NSLayoutConstraint.activate([
            joystick.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            joystick.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            joystick.widthAnchor.constraint(equalToConstant: 144),
            joystick.heightAnchor.constraint(equalToConstant: 144)
        ])
    }

    private func buildPipeline(device: MTLDevice, pixelFormat: MTLPixelFormat) throws {
        let shader = """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexOut {
            float4 position [[position]];
            float3 color;
        };

        vertex VertexOut vice_vertex(uint id [[vertex_id]], constant float4 &control [[buffer(0)]]) {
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

            float c = cos(control.x);
            float s = sin(control.x);
            float2 p = points[id];
            float2 rotated = float2(p.x * c - p.y * s, p.x * s + p.y * c);
            rotated += control.yz;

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

        let elapsed = Float(CACurrentMediaTime() - startTime)
        let direction = joystickVector
        var control = SIMD4<Float>(
            elapsed * 0.55,
            direction.x * 0.48,
            -direction.y * 0.48,
            0
        )
        encoder.setRenderPipelineState(pipeline)
        encoder.setVertexBytes(&control, length: MemoryLayout<SIMD4<Float>>.size, index: 0)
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

private final class VICEJoystickView: UIView {
    var onChange: ((SIMD2<Float>) -> Void)?

    private let baseView = UIView()
    private let thumbView = UIView()
    private let travelRadius: CGFloat = 43

    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = false

        baseView.backgroundColor = UIColor.white.withAlphaComponent(0.16)
        baseView.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        baseView.layer.borderWidth = 1.5
        baseView.layer.cornerRadius = 72
        baseView.isUserInteractionEnabled = false
        addSubview(baseView)

        thumbView.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.9)
        thumbView.layer.borderColor = UIColor.white.withAlphaComponent(0.8).cgColor
        thumbView.layer.borderWidth = 1.5
        thumbView.layer.cornerRadius = 27
        thumbView.isUserInteractionEnabled = false
        addSubview(thumbView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        baseView.frame = bounds
        thumbView.bounds = CGRect(x: 0, y: 0, width: 54, height: 54)
        thumbView.center = CGPoint(x: bounds.midX, y: bounds.midY)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        updateJoystick(from: touches.first)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        updateJoystick(from: touches.first)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        resetJoystick()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        resetJoystick()
    }

    private func updateJoystick(from touch: UITouch?) {
        guard let touch else { return }
        let point = touch.location(in: self)
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let dx = point.x - center.x
        let dy = point.y - center.y
        let distance = hypot(dx, dy)
        let scale = distance > travelRadius ? travelRadius / distance : 1
        let limitedX = dx * scale
        let limitedY = dy * scale

        thumbView.center = CGPoint(x: center.x + limitedX, y: center.y + limitedY)
        onChange?(SIMD2<Float>(
            Float(limitedX / travelRadius),
            Float(limitedY / travelRadius)
        ))
    }

    private func resetJoystick() {
        thumbView.center = CGPoint(x: bounds.midX, y: bounds.midY)
        onChange?(SIMD2<Float>(repeating: 0))
    }
}
#endif
