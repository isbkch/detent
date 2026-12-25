import Foundation
import SwiftUI
import AppKit

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var nsAppearance: NSAppearance? {
        switch self {
        case .system: return nil
        case .light: return NSAppearance(named: .aqua)
        case .dark: return NSAppearance(named: .darkAqua)
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

@Observable
@MainActor
final class DetentStore {
    // Active Kit & Role
    var kits: [SoundKit] = SoundKit.factoryKits
    var activeKitIndex: Int = 0
    var selectedRole: SoundRole = .click

    // Audio & Synthesis
    let audioEngine = AudioPlaybackEngine()
    let sculptor = MaterialSculptor()
    var isMuted: Bool = false {
        didSet { audioEngine.setMuted(isMuted) }
    }
    var hapticsEnabled: Bool = true
    var latestStrike: StrikeImpulse?
    var latestSynthesis: SynthesisResult

    // Live Test Bench interactive states
    var benchToggleOn: Bool = false
    var benchDetentStep: Int = 5
    var benchCrownStep: Int = 0
    var benchButtonPressed: Bool = false
    var benchLEDState: BenchLEDState = .idle

    // AI Material Sculptor
    var sculptPrompt: String = ""
    var isSculpting: Bool = false
    var sculptStatusText: String?
    var sculptErrorText: String?
    var sculptFieldFocused: Bool = false

    // Sheets & UI state
    var showingExportSheet: Bool = false
    var appearanceMode: AppearanceMode = .system {
        didSet { NSApp?.appearance = appearanceMode.nsAppearance }
    }
    var showOnboardingBanner: Bool = true
    var statusBanner: StatusToast?

    // Undo / Redo
    private var undoStack: [SoundKit] = []
    private var redoStack: [SoundKit] = []
    private let maxUndoDepth = 40

    enum BenchLEDState: Equatable {
        case idle
        case confirm
        case alert
    }

    struct StatusToast: Equatable, Identifiable {
        let id = UUID()
        let message: String
        let isError: Bool
    }

    var activeKit: SoundKit {
        get { kits[activeKitIndex] }
        set { kits[activeKitIndex] = newValue }
    }

    var activePatch: AcousticPatch {
        get { activeKit.patch(for: selectedRole) }
        set {
            activeKit.setPatch(newValue, for: selectedRole)
            recomputePreview()
        }
    }

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    init() {
        let initialPatch = SoundKit.anodizedAluminum.patch(for: .click)
        self.latestSynthesis = ModalSynthesizer.synthesize(patch: initialPatch, radialPosition: 0.25, velocity: 0.85, seed: 42)
        if UserDefaults.standard.bool(forKey: "detent.hasDismissedOnboarding") {
            self.showOnboardingBanner = false
        }
        setupAutomationObserver()
    }

    // MARK: - Kit & Role Selection

    func selectKit(at index: Int) {
        guard kits.indices.contains(index) else { return }
        recordUndoCheckpoint()
        activeKitIndex = index
        sculptStatusText = nil
        sculptErrorText = nil
        recomputePreview()
        strike(role: selectedRole, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.2, velocity: 0.8)
    }

    func selectRole(_ role: SoundRole, audition: Bool = true) {
        selectedRole = role
        sculptStatusText = nil
        sculptErrorText = nil
        recomputePreview()
        if audition {
            strike(role: role, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.22, velocity: 0.82)
        }
    }

    // MARK: - Patch Editing + Undo/Redo

    func beginParameterEdit() {
        recordUndoCheckpoint()
    }

    func updateActivePatch(_ mutate: (inout AcousticPatch) -> Void, checkpoint: Bool = false) {
        if checkpoint { recordUndoCheckpoint() }
        var p = activePatch
        mutate(&p)
        p.clamp()
        activeKit.setPatch(p, for: selectedRole)
        recomputePreview()
    }

    func resetSelectedRole() {
        guard let factory = SoundKit.factoryKits.first(where: { $0.id == activeKit.id }) ?? SoundKit.factoryKits.first else { return }
        recordUndoCheckpoint()
        activeKit.setPatch(factory.patch(for: selectedRole), for: selectedRole)
        recomputePreview()
        strike(role: selectedRole)
        showToast("Reset \(selectedRole.displayName) to factory physics")
    }

    func randomizeOrganicCharacter() {
        recordUndoCheckpoint()
        updateActivePatch { p in
            p.fundamentalHz = Double.random(in: 280...1950).rounded()
            p.inharmonicity = (Double.random(in: 0.08...0.68) * 100).rounded() / 100
            p.decayMs = Double.random(in: 12...145).rounded()
            p.strikerHardness = (Double.random(in: 0.25...0.95) * 100).rounded() / 100
            p.cavityWarmth = (Double.random(in: 0.12...0.78) * 100).rounded() / 100
            p.pitchDrop = (Double.random(in: 0.08...0.58) * 100).rounded() / 100
            p.geometry = MaterialGeometry.allCases.randomElement() ?? .disc
        }
        strike(role: selectedRole)
    }

    private func recordUndoCheckpoint() {
        if undoStack.last == activeKit { return }
        undoStack.append(activeKit)
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst()
        }
        redoStack.removeAll()
    }

    func undo() {
        guard let previous = undoStack.popLast() else { return }
        redoStack.append(activeKit)
        activeKit = previous
        recomputePreview()
        strike(role: selectedRole)
    }

    func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(activeKit)
        activeKit = next
        recomputePreview()
        strike(role: selectedRole)
    }

    // MARK: - Striking & Auditioning

    func strike(
        role: SoundRole? = nil,
        normalizedPoint: CGPoint = CGPoint(x: 0.5, y: 0.5),
        radialDistance: Double = 0.22,
        velocity: Double = 0.88
    ) {
        let targetRole = role ?? selectedRole
        let patch = activeKit.patch(for: targetRole)
        let result = audioEngine.trigger(
            patch: patch,
            radialPosition: radialDistance,
            velocity: velocity,
            performHaptic: hapticsEnabled
        )
        if targetRole == selectedRole {
            latestSynthesis = result
        }
        latestStrike = StrikeImpulse(
            id: UUID(),
            normalizedPoint: normalizedPoint,
            intensity: Float(velocity),
            timestamp: CACurrentMediaTime()
        )
    }

    func auditionWholeKitSequence() {
        let roles = SoundRole.allCases
        Task { @MainActor in
            for (idx, r) in roles.enumerated() {
                if idx > 0 {
                    try? await Task.sleep(for: .milliseconds(240))
                }
                self.selectedRole = r
                self.strike(role: r, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.2, velocity: 0.85)
            }
        }
    }

    func triggerBenchLED(_ state: BenchLEDState) {
        benchLEDState = state
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(550))
            if self.benchLEDState == state {
                self.benchLEDState = .idle
            }
        }
    }

    func recomputePreview() {
        latestSynthesis = ModalSynthesizer.synthesize(
            patch: activePatch,
            radialPosition: 0.25,
            velocity: 0.88,
            seed: 42
        )
    }

    // MARK: - On-Device AI Material Sculptor

    func runMaterialSculpt() {
        let prompt = sculptPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        sculptErrorText = nil
        sculptStatusText = nil
        guard !prompt.isEmpty else {
            sculptErrorText = "Describe a physical material (e.g. \"heavy brass camera latch\")."
            return
        }
        isSculpting = true

        let role = selectedRole
        let base = activePatch

        Task {
            do {
                let result = try await sculptor.sculpt(prompt: prompt, role: role, basePatch: base)
                await MainActor.run {
                    self.recordUndoCheckpoint()
                    self.activeKit.setPatch(result.patch, for: role)
                    self.recomputePreview()
                    self.isSculpting = false
                    let engineTag = result.usedOnDeviceAI ? "Apple Intelligence" : "Acoustic Engine"
                    self.sculptStatusText = "Sculpted \"\(result.label)\" via \(engineTag)"
                    self.strike(role: role, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.18, velocity: 0.92)
                }
            } catch {
                await MainActor.run {
                    self.isSculpting = false
                    self.sculptErrorText = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Save & Open .detent.json Kit Files

    func saveKitToFile() {
        let panel = NSSavePanel()
        panel.title = "Save Detent Sound Kit"
        panel.nameFieldStringValue = "\(KitExporter.sanitizedSlug(activeKit.name)).detent.json"
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(activeKit)
            try data.write(to: url, options: .atomic)
            showToast("Saved \(url.lastPathComponent)")
        } catch {
            showToast("Save failed: \(error.localizedDescription)", isError: true)
        }
    }

    func openKitFromFile() {
        let panel = NSOpenPanel()
        panel.title = "Open Detent Sound Kit"
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        loadKit(from: url)
    }

    func loadKit(from url: URL) {
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(SoundKit.self, from: data)
            recordUndoCheckpoint()
            if let existing = kits.firstIndex(where: { $0.id == decoded.id }) {
                kits[existing] = decoded
                activeKitIndex = existing
            } else {
                kits.append(decoded)
                activeKitIndex = kits.count - 1
            }
            recomputePreview()
            strike(role: selectedRole)
            showToast("Loaded kit \"\(decoded.name)\"")
        } catch {
            showToast("Could not open kit: \(error.localizedDescription)", isError: true)
        }
    }

    func copySwiftCodeToClipboard() {
        let code = KitExporter.generateSwiftCode(for: activeKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        showToast("Copied DetentSoundKit.swift to clipboard")
    }

    func dismissOnboarding() {
        showOnboardingBanner = false
        UserDefaults.standard.set(true, forKey: "detent.hasDismissedOnboarding")
    }

    func showToast(_ message: String, isError: Bool = false) {
        let toast = StatusToast(message: message, isError: isError)
        statusBanner = toast
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3.0))
            if self.statusBanner?.id == toast.id {
                self.statusBanner = nil
            }
        }
    }

    // MARK: - Local Test Automation Receiver (Unattended Verification)

    private func setupAutomationObserver() {
        DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("com.detent.app.automation"),
            object: nil,
            queue: .main
        ) { [weak self] note in
            let cmd = note.userInfo?["command"] as? String ?? ""
            let arg = note.userInfo?["arg"] as? String ?? ""
            Task { @MainActor [weak self] in
                self?.handleAutomation(command: cmd, arg: arg)
            }
        }
    }

    private func handleAutomation(command: String, arg: String) {
        switch command {
        case "appearance":
            if let mode = AppearanceMode(rawValue: arg) {
                appearanceMode = mode
            }
        case "kit":
            if let idx = Int(arg) { selectKit(at: idx) }
        case "role":
            if let role = SoundRole(rawValue: arg) { selectRole(role) }
        case "strike":
            let parts = arg.split(separator: ",").compactMap { Double($0) }
            let pt = parts.count >= 2 ? CGPoint(x: parts[0], y: parts[1]) : CGPoint(x: 0.5, y: 0.5)
            strike(role: selectedRole, normalizedPoint: pt, radialDistance: hypot(pt.x - 0.5, pt.y - 0.5) * 2.0, velocity: 0.95)
        case "toggle":
            benchToggleOn.toggle()
            strike(role: benchToggleOn ? .toggleOn : .toggleOff, normalizedPoint: CGPoint(x: 0.5, y: 0.5), radialDistance: 0.25, velocity: 0.9)
        case "detent":
            if let step = Int(arg) {
                benchDetentStep = max(0, min(11, step))
                strike(role: .detentTick, normalizedPoint: CGPoint(x: Double(benchDetentStep) / 11.0, y: 0.5), radialDistance: 0.6, velocity: 0.8)
            }
        case "crown":
            if let step = Int(arg) {
                benchCrownStep = step
                strike(role: .detentTick, normalizedPoint: CGPoint(x: 0.62, y: 0.38), radialDistance: 0.5, velocity: 0.85)
            }
        case "confirm":
            triggerBenchLED(.confirm)
            strike(role: .confirm)
        case "alert":
            triggerBenchLED(.alert)
            strike(role: .alert)
        case "sculpt":
            sculptPrompt = arg
            runMaterialSculpt()
        case "exportSheet":
            showingExportSheet = (arg == "open")
        case "dismissOnboarding":
            dismissOnboarding()
        case "undo":
            undo()
        case "redo":
            redo()
        case "resize":
            let parts = arg.split(separator: "x").compactMap { Double($0) }
            if parts.count == 2, let win = NSApp.windows.first(where: { $0.isVisible }) {
                var frame = win.frame
                frame.size = NSSize(width: parts[0], height: parts[1])
                win.setFrame(frame, display: true, animate: false)
            }
        default:
            break
        }
    }
}
