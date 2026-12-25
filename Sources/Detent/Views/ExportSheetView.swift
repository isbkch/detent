import SwiftUI
import AppKit

struct ExportSheetView: View {
    @Bindable var store: DetentStore
    @Environment(\.dismiss) private var dismiss

    @State private var options = KitExportOptions()
    @State private var exportResultMessage: String?
    @State private var exportErrorMessage: String?
    @State private var lastExportedURL: URL?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Export Sound Kit")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(DetentTheme.inkPrimary)
                    Text("\(store.activeKit.name) · 6 UI roles · 48 kHz 24-bit PCM")
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundStyle(DetentTheme.inkSecondary)
                }
                Spacer()
                Button("Close") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .focusEffectDisabled()
            }
            .padding(18)

            Rectangle().fill(DetentTheme.hairline).frame(height: 1)

            // Format Selection
            VStack(alignment: .leading, spacing: 10) {
                DetentTheme.hardwareLegend("Deliverables")
                HStack(spacing: 16) {
                    Toggle("Apple .caf (24-bit)", isOn: $options.includeCAF)
                    Toggle("Universal .wav (24-bit)", isOn: $options.includeWAV)
                    Toggle("DetentSoundKit.swift", isOn: $options.includeSwiftCode)
                    Toggle(".detent.json", isOn: $options.includeJSON)
                }
                .toggleStyle(.checkbox)
                .font(.system(size: 12))
            }
            .padding(18)

            Rectangle().fill(DetentTheme.hairline).frame(height: 1)

            // Generated SwiftUI / AppKit Drop-In Preview
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    DetentTheme.hardwareLegend("Drop-in Swift Integration")
                    Spacer()
                    Button {
                        store.copySwiftCodeToClipboard()
                    } label: {
                        Label("Copy Swift", systemImage: "doc.on.doc")
                            .font(.system(size: 11.5, weight: .medium))
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(DetentTheme.vermilion)
                }

                ScrollView {
                    Text(KitExporter.generateSwiftCode(for: store.activeKit))
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(DetentTheme.inkPrimary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                }
                .frame(height: 220)
                .background(DetentTheme.recessedWell, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
            }
            .padding(18)

            if let msg = exportResultMessage {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(DetentTheme.confirmGreen)
                    Text(msg)
                        .font(.system(size: 12))
                        .foregroundStyle(DetentTheme.inkPrimary)
                    Spacer()
                    if let url = lastExportedURL {
                        Button("Reveal in Finder") {
                            NSWorkspace.shared.activateFileViewerSelecting([url])
                        }
                        .font(.system(size: 11.5, weight: .medium))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
            }

            if let err = exportErrorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(DetentTheme.alertAmber)
                    Text(err)
                        .font(.system(size: 12))
                        .foregroundStyle(DetentTheme.alertAmber)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
            }

            Rectangle().fill(DetentTheme.hairline).frame(height: 1)

            // Footer Actions
            HStack {
                Text("All audio files are synthesized locally at 48 kHz.")
                    .font(.system(size: 11))
                    .foregroundStyle(DetentTheme.inkSecondary)
                Spacer()
                Button("Export to Folder…") {
                    chooseFolderAndExport()
                }
                .buttonStyle(.borderedProminent)
                .tint(DetentTheme.vermilion)
                .keyboardShortcut(.defaultAction)
                .disabled(!options.includeCAF && !options.includeWAV && !options.includeSwiftCode && !options.includeJSON)
            }
            .padding(16)
        }
        .frame(width: 640)
        .tint(DetentTheme.vermilion)
        .background(DetentTheme.chassis)
    }

    private func chooseFolderAndExport() {
        exportErrorMessage = nil
        exportResultMessage = nil
        let panel = NSOpenPanel()
        panel.title = "Choose Export Folder"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.prompt = "Export Kit Here"
        guard panel.runModal() == .OK, let dir = panel.url else { return }

        do {
            let summary = try KitExporter.export(kit: store.activeKit, to: dir, options: options)
            lastExportedURL = summary.destinationURL
            exportResultMessage = "Exported \(summary.filesWritten.count) files to \(summary.destinationURL.lastPathComponent)."
            store.strike(role: .confirm)
        } catch {
            exportErrorMessage = error.localizedDescription
            store.strike(role: .alert)
        }
    }
}
