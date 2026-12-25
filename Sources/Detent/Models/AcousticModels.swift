import Foundation
import AppKit

enum SoundRole: String, CaseIterable, Codable, Identifiable, Sendable {
    case click
    case toggleOn
    case toggleOff
    case detentTick
    case confirm
    case alert

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .click: return "Click"
        case .toggleOn: return "Toggle On"
        case .toggleOff: return "Toggle Off"
        case .detentTick: return "Detent Tick"
        case .confirm: return "Confirm"
        case .alert: return "Alert"
        }
    }

    var fileSlug: String {
        switch self {
        case .click: return "click"
        case .toggleOn: return "toggle_on"
        case .toggleOff: return "toggle_off"
        case .detentTick: return "detent_tick"
        case .confirm: return "confirm"
        case .alert: return "alert"
        }
    }

    var shortCaption: String {
        switch self {
        case .click: return "Primary button press"
        case .toggleOn: return "Switch engaged"
        case .toggleOff: return "Switch disengaged"
        case .detentTick: return "Slider & crown notch"
        case .confirm: return "Completion chime"
        case .alert: return "Boundary / warning"
        }
    }

    var sfSymbol: String {
        switch self {
        case .click: return "hand.tap"
        case .toggleOn: return "switch.2"
        case .toggleOff: return "minus.circle"
        case .detentTick: return "dial.medium"
        case .confirm: return "checkmark.circle"
        case .alert: return "exclamationmark.triangle"
        }
    }

    var shortcutDigit: Character {
        switch self {
        case .click: return "1"
        case .toggleOn: return "2"
        case .toggleOff: return "3"
        case .detentTick: return "4"
        case .confirm: return "5"
        case .alert: return "6"
        }
    }
}

enum MaterialGeometry: String, CaseIterable, Codable, Identifiable, Sendable {
    case disc
    case bar
    case membrane
    case cavity

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .disc: return "Disc"
        case .bar: return "Bar"
        case .membrane: return "Membrane"
        case .cavity: return "Cavity"
        }
    }

    /// Physical modal frequency ratios for each resonator geometry.
    var modalRatios: [Double] {
        switch self {
        case .disc:
            // Circular aluminum/brass plate (Chladni Bessel modes)
            return [1.0, 2.09, 3.43, 3.91, 5.14, 6.72]
        case .bar:
            // Free-free clamped metal/wood bar (Euler-Bernoulli beam)
            return [1.0, 2.756, 5.404, 8.933, 13.344, 18.64]
        case .membrane:
            // Circular dome switch / tactile membrane
            return [1.0, 1.593, 2.136, 2.295, 2.653, 2.917]
        case .cavity:
            // Hollow ceramic/glass vessel (Helmholtz + harmonic shell)
            return [1.0, 1.98, 2.94, 4.12, 5.38, 6.81]
        }
    }
}

enum HapticMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case alignment
    case levelChange
    case generic
    case off

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .alignment: return "Alignment"
        case .levelChange: return "Level"
        case .generic: return "Generic"
        case .off: return "Off"
        }
    }

    var feedbackPattern: NSHapticFeedbackManager.FeedbackPattern? {
        switch self {
        case .alignment: return .alignment
        case .levelChange: return .levelChange
        case .generic: return .generic
        case .off: return nil
        }
    }
}

struct AcousticPatch: Codable, Equatable, Sendable {
    var fundamentalHz: Double       // 120 ... 3600 Hz
    var inharmonicity: Double       // 0.0 ... 1.0 (stiffness/detune spread)
    var decayMs: Double             // 6 ... 320 ms
    var strikerHardness: Double     // 0.0 ... 1.0 (felt to hardened steel)
    var cavityWarmth: Double        // 0.0 ... 1.0 (low-end body coupling)
    var pitchDrop: Double           // 0.0 ... 1.0 (initial transient tension drop)
    var microVariation: Double      // 0.0 ... 1.0 (organic per-hit variation)
    var secondPulseMs: Double       // 0 ... 140 ms (0 = single pulse; >0 = latch/chord interval)
    var secondPulseRatio: Double    // 0.5 ... 2.0 (frequency ratio of second pulse)
    var geometry: MaterialGeometry
    var haptic: HapticMode

    mutating func clamp() {
        fundamentalHz = min(3600, max(120, fundamentalHz))
        inharmonicity = min(1.0, max(0.0, inharmonicity))
        decayMs = min(320, max(6, decayMs))
        strikerHardness = min(1.0, max(0.0, strikerHardness))
        cavityWarmth = min(1.0, max(0.0, cavityWarmth))
        pitchDrop = min(1.0, max(0.0, pitchDrop))
        microVariation = min(1.0, max(0.0, microVariation))
        secondPulseMs = min(140, max(0, secondPulseMs))
        secondPulseRatio = min(2.0, max(0.5, secondPulseRatio))
    }

    var estimatedQFactor: Double {
        let q = (decayMs / 1000.0) * fundamentalHz * 0.45
        return min(99.9, max(1.0, q))
    }
}

struct SoundKit: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var name: String
    var materialSubtitle: String
    var patches: [SoundRole: AcousticPatch]

    func patch(for role: SoundRole) -> AcousticPatch {
        patches[role] ?? SoundKit.anodizedAluminum.patches[role]!
    }

    mutating func setPatch(_ patch: AcousticPatch, for role: SoundRole) {
        var clamped = patch
        clamped.clamp()
        patches[role] = clamped
    }
}

extension SoundKit {
    static let factoryKits: [SoundKit] = [
        .anodizedAluminum,
        .kyotoCeramic,
        .leicaBrass,
        .frostedGlass,
        .oiledWalnut,
        .springSteel
    ]

    static let anodizedAluminum = SoundKit(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111101")!,
        name: "Anodized Aluminum",
        materialSubtitle: "Bead-blasted 6061 alloy · crisp & dry",
        patches: [
            .click: AcousticPatch(fundamentalHz: 940, inharmonicity: 0.28, decayMs: 26, strikerHardness: 0.78, cavityWarmth: 0.34, pitchDrop: 0.35, microVariation: 0.18, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .disc, haptic: .alignment),
            .toggleOn: AcousticPatch(fundamentalHz: 880, inharmonicity: 0.22, decayMs: 36, strikerHardness: 0.72, cavityWarmth: 0.30, pitchDrop: 0.22, microVariation: 0.14, secondPulseMs: 18, secondPulseRatio: 1.33, geometry: .disc, haptic: .levelChange),
            .toggleOff: AcousticPatch(fundamentalHz: 760, inharmonicity: 0.30, decayMs: 30, strikerHardness: 0.62, cavityWarmth: 0.42, pitchDrop: 0.40, microVariation: 0.14, secondPulseMs: 16, secondPulseRatio: 0.75, geometry: .disc, haptic: .levelChange),
            .detentTick: AcousticPatch(fundamentalHz: 1680, inharmonicity: 0.18, decayMs: 11, strikerHardness: 0.88, cavityWarmth: 0.12, pitchDrop: 0.28, microVariation: 0.22, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .bar, haptic: .alignment),
            .confirm: AcousticPatch(fundamentalHz: 660, inharmonicity: 0.10, decayMs: 135, strikerHardness: 0.45, cavityWarmth: 0.38, pitchDrop: 0.08, microVariation: 0.08, secondPulseMs: 68, secondPulseRatio: 1.50, geometry: .bar, haptic: .generic),
            .alert: AcousticPatch(fundamentalHz: 245, inharmonicity: 0.62, decayMs: 88, strikerHardness: 0.55, cavityWarmth: 0.72, pitchDrop: 0.55, microVariation: 0.10, secondPulseMs: 52, secondPulseRatio: 0.84, geometry: .membrane, haptic: .generic)
        ]
    )

    static let kyotoCeramic = SoundKit(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111102")!,
        name: "Kyoto Ceramic",
        materialSubtitle: "Glazed porcelain · resonant & pure",
        patches: [
            .click: AcousticPatch(fundamentalHz: 1320, inharmonicity: 0.14, decayMs: 44, strikerHardness: 0.68, cavityWarmth: 0.28, pitchDrop: 0.15, microVariation: 0.16, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .cavity, haptic: .alignment),
            .toggleOn: AcousticPatch(fundamentalHz: 1120, inharmonicity: 0.12, decayMs: 58, strikerHardness: 0.60, cavityWarmth: 0.32, pitchDrop: 0.12, microVariation: 0.12, secondPulseMs: 22, secondPulseRatio: 1.25, geometry: .cavity, haptic: .levelChange),
            .toggleOff: AcousticPatch(fundamentalHz: 980, inharmonicity: 0.16, decayMs: 46, strikerHardness: 0.52, cavityWarmth: 0.38, pitchDrop: 0.24, microVariation: 0.12, secondPulseMs: 20, secondPulseRatio: 0.80, geometry: .cavity, haptic: .levelChange),
            .detentTick: AcousticPatch(fundamentalHz: 2140, inharmonicity: 0.10, decayMs: 14, strikerHardness: 0.82, cavityWarmth: 0.10, pitchDrop: 0.18, microVariation: 0.20, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .cavity, haptic: .alignment),
            .confirm: AcousticPatch(fundamentalHz: 880, inharmonicity: 0.06, decayMs: 185, strikerHardness: 0.38, cavityWarmth: 0.42, pitchDrop: 0.05, microVariation: 0.08, secondPulseMs: 76, secondPulseRatio: 1.50, geometry: .cavity, haptic: .generic),
            .alert: AcousticPatch(fundamentalHz: 330, inharmonicity: 0.48, decayMs: 110, strikerHardness: 0.50, cavityWarmth: 0.64, pitchDrop: 0.42, microVariation: 0.10, secondPulseMs: 58, secondPulseRatio: 0.88, geometry: .cavity, haptic: .generic)
        ]
    )

    static let leicaBrass = SoundKit(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111103")!,
        name: "Leica Brass",
        materialSubtitle: "Machined mechanical shutter · dense",
        patches: [
            .click: AcousticPatch(fundamentalHz: 620, inharmonicity: 0.42, decayMs: 22, strikerHardness: 0.90, cavityWarmth: 0.56, pitchDrop: 0.48, microVariation: 0.15, secondPulseMs: 9, secondPulseRatio: 1.45, geometry: .disc, haptic: .alignment),
            .toggleOn: AcousticPatch(fundamentalHz: 540, inharmonicity: 0.38, decayMs: 32, strikerHardness: 0.88, cavityWarmth: 0.52, pitchDrop: 0.36, microVariation: 0.12, secondPulseMs: 14, secondPulseRatio: 1.52, geometry: .disc, haptic: .levelChange),
            .toggleOff: AcousticPatch(fundamentalHz: 480, inharmonicity: 0.45, decayMs: 28, strikerHardness: 0.80, cavityWarmth: 0.60, pitchDrop: 0.52, microVariation: 0.12, secondPulseMs: 14, secondPulseRatio: 0.72, geometry: .disc, haptic: .levelChange),
            .detentTick: AcousticPatch(fundamentalHz: 1420, inharmonicity: 0.34, decayMs: 9, strikerHardness: 0.94, cavityWarmth: 0.24, pitchDrop: 0.40, microVariation: 0.18, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .bar, haptic: .alignment),
            .confirm: AcousticPatch(fundamentalHz: 523, inharmonicity: 0.18, decayMs: 165, strikerHardness: 0.56, cavityWarmth: 0.48, pitchDrop: 0.12, microVariation: 0.08, secondPulseMs: 64, secondPulseRatio: 1.50, geometry: .disc, haptic: .generic),
            .alert: AcousticPatch(fundamentalHz: 195, inharmonicity: 0.68, decayMs: 92, strikerHardness: 0.76, cavityWarmth: 0.78, pitchDrop: 0.62, microVariation: 0.10, secondPulseMs: 46, secondPulseRatio: 0.82, geometry: .membrane, haptic: .generic)
        ]
    )

    static let frostedGlass = SoundKit(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111104")!,
        name: "Frosted Glass",
        materialSubtitle: "Borosilicate sheet · airy & crystalline",
        patches: [
            .click: AcousticPatch(fundamentalHz: 1580, inharmonicity: 0.09, decayMs: 38, strikerHardness: 0.54, cavityWarmth: 0.18, pitchDrop: 0.10, microVariation: 0.14, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .cavity, haptic: .alignment),
            .toggleOn: AcousticPatch(fundamentalHz: 1380, inharmonicity: 0.08, decayMs: 52, strikerHardness: 0.48, cavityWarmth: 0.20, pitchDrop: 0.08, microVariation: 0.12, secondPulseMs: 24, secondPulseRatio: 1.33, geometry: .cavity, haptic: .levelChange),
            .toggleOff: AcousticPatch(fundamentalHz: 1180, inharmonicity: 0.11, decayMs: 42, strikerHardness: 0.42, cavityWarmth: 0.24, pitchDrop: 0.16, microVariation: 0.12, secondPulseMs: 22, secondPulseRatio: 0.75, geometry: .cavity, haptic: .levelChange),
            .detentTick: AcousticPatch(fundamentalHz: 2480, inharmonicity: 0.06, decayMs: 12, strikerHardness: 0.64, cavityWarmth: 0.08, pitchDrop: 0.12, microVariation: 0.16, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .bar, haptic: .alignment),
            .confirm: AcousticPatch(fundamentalHz: 1046, inharmonicity: 0.04, decayMs: 220, strikerHardness: 0.30, cavityWarmth: 0.26, pitchDrop: 0.04, microVariation: 0.06, secondPulseMs: 82, secondPulseRatio: 1.50, geometry: .cavity, haptic: .generic),
            .alert: AcousticPatch(fundamentalHz: 420, inharmonicity: 0.36, decayMs: 120, strikerHardness: 0.44, cavityWarmth: 0.45, pitchDrop: 0.30, microVariation: 0.08, secondPulseMs: 62, secondPulseRatio: 0.89, geometry: .disc, haptic: .generic)
        ]
    )

    static let oiledWalnut = SoundKit(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111105")!,
        name: "Oiled Walnut",
        materialSubtitle: "Dense hardwood · warm & organic",
        patches: [
            .click: AcousticPatch(fundamentalHz: 460, inharmonicity: 0.52, decayMs: 24, strikerHardness: 0.48, cavityWarmth: 0.82, pitchDrop: 0.44, microVariation: 0.24, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .bar, haptic: .alignment),
            .toggleOn: AcousticPatch(fundamentalHz: 420, inharmonicity: 0.46, decayMs: 34, strikerHardness: 0.44, cavityWarmth: 0.78, pitchDrop: 0.34, microVariation: 0.20, secondPulseMs: 18, secondPulseRatio: 1.26, geometry: .bar, haptic: .levelChange),
            .toggleOff: AcousticPatch(fundamentalHz: 360, inharmonicity: 0.54, decayMs: 28, strikerHardness: 0.38, cavityWarmth: 0.86, pitchDrop: 0.48, microVariation: 0.20, secondPulseMs: 18, secondPulseRatio: 0.79, geometry: .bar, haptic: .levelChange),
            .detentTick: AcousticPatch(fundamentalHz: 960, inharmonicity: 0.44, decayMs: 10, strikerHardness: 0.58, cavityWarmth: 0.50, pitchDrop: 0.36, microVariation: 0.25, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .bar, haptic: .alignment),
            .confirm: AcousticPatch(fundamentalHz: 440, inharmonicity: 0.22, decayMs: 145, strikerHardness: 0.32, cavityWarmth: 0.74, pitchDrop: 0.14, microVariation: 0.12, secondPulseMs: 74, secondPulseRatio: 1.50, geometry: .bar, haptic: .generic),
            .alert: AcousticPatch(fundamentalHz: 165, inharmonicity: 0.72, decayMs: 78, strikerHardness: 0.42, cavityWarmth: 0.92, pitchDrop: 0.58, microVariation: 0.14, secondPulseMs: 54, secondPulseRatio: 0.80, geometry: .membrane, haptic: .generic)
        ]
    )

    static let springSteel = SoundKit(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111106")!,
        name: "Spring Steel",
        materialSubtitle: "Precision watch detent · ultra-snappy",
        patches: [
            .click: AcousticPatch(fundamentalHz: 1180, inharmonicity: 0.36, decayMs: 18, strikerHardness: 0.95, cavityWarmth: 0.22, pitchDrop: 0.52, microVariation: 0.16, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .bar, haptic: .alignment),
            .toggleOn: AcousticPatch(fundamentalHz: 1040, inharmonicity: 0.30, decayMs: 26, strikerHardness: 0.92, cavityWarmth: 0.24, pitchDrop: 0.42, microVariation: 0.14, secondPulseMs: 12, secondPulseRatio: 1.41, geometry: .bar, haptic: .levelChange),
            .toggleOff: AcousticPatch(fundamentalHz: 890, inharmonicity: 0.38, decayMs: 22, strikerHardness: 0.86, cavityWarmth: 0.30, pitchDrop: 0.56, microVariation: 0.14, secondPulseMs: 12, secondPulseRatio: 0.71, geometry: .bar, haptic: .levelChange),
            .detentTick: AcousticPatch(fundamentalHz: 2260, inharmonicity: 0.26, decayMs: 8, strikerHardness: 0.98, cavityWarmth: 0.08, pitchDrop: 0.44, microVariation: 0.18, secondPulseMs: 0, secondPulseRatio: 1.0, geometry: .bar, haptic: .alignment),
            .confirm: AcousticPatch(fundamentalHz: 784, inharmonicity: 0.14, decayMs: 150, strikerHardness: 0.62, cavityWarmth: 0.32, pitchDrop: 0.10, microVariation: 0.08, secondPulseMs: 60, secondPulseRatio: 1.50, geometry: .disc, haptic: .generic),
            .alert: AcousticPatch(fundamentalHz: 270, inharmonicity: 0.66, decayMs: 82, strikerHardness: 0.82, cavityWarmth: 0.58, pitchDrop: 0.60, microVariation: 0.10, secondPulseMs: 42, secondPulseRatio: 0.84, geometry: .disc, haptic: .generic)
        ]
    )
}
