import SwiftUI
import AppKit

@main
struct DetentApp: App {
    @State private var store = DetentStore()

    var body: some Scene {
        WindowGroup("Detent") {
            ContentView(store: store)
                .frame(minWidth: 940, minHeight: 640)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1240, height: 780)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Kit File…") {
                    store.openKitFromFile()
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("Save Kit As…") {
                    store.saveKitToFile()
                }
                .keyboardShortcut("s", modifiers: .command)

                Divider()

                Button("Export Sound Kit…") {
                    store.showingExportSheet = true
                }
                .keyboardShortcut("e", modifiers: .command)

                Button("Copy DetentSoundKit.swift") {
                    store.copySwiftCodeToClipboard()
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])
            }

            CommandGroup(replacing: .undoRedo) {
                Button("Undo") { store.undo() }
                    .keyboardShortcut("z", modifiers: .command)
                    .disabled(!store.canUndo)

                Button("Redo") { store.redo() }
                    .keyboardShortcut("z", modifiers: [.command, .shift])
                    .disabled(!store.canRedo)
            }

            CommandMenu("Audition") {
                Button("Strike Resonant Plate") {
                    store.strike(role: store.selectedRole)
                }
                .keyboardShortcut(.space, modifiers: [])

                Button("Play All 6 Kit Roles") {
                    store.auditionWholeKitSequence()
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])

                Divider()

                ForEach(SoundRole.allCases) { role in
                    Button("Select \(role.displayName)") {
                        store.selectRole(role)
                    }
                    .keyboardShortcut(KeyEquivalent(role.shortcutDigit), modifiers: .command)
                }

                Divider()

                Button("Focus Material Sculptor") {
                    store.sculptFieldFocused = true
                }
                .keyboardShortcut("k", modifiers: .command)

                Button("Mutate Physical Character") {
                    store.randomizeOrganicCharacter()
                }
                .keyboardShortcut("r", modifiers: .command)

                Button(store.isMuted ? "Unmute Audio" : "Mute Audio") {
                    store.isMuted.toggle()
                }
                .keyboardShortcut("m", modifiers: .command)
            }

            CommandMenu("Appearance") {
                ForEach(AppearanceMode.allCases) { mode in
                    Button(mode.displayName) {
                        store.appearanceMode = mode
                    }
                }
            }
        }
    }
}
