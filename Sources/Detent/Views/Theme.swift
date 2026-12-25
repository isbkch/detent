import SwiftUI
import AppKit

enum DetentTheme {
    // Adaptive Braun / Leica Anodized Hardware palette
    static let chassis = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.082, green: 0.082, blue: 0.078, alpha: 1) // #151514 Space Black Aluminum
            : NSColor(calibratedRed: 0.953, green: 0.945, blue: 0.925, alpha: 1) // #F3F1EC Warm Bone Aluminum
    })

    static let recessedWell = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.114, green: 0.114, blue: 0.108, alpha: 1) // #1D1D1B
            : NSColor(calibratedRed: 0.910, green: 0.896, blue: 0.868, alpha: 1) // #E8E4DD
    })

    static let elevatedSurface = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.155, green: 0.155, blue: 0.148, alpha: 1)
            : NSColor(calibratedRed: 0.980, green: 0.975, blue: 0.962, alpha: 1)
    })

    static let hairline = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedWhite: 1.0, alpha: 0.10)
            : NSColor(calibratedRed: 0.15, green: 0.14, blue: 0.12, alpha: 0.13)
    })

    static let inkPrimary = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.945, green: 0.933, blue: 0.905, alpha: 1) // Warm Titanium
            : NSColor(calibratedRed: 0.105, green: 0.105, blue: 0.098, alpha: 1) // Anodized Charcoal
    })

    static let inkSecondary = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.63, green: 0.61, blue: 0.58, alpha: 1)
            : NSColor(calibratedRed: 0.42, green: 0.40, blue: 0.37, alpha: 1)
    })

    // Braun / Leica International Vermilion
    static let vermilion = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.96, green: 0.36, blue: 0.17, alpha: 1)   // #F55C2B
            : NSColor(calibratedRed: 0.85, green: 0.28, blue: 0.12, alpha: 1)   // #D9481E
    })

    static let confirmGreen = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.24, green: 0.78, blue: 0.48, alpha: 1)
            : NSColor(calibratedRed: 0.13, green: 0.56, blue: 0.33, alpha: 1)
    })

    static let alertAmber = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.96, green: 0.68, blue: 0.22, alpha: 1)
            : NSColor(calibratedRed: 0.78, green: 0.47, blue: 0.06, alpha: 1)
    })

    static func hardwareLegend(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .tracking(1.1)
            .foregroundStyle(inkSecondary)
    }
}
