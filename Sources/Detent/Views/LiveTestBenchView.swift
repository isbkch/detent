import SwiftUI

struct LiveTestBenchView: View {
    @Bindable var store: DetentStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                DetentTheme.hardwareLegend("Live Mac UI Test Bench")
                Spacer()
                Text("KIT LIVE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(DetentTheme.vermilion)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(DetentTheme.vermilion.opacity(0.12), in: Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Rectangle().fill(DetentTheme.hairline).frame(height: 1)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Anodized Push Button (Press + Release)
                    BenchSection(label: "01 · Primary Action", roleTag: "CLICK") {
                        PushSwitchControl(
                            isPressed: $store.benchButtonPressed,
                            reduceMotion: reduceMotion,
                            onPress: {
                                store.strike(role: .click, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.18, velocity: 0.92)
                            },
                            onRelease: {
                                store.strike(role: .click, normalizedPoint: CGPoint(x: 0.56, y: 0.48), radialDistance: 0.52, velocity: 0.36)
                            }
                        )
                    }

                    Rectangle().fill(DetentTheme.hairline).frame(height: 1)

                    // 2. Mechanical Rocker Toggle
                    BenchSection(label: "02 · Mechanical Toggle", roleTag: store.benchToggleOn ? "TOGGLE ON" : "TOGGLE OFF") {
                        HStack {
                            Text(store.benchToggleOn ? "Engaged" : "Disengaged")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(DetentTheme.inkPrimary)
                            Spacer()
                            MechanicalToggleControl(isOn: $store.benchToggleOn, reduceMotion: reduceMotion) { newVal in
                                store.strike(
                                    role: newVal ? .toggleOn : .toggleOff,
                                    normalizedPoint: CGPoint(x: newVal ? 0.62 : 0.38, y: 0.5),
                                    radialDistance: 0.25,
                                    velocity: 0.88
                                )
                            }
                        }
                    }

                    Rectangle().fill(DetentTheme.hairline).frame(height: 1)

                    // 3. 12-Notch Detent Precision Rail
                    BenchSection(label: "03 · Detent Precision Rail", roleTag: "STEP \(store.benchDetentStep + 1)/12") {
                        DetentRailControl(step: $store.benchDetentStep, totalSteps: 12) { newStep in
                            let x = 0.12 + (Double(newStep) / 11.0) * 0.76
                            store.strike(
                                role: .detentTick,
                                normalizedPoint: CGPoint(x: x, y: 0.52),
                                radialDistance: abs(Double(newStep) - 5.5) / 6.0,
                                velocity: 0.78
                            )
                        }
                    }

                    Rectangle().fill(DetentTheme.hairline).frame(height: 1)

                    // 4. Knurled Rotary Watch Crown
                    BenchSection(label: "04 · Rotary Crown Dial", roleTag: "\(store.benchCrownStep * 15)°") {
                        HStack(spacing: 16) {
                            RotaryCrownControl(step: $store.benchCrownStep, reduceMotion: reduceMotion) { newStep in
                                let angle = Double(newStep) * (.pi / 12.0)
                                let nx = 0.5 + cos(angle) * 0.28
                                let ny = 0.5 + sin(angle) * 0.28
                                store.strike(
                                    role: .detentTick,
                                    normalizedPoint: CGPoint(x: nx, y: ny),
                                    radialDistance: 0.62,
                                    velocity: 0.82
                                )
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Drag circularly or click")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundStyle(DetentTheme.inkPrimary)
                                Text("24 mechanical detents per revolution with live haptic ticks.")
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(DetentTheme.inkSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    Rectangle().fill(DetentTheme.hairline).frame(height: 1)

                    // 5. Confirm & Alert Hardware State Strip
                    BenchSection(label: "05 · System Feedback", roleTag: "CONFIRM / ALERT") {
                        HStack(spacing: 10) {
                            Button {
                                store.triggerBenchLED(.confirm)
                                store.strike(role: .confirm, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.12, velocity: 0.9)
                            } label: {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(store.benchLEDState == .confirm ? DetentTheme.confirmGreen : DetentTheme.confirmGreen.opacity(0.3))
                                        .frame(width: 7, height: 7)
                                    Text("Confirm")
                                        .font(.system(size: 12, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(DetentTheme.elevatedSurface, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .strokeBorder(store.benchLEDState == .confirm ? DetentTheme.confirmGreen : DetentTheme.hairline, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(DetentTheme.inkPrimary)

                            Button {
                                store.triggerBenchLED(.alert)
                                store.strike(role: .alert, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.72, velocity: 0.92)
                            } label: {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(store.benchLEDState == .alert ? DetentTheme.alertAmber : DetentTheme.alertAmber.opacity(0.3))
                                        .frame(width: 7, height: 7)
                                    Text("Alert")
                                        .font(.system(size: 12, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(DetentTheme.elevatedSurface, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .strokeBorder(store.benchLEDState == .alert ? DetentTheme.alertAmber : DetentTheme.hairline, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(DetentTheme.inkPrimary)
                        }
                    }
                }
            }
        }
        .background(DetentTheme.recessedWell)
    }
}

private struct BenchSection<Content: View>: View {
    let label: String
    let roleTag: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                DetentTheme.hardwareLegend(label)
                Spacer()
                Text(roleTag)
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(DetentTheme.inkSecondary)
            }
            content
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

private struct PushSwitchControl: View {
    @Binding var isPressed: Bool
    let reduceMotion: Bool
    let onPress: () -> Void
    let onRelease: () -> Void

    var body: some View {
        HStack {
            Text("Commit Action")
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(.white)
            Spacer()
            Text("HOLD & RELEASE")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isPressed ? DetentTheme.vermilion.opacity(0.85) : DetentTheme.vermilion)
        )
        .scaleEffect(isPressed && !reduceMotion ? 0.975 : 1.0)
        .animation(.spring(response: 0.16, dampingFraction: 0.72), value: isPressed)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                        onPress()
                    }
                }
                .onEnded { _ in
                    if isPressed {
                        isPressed = false
                        onRelease()
                    }
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Test Push Button")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            onPress()
        }
    }
}

private struct MechanicalToggleControl: View {
    @Binding var isOn: Bool
    let reduceMotion: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Button {
            isOn.toggle()
            onChange(isOn)
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? DetentTheme.vermilion : DetentTheme.chassis)
                    .frame(width: 52, height: 28)
                    .overlay(Capsule().strokeBorder(DetentTheme.hairline, lineWidth: 1))

                Circle()
                    .fill(DetentTheme.elevatedSurface)
                    .frame(width: 22, height: 22)
                    .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                    .padding(3)
            }
            .animation(reduceMotion ? .none : .spring(response: 0.22, dampingFraction: 0.72), value: isOn)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Mechanical Toggle Switch")
        .accessibilityValue(isOn ? "On" : "Off")
    }
}

private struct DetentRailControl: View {
    @Binding var step: Int
    let totalSteps: Int
    let onStepChange: (Int) -> Void

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                let w = max(1, geo.size.width)
                let frac = CGFloat(step) / CGFloat(max(1, totalSteps - 1))
                let knobX = frac * (w - 16) + 8

                ZStack(alignment: .leading) {
                    // Tick marks
                    HStack(spacing: 0) {
                        ForEach(0..<totalSteps, id: \.self) { i in
                            VStack {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(i <= step ? DetentTheme.vermilion : DetentTheme.inkSecondary.opacity(0.35))
                                    .frame(width: 2, height: i == step ? 12 : 7)
                            }
                            if i < totalSteps - 1 {
                                Spacer(minLength: 0)
                            }
                        }
                    }
                    .padding(.horizontal, 7)

                    // Sliding machined indicator
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(DetentTheme.inkPrimary)
                        .frame(width: 14, height: 22)
                        .overlay(
                            Rectangle()
                                .fill(DetentTheme.vermilion)
                                .frame(width: 2, height: 10)
                        )
                        .offset(x: knobX - 7)
                }
                .frame(height: 26)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            let clamped = min(1, max(0, drag.location.x / w))
                            let next = Int((clamped * CGFloat(totalSteps - 1)).rounded())
                            if next != step {
                                step = next
                                onStepChange(next)
                            }
                        }
                )
            }
            .frame(height: 26)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Detent Precision Rail")
        .accessibilityValue("Step \(step + 1) of \(totalSteps)")
        .accessibilityAdjustableAction { dir in
            switch dir {
            case .increment:
                if step < totalSteps - 1 { step += 1; onStepChange(step) }
            case .decrement:
                if step > 0 { step -= 1; onStepChange(step) }
            @unknown default: break
            }
        }
    }
}

private struct RotaryCrownControl: View {
    @Binding var step: Int
    let reduceMotion: Bool
    let onStepChange: (Int) -> Void

    @State private var lastAngle: Double?

    var body: some View {
        let degrees = Double(step) * 15.0
        ZStack {
            // Outer machined knurling ticks
            ForEach(0..<24, id: \.self) { i in
                Capsule()
                    .fill(DetentTheme.inkSecondary.opacity(i % 6 == 0 ? 0.65 : 0.25))
                    .frame(width: i % 6 == 0 ? 2 : 1, height: i % 6 == 0 ? 6 : 4)
                    .offset(y: -31)
                    .rotationEffect(.degrees(Double(i) * 15))
            }

            // Crown dial body
            Circle()
                .fill(DetentTheme.elevatedSurface)
                .frame(width: 50, height: 50)
                .overlay(Circle().strokeBorder(DetentTheme.hairline, lineWidth: 1.2))
                .shadow(color: .black.opacity(0.14), radius: 2.5, y: 1)

            // Vermilion index dot
            Circle()
                .fill(DetentTheme.vermilion)
                .frame(width: 6, height: 6)
                .offset(y: -15)
                .rotationEffect(.degrees(degrees))
                .animation(reduceMotion ? .none : .spring(response: 0.15, dampingFraction: 0.8), value: step)
        }
        .frame(width: 68, height: 68)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    let dx = Double(drag.location.x - 34)
                    let dy = Double(drag.location.y - 34)
                    guard hypot(dx, dy) > 6 else { return }
                    let ang = atan2(dy, dx)
                    if let prev = lastAngle {
                        var delta = ang - prev
                        if delta > .pi { delta -= 2 * .pi }
                        if delta < -.pi { delta += 2 * .pi }
                        let stepDelta = Int((delta / (.pi / 12.0)).rounded())
                        if stepDelta != 0 {
                            step = (step + stepDelta + 240) % 24
                            lastAngle = ang
                            onStepChange(step)
                        }
                    } else {
                        lastAngle = ang
                    }
                }
                .onEnded { drag in
                    if hypot(drag.translation.width, drag.translation.height) < 3 {
                        step = (step + 1) % 24
                        onStepChange(step)
                    }
                    lastAngle = nil
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rotary Crown Dial")
        .accessibilityValue("\(step * 15) degrees")
        .accessibilityAdjustableAction { dir in
            switch dir {
            case .increment: step = (step + 1) % 24; onStepChange(step)
            case .decrement: step = (step + 23) % 24; onStepChange(step)
            @unknown default: break
            }
        }
    }
}
