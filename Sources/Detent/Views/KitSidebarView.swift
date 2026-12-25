import SwiftUI

struct KitSidebarView: View {
    @Bindable var store: DetentStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Material Kit Picker Header
            VStack(alignment: .leading, spacing: 8) {
                DetentTheme.hardwareLegend("Material Kit")

                Menu {
                    ForEach(Array(store.kits.enumerated()), id: \.element.id) { idx, kit in
                        Button {
                            store.selectKit(at: idx)
                        } label: {
                            HStack {
                                Text(kit.name)
                                if idx == store.activeKitIndex {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                    Divider()
                    Button("Open Kit File…") { store.openKitFromFile() }
                    Button("Save Kit As…") { store.saveKitToFile() }
                } label: {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.activeKit.name)
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundStyle(DetentTheme.inkPrimary)
                                .lineLimit(1)
                            Text(store.activeKit.materialSubtitle)
                                .font(.system(size: 10.5))
                                .foregroundStyle(DetentTheme.inkSecondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 4)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(DetentTheme.inkSecondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(DetentTheme.elevatedSurface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(DetentTheme.hairline, lineWidth: 1)
                    )
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
                .accessibilityLabel("Active Material Kit: \(store.activeKit.name)")
            }
            .padding(14)

            Rectangle().fill(DetentTheme.hairline).frame(height: 1)

            // 6 UI Sound Roles
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    DetentTheme.hardwareLegend("UI Roles")
                    Spacer()
                    Button {
                        store.auditionWholeKitSequence()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 8.5))
                            Text("PLAY ALL")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        }
                        .foregroundStyle(DetentTheme.vermilion)
                    }
                    .buttonStyle(.plain)
                    .help("Audition all 6 roles in sequence")
                    .accessibilityLabel("Play all 6 kit roles in sequence")
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 4)

                ScrollView {
                    VStack(spacing: 5) {
                        ForEach(SoundRole.allCases) { role in
                            RoleRow(
                                role: role,
                                patch: store.activeKit.patch(for: role),
                                isSelected: store.selectedRole == role
                            ) {
                                store.selectRole(role)
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 12)
                }
            }

            Spacer(minLength: 0)

            Rectangle().fill(DetentTheme.hairline).frame(height: 1)

            // Footer utility actions
            HStack(spacing: 8) {
                Button {
                    store.randomizeOrganicCharacter()
                } label: {
                    Label("Mutate", systemImage: "die.face.3")
                        .font(.system(size: 11.5, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(DetentTheme.elevatedSurface, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .foregroundStyle(DetentTheme.inkPrimary)
                .help("Generate a fresh physical variation (⌘R)")

                Button {
                    store.resetSelectedRole()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 11.5, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(DetentTheme.elevatedSurface, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(DetentTheme.hairline, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .foregroundStyle(DetentTheme.inkPrimary)
                .help("Reset this role to factory acoustics")
            }
            .padding(12)
        }
        .background(DetentTheme.recessedWell)
    }
}

private struct RoleRow: View {
    let role: SoundRole
    let patch: AcousticPatch
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                // Active hardware indicator LED bar
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(isSelected ? DetentTheme.vermilion : Color.clear)
                    .frame(width: 3, height: 28)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Text(role.displayName)
                            .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium))
                            .foregroundStyle(DetentTheme.inkPrimary)
                        Spacer(minLength: 4)
                        Text("⌘\(String(role.shortcutDigit))")
                            .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(DetentTheme.inkSecondary.opacity(0.75))
                    }
                    HStack(spacing: 6) {
                        Text(String(format: "%.0f Hz", patch.fundamentalHz))
                        Text("·")
                        Text(String(format: "%.0f ms", patch.decayMs))
                        Spacer(minLength: 2)
                        Text(patch.geometry.displayName.uppercased())
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    }
                    .font(.system(size: 10, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(isSelected ? DetentTheme.vermilion : DetentTheme.inkSecondary)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected ? DetentTheme.elevatedSurface : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(isSelected ? DetentTheme.vermilion.opacity(0.55) : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(role.displayName), \(Int(patch.fundamentalHz)) Hertz, \(Int(patch.decayMs)) milliseconds")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
