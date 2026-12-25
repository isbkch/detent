import Foundation
import FoundationModels

@Generable
struct GeneratedMaterialPhysics: Sendable {
    @Guide(description: "Short material label, 1-3 words, e.g. Brass Shutter or Glazed Porcelain")
    var label: String
    @Guide(description: "Fundamental resonant frequency in Hz, from 150 to 3000")
    var fundamentalHz: Double
    @Guide(description: "Inharmonicity / stiffness spread from 0.0 (pure chime) to 1.0 (dense wood/thud)")
    var inharmonicity: Double
    @Guide(description: "Decay time in milliseconds, from 8 to 260")
    var decayMs: Double
    @Guide(description: "Striker hardness from 0.0 (soft felt) to 1.0 (sharp steel click)")
    var strikerHardness: Double
    @Guide(description: "Cavity low-end warmth from 0.0 to 1.0")
    var cavityWarmth: Double
    @Guide(description: "Initial transient pitch drop from 0.0 to 1.0")
    var pitchDrop: Double
    @Guide(description: "Secondary latch or harmonic pulse delay in ms, 0 for single click or 10..90 for double latch/chime")
    var secondPulseMs: Double
    @Guide(description: "Secondary pulse pitch ratio, from 0.65 to 1.6")
    var secondPulseRatio: Double
    @Guide(description: "Geometry: one of disc, bar, membrane, cavity")
    var geometryName: String
}

struct SculptResult: Sendable {
    let label: String
    let patch: AcousticPatch
    let usedOnDeviceAI: Bool
}

actor MaterialSculptor {
    enum SculptError: LocalizedError {
        case emptyPrompt
        var errorDescription: String? {
            "Enter a physical material or sound description first."
        }
    }

    var isOnDeviceAIAvailable: Bool {
        if case .available = SystemLanguageModel.default.availability {
            return true
        }
        return false
    }

    func sculpt(prompt rawPrompt: String, role: SoundRole, basePatch: AcousticPatch) async throws -> SculptResult {
        let prompt = rawPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { throw SculptError.emptyPrompt }

        if isOnDeviceAIAvailable {
            do {
                let session = LanguageModelSession(
                    instructions: """
                    You are a physical acoustics and macOS UI sound designer.
                    Convert a user's physical material or mechanical description into modal-synthesis physics parameters for the requested UI role.
                    Physical frequency calibration:
                    - Glass, ceramic, porcelain, watch bezel, tiny steel ticks: 1100-2400 Hz
                    - Anodized aluminum, titanium, crisp mechanical clicks: 750-1500 Hz
                    - Brass shutters, dense mechanical latches: 500-950 Hz
                    - Wood, walnut, rubber, muted thuds, alerts: 180-520 Hz
                    Decay calibration: clicks/ticks 8-42 ms; toggles 20-60 ms with optional latch pulse 12-26 ms; confirm chimes 110-220 ms with rising secondPulseRatio 1.25-1.5.
                    """
                )
                let query = "UI Role: \(role.displayName) (\(role.shortCaption)). Physical description: \(prompt)"
                let response = try await session.respond(to: query, generating: GeneratedMaterialPhysics.self)
                let g = response.content
                let geom = MaterialGeometry(rawValue: g.geometryName.lowercased()) ?? basePatch.geometry
                var patch = AcousticPatch(
                    fundamentalHz: g.fundamentalHz,
                    inharmonicity: g.inharmonicity,
                    decayMs: g.decayMs,
                    strikerHardness: g.strikerHardness,
                    cavityWarmth: g.cavityWarmth,
                    pitchDrop: g.pitchDrop,
                    microVariation: basePatch.microVariation,
                    secondPulseMs: g.secondPulseMs,
                    secondPulseRatio: g.secondPulseRatio,
                    geometry: geom,
                    haptic: basePatch.haptic
                )
                patch.clamp()
                return SculptResult(label: g.label, patch: patch, usedOnDeviceAI: true)
            } catch {
                // Fall back cleanly to deterministic acoustic keyword synthesis if session fails
                return deterministicFallback(prompt: prompt, role: role, basePatch: basePatch)
            }
        } else {
            return deterministicFallback(prompt: prompt, role: role, basePatch: basePatch)
        }
    }

    func deterministicFallback(prompt: String, role: SoundRole, basePatch: AcousticPatch) -> SculptResult {
        let lower = prompt.lowercased()
        var p = basePatch

        if lower.contains("wood") || lower.contains("walnut") || lower.contains("oak") || lower.contains("bamboo") {
            p.fundamentalHz = 440; p.inharmonicity = 0.52; p.cavityWarmth = 0.82; p.strikerHardness = 0.48; p.geometry = .bar
        } else if lower.contains("glass") || lower.contains("crystal") || lower.contains("ice") {
            p.fundamentalHz = 1650; p.inharmonicity = 0.08; p.cavityWarmth = 0.18; p.strikerHardness = 0.55; p.geometry = .cavity
        } else if lower.contains("ceramic") || lower.contains("porcelain") || lower.contains("stone") {
            p.fundamentalHz = 1280; p.inharmonicity = 0.16; p.cavityWarmth = 0.30; p.strikerHardness = 0.70; p.geometry = .cavity
        } else if lower.contains("brass") || lower.contains("leica") || lower.contains("camera") || lower.contains("shutter") {
            p.fundamentalHz = 590; p.inharmonicity = 0.40; p.cavityWarmth = 0.55; p.strikerHardness = 0.90; p.secondPulseMs = 12; p.secondPulseRatio = 1.45; p.geometry = .disc
        } else if lower.contains("steel") || lower.contains("watch") || lower.contains("titanium") || lower.contains("metal") {
            p.fundamentalHz = 1240; p.inharmonicity = 0.34; p.cavityWarmth = 0.22; p.strikerHardness = 0.94; p.geometry = .bar
        } else if lower.contains("rubber") || lower.contains("soft") || lower.contains("felt") || lower.contains("muted") {
            p.fundamentalHz = 290; p.inharmonicity = 0.58; p.cavityWarmth = 0.85; p.strikerHardness = 0.22; p.geometry = .membrane
        }

        if lower.contains("heavy") || lower.contains("deep") || lower.contains("low") {
            p.fundamentalHz *= 0.65; p.cavityWarmth = min(1.0, p.cavityWarmth + 0.2)
        }
        if lower.contains("tiny") || lower.contains("crisp") || lower.contains("sharp") || lower.contains("tick") {
            p.fundamentalHz *= 1.35; p.decayMs = min(p.decayMs, 18); p.strikerHardness = min(1.0, p.strikerHardness + 0.18)
        }
        if lower.contains("ring") || lower.contains("chime") || lower.contains("bell") {
            p.decayMs = max(p.decayMs, 150); p.inharmonicity *= 0.4
        }

        switch role {
        case .detentTick: p.decayMs = min(p.decayMs, 16)
        case .confirm: p.decayMs = max(p.decayMs, 110); p.secondPulseMs = max(p.secondPulseMs, 62); p.secondPulseRatio = 1.5
        case .alert: p.fundamentalHz = min(p.fundamentalHz, 340); p.secondPulseMs = max(p.secondPulseMs, 48); p.secondPulseRatio = 0.84
        default: break
        }

        p.clamp()
        let label = prompt.split(separator: " ").prefix(3).map { $0.capitalized }.joined(separator: " ")
        return SculptResult(label: label.isEmpty ? "Sculpted Material" : label, patch: p, usedOnDeviceAI: false)
    }
}
