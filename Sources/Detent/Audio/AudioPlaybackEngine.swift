import Foundation
import AVFoundation
import AppKit

@MainActor
final class AudioPlaybackEngine {
    private let engine = AVAudioEngine()
    private var players: [AVAudioPlayerNode] = []
    private var nextVoiceIndex = 0
    private let voiceCount = 4
    private let format: AVAudioFormat
    private var isStarted = false
    private var hitCounter: UInt64 = 1

    var isMuted: Bool = false
    var masterGain: Float = 0.85 {
        didSet {
            engine.mainMixerNode.outputVolume = isMuted ? 0 : masterGain
        }
    }

    init() {
        self.format = AVAudioFormat(standardFormatWithSampleRate: ModalSynthesizer.defaultSampleRate, channels: 1)!
        setupGraph()
    }

    private func setupGraph() {
        for _ in 0..<voiceCount {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            players.append(node)
        }
        engine.mainMixerNode.outputVolume = masterGain
    }

    private func ensureRunning() {
        if !engine.isRunning {
            do {
                try engine.start()
                isStarted = true
            } catch {
                // Gracefully degrade if audio hardware is unavailable (e.g. headless CI)
                isStarted = false
            }
        }
    }

    @discardableResult
    func trigger(
        patch: AcousticPatch,
        radialPosition: Double = 0.25,
        velocity: Double = 0.85,
        performHaptic: Bool = true
    ) -> SynthesisResult {
        hitCounter &+= 1
        let seed = hitCounter &* 0x517CC1B727220A95 ^ UInt64(patch.fundamentalHz.bitPattern)
        let result = ModalSynthesizer.synthesize(
            patch: patch,
            radialPosition: radialPosition,
            velocity: velocity,
            seed: seed
        )

        if performHaptic, let pattern = patch.haptic.feedbackPattern {
            NSHapticFeedbackManager.defaultPerformer.perform(pattern, performanceTime: .now)
        }

        guard !isMuted else { return result }

        ensureRunning()
        guard isStarted, let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(result.samples.count)) else {
            return result
        }

        pcm.frameLength = AVAudioFrameCount(result.samples.count)
        if let dst = pcm.floatChannelData?[0] {
            result.samples.withUnsafeBufferPointer { src in
                if let base = src.baseAddress {
                    dst.update(from: base, count: result.samples.count)
                }
            }
        }

        let voice = players[nextVoiceIndex]
        nextVoiceIndex = (nextVoiceIndex + 1) % voiceCount
        voice.scheduleBuffer(pcm, at: nil, options: .interrupts)
        if !voice.isPlaying {
            voice.play()
        }

        return result
    }

    func setMuted(_ muted: Bool) {
        isMuted = muted
        engine.mainMixerNode.outputVolume = muted ? 0 : masterGain
    }

    func stopAll() {
        for p in players { p.stop() }
    }
}
