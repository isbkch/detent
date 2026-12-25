import Foundation

struct ModalPartial: Sendable, Equatable {
    let frequencyHz: Double
    let amplitude: Double
    let decayMs: Double
}

struct SynthesisResult: Sendable {
    let samples: [Float]
    let sampleRate: Double
    let partials: [ModalPartial]
    let waveformPreview: [Float] // Downsampled 96-point envelope for UI oscilloscope
    let peakAmplitude: Float
    let durationMs: Double
}

struct ModalSynthesizer: Sendable {
    static let defaultSampleRate: Double = 48_000

    /// Synthesize a physically modeled UI micro-sound using a 6-mode coupled resonator bank,
    /// striker impulse transient, cavity warmth coupling, and optional secondary latch/chord pulse.
    /// - Parameters:
    ///   - patch: Acoustic physics parameters
    ///   - radialPosition: 0.0 (plate center = warm fundamental) to 1.0 (plate rim = crisp overtones)
    ///   - velocity: 0.2 ... 1.0 strike intensity
    ///   - seed: Deterministic seed for organic micro-variation & striker noise
    static func synthesize(
        patch rawPatch: AcousticPatch,
        radialPosition: Double = 0.25,
        velocity: Double = 0.85,
        seed: UInt64 = 0x9E3779B97F4A7C15,
        sampleRate: Double = defaultSampleRate
    ) -> SynthesisResult {
        var patch = rawPatch
        patch.clamp()

        let rPos = min(1.0, max(0.0, radialPosition))
        let vel = min(1.0, max(0.15, velocity))

        var rng = SplitMix64(state: seed == 0 ? 1 : seed)

        // Organic micro-variation so repeated clicks never sound robotic
        let varScale = patch.microVariation
        let pitchJitter = 1.0 + (rng.nextSigned() * 0.035 * varScale)
        let decayJitter = 1.0 + (rng.nextSigned() * 0.08 * varScale)
        let brightJitter = 1.0 + (rng.nextSigned() * 0.12 * varScale)

        let baseFreq = patch.fundamentalHz * pitchJitter
        let tau = (patch.decayMs / 1000.0) * decayJitter
        let secondDelaySec = patch.secondPulseMs / 1000.0

        let tailSec = max(0.024, min(0.85, tau * 4.2))
        let totalSec = tailSec + (secondDelaySec > 0.001 ? secondDelaySec + tailSec * 0.65 : 0.0)
        let frameCount = max(256, Int(sampleRate * totalSec))

        let ratios = patch.geometry.modalRatios
        let baseWeights: [Double] = [1.0, 0.64, 0.42, 0.26, 0.15, 0.08]

        // Precompute modal partial table (radial strike position shifts energy into higher modes)
        var partials: [ModalPartial] = []
        partials.reserveCapacity(ratios.count)
        for m in 0..<ratios.count {
            let spread = 1.0 + (ratios[m] - 1.0) * (0.72 + 0.58 * patch.inharmonicity)
            let freq = baseFreq * spread
            // Center strike emphasizes mode 0; rim strike boosts modes 1..5
            let radialBoost = m == 0 ? (1.15 - 0.35 * rPos) : (0.65 + 0.85 * rPos)
            let brightBoost = m == 0 ? 1.0 : (0.55 + 0.65 * patch.strikerHardness) * brightJitter
            let amp = baseWeights[m] * radialBoost * brightBoost
            let modeDecaySec = max(0.002, tau / pow(Double(m + 1), 0.72 + 0.55 * (1.0 - patch.cavityWarmth)))
            partials.append(ModalPartial(frequencyHz: freq, amplitude: amp, decayMs: modeDecaySec * 1000.0))
        }

        var buffer = [Float](repeating: 0, count: frameCount)
        renderPulse(
            into: &buffer,
            startSample: 0,
            sampleRate: sampleRate,
            partials: partials,
            fundamentalHz: baseFreq,
            tau: tau,
            hardness: patch.strikerHardness,
            warmth: patch.cavityWarmth,
            pitchDrop: patch.pitchDrop,
            velocity: vel,
            rng: &rng
        )

        if patch.secondPulseMs >= 2.0 {
            let offset = Int(secondDelaySec * sampleRate)
            if offset < frameCount {
                let secondPartials = partials.map { p in
                    ModalPartial(
                        frequencyHz: p.frequencyHz * patch.secondPulseRatio,
                        amplitude: p.amplitude * 0.82,
                        decayMs: p.decayMs * 0.92
                    )
                }
                renderPulse(
                    into: &buffer,
                    startSample: offset,
                    sampleRate: sampleRate,
                    partials: secondPartials,
                    fundamentalHz: baseFreq * patch.secondPulseRatio,
                    tau: tau * 0.92,
                    hardness: patch.strikerHardness * 0.88,
                    warmth: patch.cavityWarmth,
                    pitchDrop: patch.pitchDrop * 0.75,
                    velocity: vel * 0.86,
                    rng: &rng
                )
            }
        }

        // Soft limiter + peak calculation
        var peak: Float = 0
        for i in 0..<frameCount {
            let shaped = Float(tanh(Double(buffer[i]) * 0.62))
            buffer[i] = shaped
            let a = abs(shaped)
            if a > peak { peak = a }
        }

        // Normalize gently only if extremely hot, preserving dynamic velocity feel
        if peak > 0.92 {
            let scale = 0.92 / peak
            for i in 0..<frameCount { buffer[i] *= scale }
            peak = 0.92
        }

        // Build 96-point waveform preview for live oscilloscope
        let previewBins = 96
        var preview = [Float](repeating: 0, count: previewBins)
        let strideLen = max(1, frameCount / previewBins)
        for b in 0..<previewBins {
            let s0 = b * strideLen
            let s1 = min(frameCount, s0 + strideLen)
            var maxSigned: Float = 0
            for idx in s0..<s1 {
                if abs(buffer[idx]) > abs(maxSigned) {
                    maxSigned = buffer[idx]
                }
            }
            preview[b] = maxSigned
        }

        return SynthesisResult(
            samples: buffer,
            sampleRate: sampleRate,
            partials: partials,
            waveformPreview: preview,
            peakAmplitude: peak,
            durationMs: (Double(frameCount) / sampleRate) * 1000.0
        )
    }

    private static func renderPulse(
        into buffer: inout [Float],
        startSample: Int,
        sampleRate: Double,
        partials: [ModalPartial],
        fundamentalHz: Double,
        tau: Double,
        hardness: Double,
        warmth: Double,
        pitchDrop: Double,
        velocity: Double,
        rng: inout SplitMix64
    ) {
        let nyquist = sampleRate * 0.45
        let strikeDur = 0.0008 + (1.0 - hardness) * 0.0045
        let bodyFreq = max(65.0, fundamentalHz * 0.36)
        let bodyTau = max(0.004, tau * 0.42)
        let dropAmount = 0.16 * pitchDrop
        let dropTau = 0.0045
        let count = buffer.count

        // One-pole lowpass state for filtered striker noise
        var lpState = 0.0
        let lpAlpha = 0.18 + 0.78 * hardness

        for i in startSample..<count {
            let localIdx = i - startSample
            let t = Double(localIdx) / sampleRate
            if t > tau * 4.5 && t > 0.025 { break }

            var sample = 0.0
            let pitchEnv = 1.0 + dropAmount * exp(-t / dropTau)

            // 1. Modal resonator bank
            for p in partials {
                let f = p.frequencyHz * pitchEnv
                if f > nyquist { continue }
                let modeTau = p.decayMs / 1000.0
                let env = exp(-t / modeTau)
                if env < 0.0003 { continue }
                sample += p.amplitude * env * sin(2.0 * .pi * f * t)
            }

            // 2. Striker impulse transient (filtered noise burst)
            if t < strikeDur * 5.0 {
                let rawNoise = rng.nextSigned()
                lpState += lpAlpha * (rawNoise - lpState)
                let strikeEnv = exp(-t / strikeDur)
                sample += (0.14 + 0.56 * hardness) * strikeEnv * lpState
            }

            // 3. Cavity / body sub-resonance
            if warmth > 0.02 {
                let bodyEnv = exp(-t / bodyTau)
                if bodyEnv > 0.0005 {
                    sample += warmth * 0.52 * bodyEnv * sin(2.0 * .pi * bodyFreq * t)
                }
            }

            // Smooth 0.35ms cosine attack to prevent DC click
            let attack = min(1.0, t / 0.00035)
            // Gentle fade-out on final 2ms of buffer
            let remaining = Double(count - 1 - i) / sampleRate
            let tailFade = min(1.0, remaining / 0.002)

            buffer[i] += Float(sample * velocity * attack * tailFade)
        }
    }
}

private struct SplitMix64: Sendable {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    /// Returns a value in [-1.0, 1.0]
    mutating func nextSigned() -> Double {
        let u = Double(next() >> 11) * (1.0 / Double(1 << 53))
        return u * 2.0 - 1.0
    }
}
