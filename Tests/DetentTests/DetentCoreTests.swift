import XCTest
import AVFoundation
@testable import Detent

final class DetentCoreTests: XCTestCase {

    func testAllFactoryKitsSynthesizeCleanly() {
        for kit in SoundKit.factoryKits {
            for role in SoundRole.allCases {
                let patch = kit.patch(for: role)
                let res = ModalSynthesizer.synthesize(patch: patch, radialPosition: 0.25, velocity: 0.9, seed: 101)
                XCTAssertGreaterThan(res.samples.count, 256, "\(kit.name) \(role.displayName) should have samples")
                XCTAssertEqual(res.partials.count, 6)
                XCTAssertEqual(res.waveformPreview.count, 96)
                XCTAssertGreaterThan(res.peakAmplitude, 0.05, "\(kit.name) \(role.displayName) should be audible")
                XCTAssertLessThanOrEqual(res.peakAmplitude, 0.95, "\(kit.name) \(role.displayName) should not clip")
                XCTAssertTrue(res.samples.allSatisfy { $0.isFinite }, "All samples must be finite")
            }
        }
    }

    func testRadialStrikePositionShiftsOvertoneEnergy() {
        let patch = SoundKit.anodizedAluminum.patch(for: .click)
        let center = ModalSynthesizer.synthesize(patch: patch, radialPosition: 0.0, velocity: 0.85, seed: 7)
        let rim = ModalSynthesizer.synthesize(patch: patch, radialPosition: 1.0, velocity: 0.85, seed: 7)

        let centerRatio = center.partials[1].amplitude / max(0.001, center.partials[0].amplitude)
        let rimRatio = rim.partials[1].amplitude / max(0.001, rim.partials[0].amplitude)
        XCTAssertGreaterThan(rimRatio, centerRatio, "Striking near the rim should excite brighter higher modes than striking center")
    }

    func testPatchClampingProtectsAgainstExtremeInputs() {
        var extreme = AcousticPatch(
            fundamentalHz: -500,
            inharmonicity: 99,
            decayMs: 0,
            strikerHardness: -10,
            cavityWarmth: 50,
            pitchDrop: -1,
            microVariation: 2,
            secondPulseMs: 999,
            secondPulseRatio: 0.01,
            geometry: .disc,
            haptic: .alignment
        )
        extreme.clamp()
        XCTAssertEqual(extreme.fundamentalHz, 120)
        XCTAssertEqual(extreme.inharmonicity, 1.0)
        XCTAssertEqual(extreme.decayMs, 6)
        XCTAssertEqual(extreme.strikerHardness, 0.0)
        XCTAssertEqual(extreme.cavityWarmth, 1.0)
        XCTAssertEqual(extreme.secondPulseMs, 140)
        XCTAssertEqual(extreme.secondPulseRatio, 0.5)

        let res = ModalSynthesizer.synthesize(patch: extreme)
        XCTAssertTrue(res.samples.allSatisfy { $0.isFinite })
    }

    func testSoundKitJSONRoundTrip() throws {
        let original = SoundKit.leicaBrass
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SoundKit.self, from: data)
        XCTAssertEqual(original, decoded)
    }

    func testKitExporterWritesValidAudioAndSwiftFiles() throws {
        let tmpDir = FileManager.default.temporaryDirectory.appendingPathComponent("DetentExportTest_\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmpDir) }

        let summary = try KitExporter.export(kit: .kyotoCeramic, to: tmpDir, options: KitExportOptions())
        // 6 CAF + 6 WAV + 1 Swift + 1 JSON = 14 files
        XCTAssertEqual(summary.filesWritten.count, 14)

        let clickCAF = summary.destinationURL.appendingPathComponent("click.caf")
        let audioFile = try AVAudioFile(forReading: clickCAF)
        XCTAssertEqual(audioFile.fileFormat.sampleRate, 48_000)
        XCTAssertGreaterThan(audioFile.length, 500)

        let swiftFile = summary.destinationURL.appendingPathComponent("DetentSoundKit.swift")
        let swiftSource = try String(contentsOf: swiftFile, encoding: .utf8)
        XCTAssertTrue(swiftSource.contains("public final class DetentSoundKit"))
        XCTAssertTrue(swiftSource.contains("Kyoto Ceramic"))
    }

    func testMaterialSculptorFallbackKeywords() async {
        let sculptor = MaterialSculptor()
        let base = SoundKit.anodizedAluminum.patch(for: .click)
        let wood = await sculptor.deterministicFallback(prompt: "heavy warm walnut wood knock", role: .click, basePatch: base)
        let glass = await sculptor.deterministicFallback(prompt: "tiny crisp frosted glass tick", role: .detentTick, basePatch: base)
        XCTAssertLessThan(wood.patch.fundamentalHz, glass.patch.fundamentalHz)
        XCTAssertGreaterThan(wood.patch.cavityWarmth, glass.patch.cavityWarmth)
    }

    @MainActor
    func testDetentStoreUndoRedoAndRoleSwitching() {
        let store = DetentStore()
        store.isMuted = true
        store.hapticsEnabled = false

        let initialHz = store.activePatch.fundamentalHz
        store.updateActivePatch({ $0.fundamentalHz = 1850 }, checkpoint: true)
        XCTAssertEqual(store.activePatch.fundamentalHz, 1850)
        XCTAssertTrue(store.canUndo)

        store.undo()
        XCTAssertEqual(store.activePatch.fundamentalHz, initialHz)
        XCTAssertTrue(store.canRedo)

        store.redo()
        XCTAssertEqual(store.activePatch.fundamentalHz, 1850)

        store.selectRole(.confirm, audition: false)
        XCTAssertEqual(store.selectedRole, .confirm)

        // Verify empty sculpt prompt sets error and clears stale status
        store.sculptStatusText = "Stale status"
        store.sculptPrompt = "   "
        store.runMaterialSculpt()
        XCTAssertNil(store.sculptStatusText)
        XCTAssertNotNil(store.sculptErrorText)

        // Verify kit switch clears sculpt error/status
        store.selectKit(at: 1)
        XCTAssertNil(store.sculptErrorText)
        XCTAssertNil(store.sculptStatusText)
    }
}
