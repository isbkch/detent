import SwiftUI

struct ContentView: View {
    @Bindable var store: DetentStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isSculptFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            TopInstrumentBar(store: store)

            Rectangle().fill(DetentTheme.hairline).frame(height: 1)

            // Main 3-Column Hardware Workbench
            HStack(spacing: 0) {
                KitSidebarView(store: store)
                    .frame(width: 224)

                Rectangle().fill(DetentTheme.hairline).frame(width: 1)

                CenterAcousticStage(store: store, reduceMotion: reduceMotion, isSculptFocused: $isSculptFocused)
                    .frame(minWidth: 440, maxWidth: .infinity, maxHeight: .infinity)

                Rectangle().fill(DetentTheme.hairline).frame(width: 1)

                LiveTestBenchView(store: store)
                    .frame(width: 292)
            }
        }
        .background(DetentTheme.chassis)
        .ignoresSafeArea(.container, edges: .top)
        .preferredColorScheme(store.appearanceMode.colorScheme)
        .sheet(isPresented: $store.showingExportSheet) {
            ExportSheetView(store: store)
        }
        .overlay(alignment: .bottom) {
            if let toast = store.statusBanner {
                HStack(spacing: 8) {
                    Image(systemName: toast.isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                        .foregroundStyle(toast.isError ? DetentTheme.alertAmber : DetentTheme.confirmGreen)
                    Text(toast.message)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(DetentTheme.inkPrimary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(DetentTheme.elevatedSurface, in: Capsule())
                .overlay(Capsule().strokeBorder(DetentTheme.hairline, lineWidth: 1))
                .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
                .padding(.bottom, 16)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.2), value: store.statusBanner?.id)
        .onChange(of: store.sculptFieldFocused) { _, focused in
            if focused {
                isSculptFocused = true
                store.sculptFieldFocused = false
            }
        }
    }
}

private struct TopInstrumentBar: View {
    @Bindable var store: DetentStore

    var body: some View {
        HStack(spacing: 12) {
            // Space for unified macOS window traffic lights
            Spacer().frame(width: 72)

            // Brand mark + active kit/role breadcrumb
            HStack(spacing: 8) {
                Circle()
                    .fill(DetentTheme.vermilion)
                    .frame(width: 8, height: 8)
                Text("DETENT")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .tracking(1.6)
                    .foregroundStyle(DetentTheme.inkPrimary)

                Text("/")
                    .foregroundStyle(DetentTheme.inkSecondary.opacity(0.5))

                Text("\(store.activeKit.name) · \(store.selectedRole.displayName)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(DetentTheme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            // Undo / Redo buttons
            HStack(spacing: 4) {
                Button { store.undo() } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 11.5, weight: .medium))
                        .frame(width: 26, height: 24)
                }
                .buttonStyle(.plain)
                .foregroundStyle(store.canUndo ? DetentTheme.inkPrimary : DetentTheme.inkSecondary.opacity(0.35))
                .disabled(!store.canUndo)
                .help("Undo (⌘Z)")
                .accessibilityLabel("Undo")

                Button { store.redo() } label: {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 11.5, weight: .medium))
                        .frame(width: 26, height: 24)
                }
                .buttonStyle(.plain)
                .foregroundStyle(store.canRedo ? DetentTheme.inkPrimary : DetentTheme.inkSecondary.opacity(0.35))
                .disabled(!store.canRedo)
                .help("Redo (⇧⌘Z)")
                .accessibilityLabel("Redo")
            }
            .padding(.horizontal, 4)
            .background(DetentTheme.recessedWell, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))

            // Audio Mute Toggle
            Button {
                store.isMuted.toggle()
            } label: {
                Image(systemName: store.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 11.5))
                    .foregroundStyle(store.isMuted ? DetentTheme.alertAmber : DetentTheme.inkPrimary)
                    .frame(width: 28, height: 26)
                    .background(DetentTheme.recessedWell, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .help(store.isMuted ? "Unmute Audio (⌘M)" : "Mute Audio (⌘M)")
            .accessibilityLabel(store.isMuted ? "Unmute Audio" : "Mute Audio")

            // Appearance Mode Cycle
            Button {
                let all = AppearanceMode.allCases
                let nextIdx = ((all.firstIndex(of: store.appearanceMode) ?? 0) + 1) % all.count
                store.appearanceMode = all[nextIdx]
            } label: {
                Image(systemName: store.appearanceMode == .dark ? "moon.fill" : (store.appearanceMode == .light ? "sun.max.fill" : "circle.lefthalf.filled"))
                    .font(.system(size: 11.5))
                    .foregroundStyle(DetentTheme.inkPrimary)
                    .frame(width: 28, height: 26)
                    .background(DetentTheme.recessedWell, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .help("Appearance: \(store.appearanceMode.displayName)")
            .accessibilityLabel("Switch Appearance, currently \(store.appearanceMode.displayName)")

            // Export Kit Primary CTA
            Button {
                store.showingExportSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 11, weight: .semibold))
                    Text("Export Kit")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(DetentTheme.vermilion, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .help("Export .caf, .wav, and SwiftUI code (⌘E)")
            .accessibilityLabel("Export Sound Kit")
        }
        .padding(.horizontal, 16)
        .padding(.top, 11)
        .padding(.bottom, 10)
        .background(DetentTheme.chassis)
    }
}

private struct CenterAcousticStage: View {
    @Bindable var store: DetentStore
    let reduceMotion: Bool
    var isSculptFocused: FocusState<Bool>.Binding

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // First-launch tactile hint banner (dismissible)
                if store.showOnboardingBanner {
                    HStack(spacing: 10) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(DetentTheme.vermilion)
                        Text("Tap or drag anywhere on the plate — center is warm, rim is bright. Test your kit live on the right bench.")
                            .font(.system(size: 11.5))
                            .foregroundStyle(DetentTheme.inkPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 4)
                        Button {
                            store.dismissOnboarding()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(DetentTheme.inkSecondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Dismiss hint")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(DetentTheme.recessedWell, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
                }

                // Signature Metal Resonant Plate + Waveform/Modal Readout
                ZStack {
                    ResonantPlateView(
                        patch: store.activePatch,
                        kitIndex: store.activeKitIndex,
                        latestStrike: store.latestStrike,
                        reduceMotion: reduceMotion
                    ) { pt, radial, vel in
                        store.strike(role: store.selectedRole, normalizedPoint: pt, radialDistance: radial, velocity: vel)
                    }

                    // Top-left & bottom telemetry overlays (non-interactive hit-test pass-through)
                    VStack {
                        HStack(spacing: 8) {
                            Text("RESONANT PLATE · TAP OR SPACE")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .tracking(0.9)
                                .lineLimit(1)
                                .foregroundStyle(Color(white: 0.78).opacity(0.82))
                            Spacer(minLength: 4)
                            Text(String(format: "%.0f Hz · Q %.1f · %.0f ms",
                                        store.activePatch.fundamentalHz,
                                        store.activePatch.estimatedQFactor,
                                        store.activePatch.decayMs))
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .monospacedDigit()
                                .lineLimit(1)
                                .foregroundStyle(Color(red: 0.98, green: 0.56, blue: 0.36))
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 11)

                        Spacer()

                        // Live synthesized impulse waveform + 6 modal partials strip
                        HStack(alignment: .bottom, spacing: 14) {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 8) {
                                    Text("IMPULSE")
                                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                                        .tracking(0.8)
                                        .foregroundStyle(Color.white.opacity(0.42))
                                    Text(peakDBText(store.latestSynthesis.peakAmplitude))
                                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                                        .monospacedDigit()
                                        .foregroundStyle(Color(red: 0.98, green: 0.56, blue: 0.36).opacity(0.85))
                                }
                                WaveformStripView(samples: store.latestSynthesis.waveformPreview)
                                    .frame(height: 24)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("6 MODES")
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                                    .tracking(0.8)
                                    .foregroundStyle(Color.white.opacity(0.42))
                                ModalPartialsBarView(partials: store.latestSynthesis.partials)
                                    .frame(width: 112, height: 24)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 10)
                    }
                    .allowsHitTesting(false)
                }
                .frame(minHeight: 240, idealHeight: 310, maxHeight: 440)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(DetentTheme.hairline, lineWidth: 1)
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Resonant Plate for \(store.selectedRole.displayName). Press Space or activate to strike.")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction {
                    store.strike(role: store.selectedRole)
                }

                // On-Device AI Material Sculpt Bar (Non-Chat Physical Translator)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: "tuningfork")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(DetentTheme.vermilion)

                        TextField("Describe a physical material (e.g. \"heavy brass Leica shutter\")", text: $store.sculptPrompt)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12.5))
                            .foregroundStyle(DetentTheme.inkPrimary)
                            .focused(isSculptFocused)
                            .onSubmit {
                                store.runMaterialSculpt()
                            }
                            .accessibilityLabel("Material description for on-device acoustic sculpting")

                        Button {
                            store.runMaterialSculpt()
                        } label: {
                            HStack(spacing: 5) {
                                if store.isSculpting {
                                    ProgressView()
                                        .controlSize(.small)
                                        .scaleEffect(0.75)
                                } else {
                                    Text("Sculpt")
                                        .font(.system(size: 11.5, weight: .semibold))
                                }
                            }
                            .foregroundStyle(DetentTheme.chassis)
                            .frame(minWidth: 64)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(DetentTheme.inkPrimary, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(store.isSculpting)
                        .help("Translate physical description into modal acoustics on-device (Return)")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(DetentTheme.elevatedSurface, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))

                    if let err = store.sculptErrorText {
                        Text(err)
                            .font(.system(size: 10.5))
                            .foregroundStyle(DetentTheme.alertAmber)
                            .padding(.leading, 4)
                    } else if let status = store.sculptStatusText {
                        Text(status)
                            .font(.system(size: 10.5, design: .monospaced))
                            .foregroundStyle(DetentTheme.confirmGreen)
                            .padding(.leading, 4)
                    }
                }

                // Physics Parameter Matrix
                PhysicsControlsView(store: store)
            }
            .padding(18)
        }
        .background(DetentTheme.chassis)
    }

    private func peakDBText(_ peak: Float) -> String {
        let clamped = max(0.0001, Double(peak))
        let db = 20.0 * log10(clamped)
        return String(format: "%.1f dBFS", db)
    }
}

private struct WaveformStripView: View {
    let samples: [Float]

    var body: some View {
        Canvas { ctx, size in
            guard samples.count > 1 else { return }
            let midY = size.height * 0.5
            let stepX = size.width / CGFloat(samples.count - 1)

            // Center baseline
            var axis = Path()
            axis.move(to: CGPoint(x: 0, y: midY))
            axis.addLine(to: CGPoint(x: size.width, y: midY))
            ctx.stroke(axis, with: .color(.white.opacity(0.14)), lineWidth: 0.75)

            // Impulse waveform trace
            var trace = Path()
            for (i, s) in samples.enumerated() {
                let x = CGFloat(i) * stepX
                let y = midY - CGFloat(s) * (size.height * 0.45)
                if i == 0 { trace.move(to: CGPoint(x: x, y: y)) }
                else { trace.addLine(to: CGPoint(x: x, y: y)) }
            }
            ctx.stroke(trace, with: .color(Color(red: 0.98, green: 0.44, blue: 0.22).opacity(0.92)), lineWidth: 1.35)
        }
    }
}

private struct ModalPartialsBarView: View {
    let partials: [ModalPartial]

    var body: some View {
        HStack(alignment: .bottom, spacing: 5) {
            let maxAmp = max(0.01, partials.map(\.amplitude).max() ?? 1.0)
            ForEach(Array(partials.enumerated()), id: \.offset) { idx, p in
                let hFrac = CGFloat(min(1.0, max(0.12, p.amplitude / maxAmp)))
                VStack(spacing: 2) {
                    Spacer(minLength: 0)
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(idx == 0 ? Color(red: 0.98, green: 0.44, blue: 0.22) : Color.white.opacity(0.55))
                        .frame(height: max(3, 22 * hFrac))
                }
            }
        }
    }
}
