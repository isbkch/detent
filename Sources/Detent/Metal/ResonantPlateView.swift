import SwiftUI
import MetalKit
import simd

struct StrikeImpulse: Equatable {
    let id: UUID
    let normalizedPoint: CGPoint  // (0..1, 0..1)
    let intensity: Float
    let timestamp: CFTimeInterval
}

private struct PlateUniforms {
    var resolution: SIMD2<Float>
    var time: Float
    var fundamentalNorm: Float
    var inharmonicity: Float
    var decaySec: Float
    var warmth: Float
    var reduceMotion: Float
    var materialTint: Float
    var _pad: Float
    var strikes: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>)
}

struct ResonantPlateView: NSViewRepresentable {
    let patch: AcousticPatch
    let kitIndex: Int
    let latestStrike: StrikeImpulse?
    let reduceMotion: Bool
    let onStrike: (_ normalizedPoint: CGPoint, _ radialDistance: Double, _ velocity: Double) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onStrike: onStrike)
    }

    func makeNSView(context: Context) -> InteractivePlateMTKView {
        let view = InteractivePlateMTKView()
        view.device = MTLCreateSystemDefaultDevice()
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0.08, green: 0.08, blue: 0.078, alpha: 1.0)
        view.preferredFramesPerSecond = 60
        view.isPaused = true
        view.enableSetNeedsDisplay = true
        view.delegate = context.coordinator
        view.onPointerStrike = { pt, radial, vel in
            context.coordinator.onStrike(pt, radial, vel)
        }
        context.coordinator.setupMetal(view: view)
        return view
    }

    func updateNSView(_ nsView: InteractivePlateMTKView, context: Context) {
        context.coordinator.onStrike = onStrike
        context.coordinator.update(patch: patch, kitIndex: kitIndex, strike: latestStrike, reduceMotion: reduceMotion, in: nsView)
    }

    @MainActor
    final class Coordinator: NSObject, MTKViewDelegate {
        var onStrike: (_ normalizedPoint: CGPoint, _ radialDistance: Double, _ velocity: Double) -> Void
        private var commandQueue: MTLCommandQueue?
        private var pipelineState: MTLRenderPipelineState?
        private var currentPatch = SoundKit.anodizedAluminum.patch(for: .click)
        private var currentKitIndex: Int = 0
        private var reduceMotion = false
        private var activeStrikes: [StrikeImpulse] = []
        private var lastStrikeID: UUID?
        private var startTime = CACurrentMediaTime()

        init(onStrike: @escaping (_ normalizedPoint: CGPoint, _ radialDistance: Double, _ velocity: Double) -> Void) {
            self.onStrike = onStrike
        }

        func setupMetal(view: MTKView) {
            guard let device = view.device,
                  let queue = device.makeCommandQueue(),
                  let library = device.makeDefaultLibrary(),
                  let vFunc = library.makeFunction(name: "plateVertex"),
                  let fFunc = library.makeFunction(name: "plateFragment") else {
                return
            }
            self.commandQueue = queue
            let desc = MTLRenderPipelineDescriptor()
            desc.vertexFunction = vFunc
            desc.fragmentFunction = fFunc
            desc.colorAttachments[0].pixelFormat = view.colorPixelFormat
            self.pipelineState = try? device.makeRenderPipelineState(descriptor: desc)
            view.setNeedsDisplay(view.bounds)
        }

        func update(patch: AcousticPatch, kitIndex: Int, strike: StrikeImpulse?, reduceMotion: Bool, in view: MTKView) {
            let patchChanged = patch != currentPatch || kitIndex != currentKitIndex || reduceMotion != self.reduceMotion
            currentPatch = patch
            currentKitIndex = kitIndex
            self.reduceMotion = reduceMotion

            if let strike, strike.id != lastStrikeID {
                lastStrikeID = strike.id
                activeStrikes.insert(strike, at: 0)
                if activeStrikes.count > 4 {
                    activeStrikes.removeLast(activeStrikes.count - 4)
                }
                // Wake up display link for smooth 60fps wave decay
                view.isPaused = false
                view.enableSetNeedsDisplay = false
            } else if patchChanged && view.isPaused {
                view.setNeedsDisplay(view.bounds)
            }
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
            if view.isPaused {
                view.setNeedsDisplay(view.bounds)
            }
        }

        func draw(in view: MTKView) {
            guard let pipeline = pipelineState,
                  let queue = commandQueue,
                  let rpd = view.currentRenderPassDescriptor,
                  let drawable = view.currentDrawable,
                  let cmd = queue.makeCommandBuffer(),
                  let enc = cmd.makeRenderCommandEncoder(descriptor: rpd) else {
                return
            }

            let now = CACurrentMediaTime()
            let decaySec = Float(max(0.01, currentPatch.decayMs / 1000.0))
            let maxLife = Double(max(0.95, decaySec * 9.0))

            // Prune expired strikes so GPU returns to 0% idle when waves finish!
            activeStrikes.removeAll { (now - $0.timestamp) > maxLife }

            func makeStrikeVec(_ idx: Int) -> SIMD4<Float> {
                guard idx < activeStrikes.count else { return SIMD4<Float>(0.5, 0.5, -1.0, 0.0) }
                let s = activeStrikes[idx]
                return SIMD4<Float>(
                    Float(s.normalizedPoint.x),
                    Float(s.normalizedPoint.y),
                    Float(max(0, now - s.timestamp)),
                    s.intensity
                )
            }

            let fundNorm = Float((log2(max(120.0, currentPatch.fundamentalHz)) - log2(120.0)) / (log2(3600.0) - log2(120.0)))
            var uniforms = PlateUniforms(
                resolution: SIMD2<Float>(Float(view.drawableSize.width), Float(view.drawableSize.height)),
                time: Float(now - startTime),
                fundamentalNorm: min(1.0, max(0.0, fundNorm)),
                inharmonicity: Float(currentPatch.inharmonicity),
                decaySec: decaySec,
                warmth: Float(currentPatch.cavityWarmth),
                reduceMotion: reduceMotion ? 1.0 : 0.0,
                materialTint: Float(currentKitIndex),
                _pad: 0,
                strikes: (makeStrikeVec(0), makeStrikeVec(1), makeStrikeVec(2), makeStrikeVec(3))
            )

            enc.setRenderPipelineState(pipeline)
            enc.setFragmentBytes(&uniforms, length: MemoryLayout<PlateUniforms>.stride, index: 0)
            enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
            enc.endEncoding()

            cmd.present(drawable)
            cmd.commit()

            // Return to 0% idle GPU/CPU when all waves have decayed
            if activeStrikes.isEmpty && !view.isPaused {
                view.isPaused = true
                view.enableSetNeedsDisplay = true
            }
        }
    }
}

final class InteractivePlateMTKView: MTKView {
    var onPointerStrike: ((CGPoint, Double, Double) -> Void)?
    private var lastDragPoint: CGPoint?

    override var acceptsFirstResponder: Bool { true }

    override func mouseDown(with event: NSEvent) {
        let pt = normalizedPoint(from: event)
        lastDragPoint = pt
        onPointerStrike?(pt, radialDistance(for: pt), 0.92)
    }

    override func mouseDragged(with event: NSEvent) {
        let pt = normalizedPoint(from: event)
        if let prev = lastDragPoint {
            let dx = pt.x - prev.x
            let dy = pt.y - prev.y
            let dist = hypot(dx, dy)
            // Fire tactile friction/detent ticks every ~7% plate travel
            if dist >= 0.07 {
                lastDragPoint = pt
                let vel = min(0.85, max(0.35, dist * 4.5))
                onPointerStrike?(pt, radialDistance(for: pt), vel)
            }
        } else {
            lastDragPoint = pt
        }
    }

    override func mouseUp(with event: NSEvent) {
        lastDragPoint = nil
    }

    private func normalizedPoint(from event: NSEvent) -> CGPoint {
        let loc = convert(event.locationInWindow, from: nil)
        let nx = min(1.0, max(0.0, loc.x / max(1, bounds.width)))
        let ny = min(1.0, max(0.0, 1.0 - loc.y / max(1, bounds.height)))
        return CGPoint(x: nx, y: ny)
    }

    private func radialDistance(for pt: CGPoint) -> Double {
        let dx = Double(pt.x - 0.5) * 2.0
        let dy = Double(pt.y - 0.5) * 2.0
        return min(1.0, hypot(dx, dy))
    }
}
