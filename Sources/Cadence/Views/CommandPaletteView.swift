import CadenceCore
import SwiftUI

/// Keyboard-driven Command Palette (`⌘K`) in tactile Paper & Blackboard style.
struct CommandPaletteView: View {
    let vm: TypingViewModel
    let palette: StudioPalette
    let onDismiss: () -> Void

    @State private var query: String = ""
    @State private var selectedIndex: Int = 0
    @FocusState private var isQueryFocused: Bool

    private struct PaletteCommand: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let icon: String
        let category: String
        let shortcut: String?
        let action: @MainActor () -> Void
    }

    private var allCommands: [PaletteCommand] {
        var cmds: [PaletteCommand] = [
            PaletteCommand(id: "nav-type", title: "Go to Typing Stage", subtitle: "Borderless drafting canvas", icon: "keyboard", category: "Navigate", shortcut: "⌘1") {
                vm.isShowingSettings = false; vm.selectedTab = .type
            },
            PaletteCommand(id: "nav-history", title: "Go to History & Personal Bests", subtitle: "Session archive, PB matrix & trend sparkline", icon: "chart.xyaxis.line", category: "Navigate", shortcut: "⌘2") {
                vm.isShowingSettings = false; vm.selectedTab = .history
            },
            PaletteCommand(id: "nav-prefs", title: "Open Preferences", subtitle: "Surface, switch acoustics, caret & pace settings", icon: "slider.horizontal.3", category: "Navigate", shortcut: "⌘,") {
                vm.isShowingSettings = true
            },
            PaletteCommand(id: "act-restart", title: "Restart Test", subtitle: "Generate fresh words immediately", icon: "arrow.counterclockwise", category: "Typing", shortcut: "Tab") {
                vm.isShowingSettings = false; vm.selectedTab = .type; vm.restartTest()
            },
            PaletteCommand(id: "act-repeat", title: "Repeat Same Words", subtitle: "Retry the exact same prompt", icon: "repeat", category: "Typing", shortcut: "⇧⌘R") {
                vm.isShowingSettings = false; vm.selectedTab = .type; vm.repeatSameTest()
            },
            PaletteCommand(id: "act-pace", title: "Cycle Ghost Pace Caret", subtitle: "Currently: \(vm.paceLabel)", icon: "gauge.with.needle", category: "Typing", shortcut: nil) {
                vm.cyclePaceCaretMode()
            }
        ]

        if vm.canUndoClearHistory {
            cmds.insert(
                PaletteCommand(id: "act-undo", title: "Undo Clear History", subtitle: "Restore recently cleared typing sessions", icon: "arrow.uturn.backward", category: "History", shortcut: "⌘Z") {
                    vm.undoClearHistory()
                },
                at: 0
            )
        }

        for testMode in TestMode.allCases {
            cmds.append(
                PaletteCommand(id: "mode-\(testMode.rawValue)", title: "Mode: \(testMode.title)", subtitle: "Switch typing test mode to \(testMode.title)", icon: testMode.icon, category: "Mode", shortcut: nil) {
                    vm.isShowingSettings = false; vm.selectedTab = .type; vm.mode = testMode
                }
            )
        }

        for bank in WordSet.allCases {
            cmds.append(
                PaletteCommand(id: "bank-\(bank.rawValue)", title: "Word Bank: \(bank.title)", subtitle: "Switch vocabulary set to \(bank.title)", icon: bank == .code ? "chevron.left.forwardslash.chevron.right" : "text.book.closed", category: "Word Bank", shortcut: nil) {
                    vm.isShowingSettings = false; vm.selectedTab = .type; vm.wordSet = bank
                }
            )
        }

        for profile in SwitchSoundProfile.allCases {
            cmds.append(
                PaletteCommand(id: "sound-\(profile.rawValue)", title: "Switch Sound: \(profile.title)", subtitle: profile.subtitle, icon: profile == .silent ? "speaker.slash" : "waveform", category: "Acoustics", shortcut: nil) {
                    vm.switchProfile = profile
                    if profile != .silent {
                        vm.isSoundEnabled = true
                        vm.previewSwitchSound()
                    }
                }
            )
        }

        for mode in StudioSurfaceMode.allCases {
            cmds.append(
                PaletteCommand(id: "surface-\(mode.rawValue)", title: "Surface: \(mode.label)", subtitle: mode.subtitle, icon: mode.icon, category: "Surface", shortcut: mode == .blackboard || mode == .paper ? "⌥⌘T" : nil) {
                    vm.surfaceMode = mode
                }
            )
        }

        cmds.append(contentsOf: [
            PaletteCommand(id: "surface-frosted", title: vm.isTranslucentGlass ? "Disable Frosted Surface" : "Enable Frosted Surface", subtitle: "Toggle behind-window wallpaper translucency", icon: "rectangle.on.rectangle.angled", category: "Surface", shortcut: "⌘G") {
                vm.toggleTranslucentGlass()
            },
            PaletteCommand(id: "chrome-sidebar", title: vm.isSidebarCollapsed ? "Expand Sidebar Rail" : "Collapse Sidebar Rail", subtitle: "Switch between 74pt icon rail and 204pt full sidebar", icon: "sidebar.left", category: "Studio", shortcut: "⌘\\") {
                vm.toggleSidebar()
            },
            PaletteCommand(id: "chrome-motion", title: vm.subtleMotionEnabled ? "Disable Subtle Motion" : "Enable Subtle Motion", subtitle: "Toggle spring caret glide, rolling numerals & beams", icon: "sparkles", category: "Studio", shortcut: nil) {
                vm.subtleMotionEnabled.toggle()
            },
            PaletteCommand(id: "chrome-onboarding", title: "Replay Welcome Setup", subtitle: "Revisit surface picker, acoustics audition & shortcuts", icon: "hand.wave", category: "Studio", shortcut: nil) {
                vm.replayOnboarding()
            }
        ])

        return cmds
    }

    private var filteredCommands: [PaletteCommand] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return allCommands }
        let needles = trimmed.lowercased().split(separator: " ")
        return allCommands.filter { cmd in
            let haystack = "\(cmd.title) \(cmd.subtitle) \(cmd.category)".lowercased()
            return needles.allSatisfy { haystack.contains($0) }
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.opacity(palette.isDark ? 0.50 : 0.20)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 0) {
                // Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(palette.inkTertiary)

                    TextField("Search commands, modes, acoustics, surfaces…", text: $query)
                        .textFieldStyle(.plain)
                        .focusEffectDisabled()
                        .font(.system(size: 13.5))
                        .foregroundStyle(palette.inkPrimary)
                        .focused($isQueryFocused)
                        .onSubmit {
                            executeSelected()
                        }

                    Text("ESC")
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.inkTertiary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .strokeBorder(palette.hairline, lineWidth: 0.75)
                        )
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)

                Rectangle().fill(palette.hairline).frame(height: 0.85)

                if filteredCommands.isEmpty {
                    Text("No matching commands for \"\(query)\"")
                        .font(.system(size: 12.5, design: .serif))
                        .italic()
                        .foregroundStyle(palette.inkTertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                } else {
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 0) {
                                ForEach(Array(filteredCommands.enumerated()), id: \.element.id) { idx, cmd in
                                    let isSelected = idx == selectedIndex
                                    Button {
                                        execute(cmd)
                                    } label: {
                                        HStack(spacing: 12) {
                                            Image(systemName: cmd.icon)
                                                .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                                                .foregroundStyle(isSelected ? palette.amber : palette.inkTertiary)
                                                .frame(width: 18)

                                            VStack(alignment: .leading, spacing: 1.5) {
                                                Text(cmd.title)
                                                    .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium))
                                                    .foregroundStyle(palette.inkPrimary)
                                                Text(cmd.subtitle)
                                                    .font(.system(size: 10.5))
                                                    .foregroundStyle(palette.inkSecondary)
                                                    .lineLimit(1)
                                            }

                                            Spacer()

                                            Text(cmd.category.uppercased())
                                                .font(.system(size: 8, weight: .semibold, design: .monospaced))
                                                .tracking(0.6)
                                                .foregroundStyle(palette.inkTertiary)

                                            if let shortcut = cmd.shortcut {
                                                Text(shortcut)
                                                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                                    .foregroundStyle(palette.inkSecondary)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(
                                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                            .fill(palette.surfaceSubtle)
                                                            .overlay(
                                                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                                    .strokeBorder(palette.hairline, lineWidth: 0.75)
                                                            )
                                                    )
                                            }
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 9)
                                        .background(isSelected ? palette.surfaceHover : Color.clear)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .id(cmd.id)
                                    .onHover { hovering in
                                        if hovering { selectedIndex = idx }
                                    }

                                    if idx < filteredCommands.count - 1 {
                                        Rectangle().fill(palette.hairline).frame(height: 0.65)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 330)
                        .onChange(of: selectedIndex) { _, next in
                            if filteredCommands.indices.contains(next) {
                                proxy.scrollTo(filteredCommands[next].id, anchor: .center)
                            }
                        }
                    }
                }
            }
            .frame(width: 540)
            .background(palette.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(palette.hairlineStrong, lineWidth: 0.9)
            )
            .studioBorderBeam(
                active: true,
                enabled: vm.subtleMotionEnabled,
                cornerRadius: 10,
                tint: palette.amber,
                secondaryTint: palette.sage,
                lineWidth: 1.25,
                duration: 2.8
            )
            .shadow(color: Color.black.opacity(palette.isDark ? 0.50 : 0.16), radius: 26, y: 12)
            .padding(.top, 88)
        }
        .onAppear {
            selectedIndex = 0
            isQueryFocused = true
        }
        .onChange(of: query) { _, _ in
            selectedIndex = 0
        }
        .onKeyPress(.upArrow) {
            guard !filteredCommands.isEmpty else { return .ignored }
            selectedIndex = (selectedIndex - 1 + filteredCommands.count) % filteredCommands.count
            return .handled
        }
        .onKeyPress(.downArrow) {
            guard !filteredCommands.isEmpty else { return .ignored }
            selectedIndex = (selectedIndex + 1) % filteredCommands.count
            return .handled
        }
        .onKeyPress(.escape) {
            onDismiss()
            return .handled
        }
    }

    private func executeSelected() {
        guard filteredCommands.indices.contains(selectedIndex) else { return }
        execute(filteredCommands[selectedIndex])
    }

    private func execute(_ cmd: PaletteCommand) {
        onDismiss()
        cmd.action()
    }
}
