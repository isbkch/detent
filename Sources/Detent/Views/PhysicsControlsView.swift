import SwiftUI

struct PhysicsControlsView: View {
    @Bindable var store: DetentStore

    private let columns = [
        GridItem(.flexible(), spacing: 18),
        GridItem(.flexible(), spacing: 18)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Geometry & Haptic Hardware Selectors
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    DetentTheme.hardwareLegend("Resonator Geometry")
                    HStack(spacing: 2) {
                        ForEach(MaterialGeometry.allCases) { geom in
                            let active = store.activePatch.geometry == geom
                            Button {
                                store.updateActivePatch({ $0.geometry = geom }, checkpoint: true)
                                store.strike(role: store.selectedRole)
                            } label: {
                                Text(geom.displayName)
                                    .font(.system(size: 10.5, weight: active ? .semibold : .medium))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .foregroundStyle(active ? DetentTheme.chassis : DetentTheme.inkPrimary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .fill(active ? DetentTheme.inkPrimary : Color.clear)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Geometry \(geom.displayName)")
                            .accessibilityAddTraits(active ? .isSelected : [])
                        }
                    }
                    .padding(3)
                    .background(DetentTheme.recessedWell, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
                }

                VStack(alignment: .leading, spacing: 5) {
                    DetentTheme.hardwareLegend("Trackpad Haptic")
                    HStack(spacing: 2) {
                        ForEach(HapticMode.allCases) { mode in
                            let active = store.activePatch.haptic == mode
                            Button {
                                store.updateActivePatch({ $0.haptic = mode }, checkpoint: true)
                                store.strike(role: store.selectedRole)
                            } label: {
                                Text(mode.displayName)
                                    .font(.system(size: 10.5, weight: active ? .semibold : .medium))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .foregroundStyle(active ? Color.white : DetentTheme.inkPrimary)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 5)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .fill(active ? DetentTheme.vermilion : Color.clear)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Haptic \(mode.displayName)")
                            .accessibilityAddTraits(active ? .isSelected : [])
                        }
                    }
                    .padding(3)
                    .background(DetentTheme.recessedWell, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
                }
            }

            // 2x3 Physical Acoustic Parameter Sliders
            LazyVGrid(columns: columns, spacing: 14) {
                HardwareSlider(
                    title: "Fundamental",
                    valueText: String(format: "%.0f Hz", store.activePatch.fundamentalHz),
                    value: Binding(
                        get: { store.activePatch.fundamentalHz },
                        set: { val in store.updateActivePatch { $0.fundamentalHz = val } }
                    ),
                    range: 120...3200,
                    onEditStart: { store.beginParameterEdit() },
                    onEditEnd: { store.strike(role: store.selectedRole) }
                )

                HardwareSlider(
                    title: "Decay",
                    valueText: "\(Int(store.activePatch.decayMs)) ms",
                    value: Binding(
                        get: { store.activePatch.decayMs },
                        set: { val in store.updateActivePatch { $0.decayMs = val } }
                    ),
                    range: 6...280,
                    onEditStart: { store.beginParameterEdit() },
                    onEditEnd: { store.strike(role: store.selectedRole) }
                )

                HardwareSlider(
                    title: "Stiffness / Inharm",
                    valueText: String(format: "%.2f", store.activePatch.inharmonicity),
                    value: Binding(
                        get: { store.activePatch.inharmonicity },
                        set: { val in store.updateActivePatch { $0.inharmonicity = val } }
                    ),
                    range: 0...1,
                    onEditStart: { store.beginParameterEdit() },
                    onEditEnd: { store.strike(role: store.selectedRole) }
                )

                HardwareSlider(
                    title: "Striker Hardness",
                    valueText: "\(Int(store.activePatch.strikerHardness * 100))%",
                    value: Binding(
                        get: { store.activePatch.strikerHardness },
                        set: { val in store.updateActivePatch { $0.strikerHardness = val } }
                    ),
                    range: 0...1,
                    onEditStart: { store.beginParameterEdit() },
                    onEditEnd: { store.strike(role: store.selectedRole) }
                )

                HardwareSlider(
                    title: "Cavity Warmth",
                    valueText: "\(Int(store.activePatch.cavityWarmth * 100))%",
                    value: Binding(
                        get: { store.activePatch.cavityWarmth },
                        set: { val in store.updateActivePatch { $0.cavityWarmth = val } }
                    ),
                    range: 0...1,
                    onEditStart: { store.beginParameterEdit() },
                    onEditEnd: { store.strike(role: store.selectedRole) }
                )

                HardwareSlider(
                    title: "Second Latch Pulse",
                    valueText: store.activePatch.secondPulseMs < 2 ? "OFF" : "\(Int(store.activePatch.secondPulseMs)) ms",
                    value: Binding(
                        get: { store.activePatch.secondPulseMs },
                        set: { val in store.updateActivePatch { $0.secondPulseMs = val < 2 ? 0 : val } }
                    ),
                    range: 0...120,
                    onEditStart: { store.beginParameterEdit() },
                    onEditEnd: { store.strike(role: store.selectedRole) }
                )
            }
        }
    }
}

private struct HardwareSlider: View {
    let title: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let onEditStart: () -> Void
    let onEditEnd: () -> Void

    @State private var isDragging = false

    private var normalized: Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return min(1, max(0, (value - range.lowerBound) / span))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                DetentTheme.hardwareLegend(title)
                Spacer()
                Text(valueText)
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(DetentTheme.inkPrimary)
            }

            GeometryReader { geo in
                let w = max(14, geo.size.width)
                let usableW = w - 14
                let thumbOffset = CGFloat(normalized) * usableW
                let fillWidth = thumbOffset + 7
                ZStack(alignment: .leading) {
                    // Recessed track channel
                    Capsule()
                        .fill(DetentTheme.recessedWell)
                        .frame(height: 6)
                        .overlay(Capsule().strokeBorder(DetentTheme.hairline, lineWidth: 0.75))

                    // Vermilion active bar aligned cleanly to thumb center
                    Capsule()
                        .fill(DetentTheme.vermilion)
                        .frame(width: max(3, fillWidth), height: 6)

                    // Machined charcoal thumb pin with center detent dot
                    ZStack {
                        Circle()
                            .fill(DetentTheme.inkPrimary)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle()
                                    .strokeBorder(DetentTheme.chassis, lineWidth: 1.5)
                            )
                        Circle()
                            .fill(DetentTheme.chassis.opacity(0.65))
                            .frame(width: 3, height: 3)
                    }
                    .shadow(color: .black.opacity(0.22), radius: 1.5, y: 1)
                    .offset(x: thumbOffset)
                }
                .frame(height: 18)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            if !isDragging {
                                isDragging = true
                                onEditStart()
                            }
                            let frac = min(1, max(0, Double(drag.location.x / w)))
                            value = range.lowerBound + frac * (range.upperBound - range.lowerBound)
                        }
                        .onEnded { _ in
                            isDragging = false
                            onEditEnd()
                        }
                )
            }
            .frame(height: 18)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(valueText)
        .accessibilityAdjustableAction { direction in
            onEditStart()
            let step = (range.upperBound - range.lowerBound) * 0.05
            switch direction {
            case .increment: value = min(range.upperBound, value + step)
            case .decrement: value = max(range.lowerBound, value - step)
            @unknown default: break
            }
            onEditEnd()
        }
    }
}
