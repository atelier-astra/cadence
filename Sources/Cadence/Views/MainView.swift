import AppKit
import CadenceCore
import SwiftUI

struct MainView: View {
    @Bindable var vm: TypingViewModel
    @Environment(\.colorScheme) private var systemColorScheme
    @State private var showSoundPopover = false
    @State private var isHoveringSidebarToggle = false
    @State private var keyMonitor: Any?

    private var palette: StudioPalette {
        StudioPalette.resolve(vm.surfaceMode, systemScheme: systemColorScheme)
    }

    var body: some View {
        let translucent = vm.isTranslucentGlass && !vm.isCaptureMode
        let canvasOpacity = palette.canvasTintOpacity(translucencyLevel: vm.translucencyLevel, isTranslucent: translucent)

        return ZStack {
            if translucent {
                StudioVisualEffectBackdrop(material: .underWindowBackground, isDark: palette.isDark)
                    .ignoresSafeArea()
            } else {
                palette.canvas
                    .ignoresSafeArea()
            }

            // 1. Unified Paper & Matte Blackboard Split Studio Shell
            HStack(spacing: 0) {
                sidebarRail
                    .frame(width: vm.isSidebarCollapsed ? 74 : 204)
                    .clipped()
                    .opacity(vm.isTypingChromeDimmed ? 0.22 : 1.0)
                    .animation(.easeOut(duration: 0.28), value: vm.isTypingChromeDimmed)

                Rectangle()
                    .fill(palette.hairline)
                    .frame(width: 1)
                    .opacity(vm.isTypingChromeDimmed ? 0.30 : 1.0)

                ZStack {
                    if translucent {
                        palette.canvas.opacity(canvasOpacity)
                    } else {
                        palette.canvas
                    }
                    StudioGrainOverlay(isDark: palette.isDark)

                    Group {
                        if vm.isShowingSettings {
                            SettingsView(vm: vm, palette: palette)
                        } else {
                            switch vm.selectedTab {
                            case .type:
                                if vm.phase == .finished, let result = vm.lastResult {
                                    ResultsView(vm: vm, result: result, palette: palette)
                                        .transition(.opacity)
                                } else {
                                    TypingStageView(vm: vm, palette: palette)
                                        .transition(.opacity)
                                }
                            case .history:
                                HistoryView(vm: vm, palette: palette)
                                    .transition(.opacity)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .ignoresSafeArea(.container, edges: .top)
            .animation(.spring(response: 0.26, dampingFraction: 0.86), value: vm.isSidebarCollapsed)

            // 2. Tactile Paper & Blackboard Command Palette (⌘K)
            if vm.isShowingCommandPalette {
                CommandPaletteView(vm: vm, palette: palette) {
                    withAnimation(.easeOut(duration: 0.14)) {
                        vm.isShowingCommandPalette = false
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.985)))
                .zIndex(50)
            }

            // 3. Upgrade-Safe Skippable Welcome Onboarding
            if vm.isShowingOnboarding {
                OnboardingOverlayView(vm: vm, palette: palette) {
                    withAnimation(.easeOut(duration: 0.16)) {
                        vm.completeOnboarding()
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.985)))
                .zIndex(60)
            }

            // 4. Crisp Bottom Status Toast (with ⌘Z Undo for Clear History)
            if let banner = vm.statusBanner {
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        StudioCadenceMark(size: 14, color: palette.inkPrimary, accentColor: palette.amber)
                        Text(banner)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(2)

                        if vm.canUndoClearHistory {
                            Button {
                                vm.undoClearHistory()
                            } label: {
                                Label("Undo", systemImage: "arrow.uturn.backward")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(palette.ctaInk)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(RoundedRectangle(cornerRadius: 5, style: .continuous).fill(palette.ctaFill))
                            }
                            .buttonStyle(StudioTactileButtonStyle())
                            .help("Restore cleared sessions (⌘Z)")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(palette.surfaceElevated)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(palette.hairlineStrong, lineWidth: 1.0)
                            )
                    )
                    .shadow(color: Color.black.opacity(palette.isDark ? 0.42 : 0.12), radius: 14, y: 6)
                    .padding(.bottom, 22)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(30)
            }
        }
        .onContinuousHover { phase in
            if case .active = phase {
                vm.notifyPointerMoved()
            }
        }
        .background(
            CadenceWindowConfigurator(
                isDark: palette.isDark,
                canvasColor: palette.canvas,
                isTranslucent: translucent
            )
        )
        .preferredColorScheme(palette.preferredColorScheme)
        .animation(.easeInOut(duration: 0.20), value: vm.surfaceMode)
        .animation(.easeInOut(duration: 0.20), value: vm.isTranslucentGlass)
        .animation(.easeInOut(duration: 0.16), value: vm.selectedTab)
        .animation(.easeInOut(duration: 0.16), value: vm.isShowingSettings)
        .animation(.easeOut(duration: 0.14), value: vm.isShowingCommandPalette)
        .animation(.easeOut(duration: 0.16), value: vm.isShowingOnboarding)
        .animation(.easeOut(duration: 0.16), value: vm.phase)
        .onAppear {
            installKeyMonitor()
        }
        .onDisappear {
            if let monitor = keyMonitor {
                NSEvent.removeMonitor(monitor)
                keyMonitor = nil
            }
        }
    }

    private func installKeyMonitor() {
        guard keyMonitor == nil else { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if let firstResp = NSApp.keyWindow?.firstResponder, firstResp is NSTextView {
                return event
            }
            if vm.handleKeyDown(event) {
                return nil
            }
            return event
        }
    }

    // MARK: - Canonical 74pt <-> 204pt Collapsible Navigation Rail

    private var sidebarRail: some View {
        let collapsed = vm.isSidebarCollapsed
        let translucent = vm.isTranslucentGlass && !vm.isCaptureMode
        let sidebarOpacity = palette.sidebarTintOpacity(translucencyLevel: vm.translucencyLevel, isTranslucent: translucent)

        return ZStack {
            if translucent {
                StudioVisualEffectBackdrop(material: .sidebar, isDark: palette.isDark)
                palette.sidebar.opacity(sidebarOpacity)
            } else {
                palette.sidebar
            }
            StudioGrainOverlay(isDark: palette.isDark)

            VStack(alignment: .leading, spacing: 0) {
                // Brand Mark + Collapse / Expand Toggle strictly centered at x = 37pt when collapsed
                if collapsed {
                    VStack(spacing: 10) {
                        Button {
                            vm.toggleSidebar()
                        } label: {
                            StudioCadenceMark(size: 20, color: palette.inkPrimary, accentColor: palette.amber)
                                .frame(width: 28, height: 24)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help("Expand Sidebar (⌘\\)")

                        Button {
                            vm.toggleSidebar()
                        } label: {
                            Image(systemName: "sidebar.left")
                                .font(.system(size: 12.5, weight: .regular))
                                .foregroundStyle(isHoveringSidebarToggle ? palette.inkPrimary : palette.inkTertiary)
                                .frame(width: 28, height: 24)
                                .background(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(isHoveringSidebarToggle ? palette.surfaceHover : Color.clear)
                                )
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                        .onHover { isHoveringSidebarToggle = $0 }
                        .help("Expand Sidebar (⌘\\)")

                        Rectangle()
                            .fill(palette.hairline)
                            .frame(width: 24, height: 0.8)
                            .padding(.top, 2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 44)
                    .padding(.bottom, 12)
                } else {
                    HStack(spacing: 9) {
                        StudioCadenceMark(size: 20, color: palette.inkPrimary, accentColor: palette.amber)

                        Text("Cadence")
                            .font(.system(size: 18, design: .serif))
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)

                        Spacer(minLength: 4)

                        Button {
                            vm.toggleSidebar()
                        } label: {
                            Image(systemName: "sidebar.left")
                                .font(.system(size: 12.5, weight: .regular))
                                .foregroundStyle(isHoveringSidebarToggle ? palette.inkPrimary : palette.inkTertiary)
                                .frame(width: 24, height: 24)
                                .background(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(isHoveringSidebarToggle ? palette.surfaceHover : Color.clear)
                                )
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                        .onHover { isHoveringSidebarToggle = $0 }
                        .help("Collapse Sidebar (⌘\\)")
                    }
                    .padding(.top, 44)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 22)
                }

                // Primary Studio Modules
                VStack(spacing: 2) {
                    ForEach(CadenceTab.allCases) { tab in
                        sidebarNavRow(tab, collapsed: collapsed)
                    }
                }

                Spacer(minLength: 12)

                // Utility Controls: Switch Acoustics, Command Palette (⌘K), Preferences (⌘,)
                VStack(spacing: 2) {
                    Button {
                        showSoundPopover.toggle()
                    } label: {
                        HStack(spacing: 9) {
                            Image(systemName: (vm.isSoundEnabled && vm.switchProfile != .silent) ? "waveform" : "speaker.slash")
                                .font(.system(size: collapsed ? 13 : 12, weight: .regular))
                                .foregroundStyle((vm.isSoundEnabled && vm.switchProfile != .silent) ? palette.amber : palette.inkTertiary)
                                .frame(width: collapsed ? nil : 16)
                                .frame(maxWidth: collapsed ? .infinity : nil)
                            if !collapsed {
                                Text(vm.switchProfile.title)
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(palette.inkSecondary)
                                    .lineLimit(1)
                                Spacer()
                                Text(vm.isSoundEnabled && vm.switchProfile != .silent ? "\(Int((vm.soundVolume * 100).rounded()))%" : "MUTE")
                                    .font(.system(size: 9.5, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.inkTertiary)
                            }
                        }
                        .padding(.horizontal, collapsed ? 10 : 18)
                        .padding(.vertical, 6.5)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("Switch Acoustics — \(vm.switchProfile.title) (⌘M)")
                    .popover(isPresented: $showSoundPopover, arrowEdge: .trailing) {
                        SwitchSoundPopover(vm: vm, palette: palette)
                    }

                    Button {
                        withAnimation(.easeOut(duration: 0.14)) {
                            vm.isShowingCommandPalette = true
                        }
                    } label: {
                        HStack(spacing: 9) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: collapsed ? 13 : 12, weight: .regular))
                                .foregroundStyle(palette.inkTertiary)
                                .frame(width: collapsed ? nil : 16)
                                .frame(maxWidth: collapsed ? .infinity : nil)
                            if !collapsed {
                                Text("Commands")
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(palette.inkSecondary)
                                    .lineLimit(1)
                                Spacer()
                                Text("⌘K")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundStyle(palette.inkTertiary)
                            }
                        }
                        .padding(.horizontal, collapsed ? 10 : 18)
                        .padding(.vertical, 6.5)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("Command Palette (⌘K)")

                    Button {
                        withAnimation(.easeOut(duration: 0.16)) {
                            vm.isShowingSettings.toggle()
                        }
                    } label: {
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(vm.isShowingSettings ? palette.inkPrimary : Color.clear)
                                .frame(width: 2.5, height: 18)
                            HStack(spacing: 9) {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: collapsed ? 13 : 12, weight: .regular))
                                    .foregroundStyle(vm.isShowingSettings ? palette.inkPrimary : palette.inkTertiary)
                                    .frame(width: collapsed ? nil : 16)
                                    .frame(maxWidth: collapsed ? .infinity : nil)
                                if !collapsed {
                                    Text("Preferences")
                                        .font(.system(size: 11.5, weight: vm.isShowingSettings ? .semibold : .regular))
                                        .foregroundStyle(vm.isShowingSettings ? palette.inkPrimary : palette.inkSecondary)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("⌘,")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(palette.inkTertiary)
                                }
                            }
                            .padding(.leading, collapsed ? 7.5 : 15.5)
                            .padding(.trailing, collapsed ? 10 : 18)
                            .padding(.vertical, 6.5)
                        }
                        .background(vm.isShowingSettings ? palette.surfaceHover : Color.clear)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("Preferences (⌘,)")
                }
                .padding(.bottom, 12)

                Rectangle()
                    .fill(palette.hairline)
                    .frame(height: 1)
                    .padding(.horizontal, collapsed ? 12 : 16)

                // Footer Readout + 1-Click Paper / Blackboard Switcher & Audio Mute
                VStack(alignment: .leading, spacing: 10) {
                    if vm.bestOverallWPM > 0 {
                        VStack(alignment: collapsed ? .center : .leading, spacing: 4) {
                            if collapsed {
                                Text("\(Int(vm.bestOverallWPM.rounded()))")
                                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.amber)
                                    .frame(maxWidth: .infinity)
                            } else {
                                HStack(spacing: 6) {
                                    Text("BEST")
                                        .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                        .tracking(0.8)
                                        .foregroundStyle(palette.inkTertiary)
                                    Spacer()
                                    Text("\(Int(vm.bestOverallWPM.rounded())) wpm")
                                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                        .monospacedDigit()
                                        .foregroundStyle(palette.inkPrimary)
                                }
                            }
                            GeometryReader { g in
                                let frac = min(1.0, max(0.08, vm.averageAccuracy / 100.0))
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 1.5)
                                        .fill(palette.hairline)
                                    RoundedRectangle(cornerRadius: 1.5)
                                        .fill(palette.sage)
                                        .frame(width: g.size.width * CGFloat(frac))
                                }
                            }
                            .frame(height: 3.0)
                        }
                        .help("Best \(Int(vm.bestOverallWPM.rounded())) WPM · Avg \(Int(vm.averageAccuracy.rounded()))% accuracy")
                    }

                    if collapsed {
                        VStack(spacing: 6) {
                            Button {
                                vm.toggleSurfaceMode(currentlyDark: palette.isDark)
                            } label: {
                                Image(systemName: palette.isDark ? "doc.plaintext" : "moon.fill")
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(palette.inkSecondary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 26)
                                    .background(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .fill(palette.surfaceSubtle)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                    .strokeBorder(palette.hairline, lineWidth: 0.8)
                                            )
                                    )
                            }
                            .buttonStyle(StudioTactileButtonStyle())
                            .help(palette.isDark ? "Switch to Archival Paper (⌥⌘T)" : "Switch to Matte Blackboard (⌥⌘T)")

                            Button {
                                vm.isSoundEnabled.toggle()
                            } label: {
                                Image(systemName: (vm.isSoundEnabled && vm.switchProfile != .silent) ? "speaker.wave.2" : "speaker.slash")
                                    .font(.system(size: 10.5))
                                    .foregroundStyle((vm.isSoundEnabled && vm.switchProfile != .silent) ? palette.inkSecondary : palette.inkTertiary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 24)
                                    .background(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .fill(palette.surfaceSubtle)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                    .strokeBorder(palette.hairline, lineWidth: 0.8)
                                            )
                                    )
                            }
                            .buttonStyle(StudioTactileButtonStyle())
                            .help("Mute / Unmute Switch Audio (⌘M)")
                        }
                    } else {
                        HStack(spacing: 6) {
                            Button {
                                vm.toggleSurfaceMode(currentlyDark: palette.isDark)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: palette.isDark ? "doc.plaintext" : "moon.fill")
                                        .font(.system(size: 10.5))
                                    Text(palette.isDark ? "Paper" : "Blackboard")
                                        .font(.system(size: 10.5, weight: .medium))
                                        .lineLimit(1)
                                }
                                .foregroundStyle(palette.inkSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 5)
                                .background(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(palette.surfaceSubtle)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                .strokeBorder(palette.hairline, lineWidth: 0.8)
                                        )
                                )
                            }
                            .buttonStyle(StudioTactileButtonStyle())
                            .help("Switch between Matte Blackboard and Archival Drafting Paper (⌥⌘T)")

                            Button {
                                vm.isSoundEnabled.toggle()
                            } label: {
                                Image(systemName: (vm.isSoundEnabled && vm.switchProfile != .silent) ? "speaker.wave.2" : "speaker.slash")
                                    .font(.system(size: 10.5))
                                    .foregroundStyle((vm.isSoundEnabled && vm.switchProfile != .silent) ? palette.inkSecondary : palette.inkTertiary)
                                    .frame(width: 28, height: 24)
                                    .background(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .fill(palette.surfaceSubtle)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                    .strokeBorder(palette.hairline, lineWidth: 0.8)
                                            )
                                    )
                            }
                            .buttonStyle(StudioTactileButtonStyle())
                            .help("Mute / Unmute Switch Audio (⌘M)")
                        }
                    }
                }
                .padding(.horizontal, collapsed ? 12 : 16)
                .padding(.vertical, 14)
            }
        }
    }

    private func sidebarNavRow(_ tab: CadenceTab, collapsed: Bool) -> some View {
        let active = !vm.isShowingSettings && vm.selectedTab == tab
        return Button {
            withAnimation(.easeOut(duration: 0.16)) {
                vm.isShowingSettings = false
                vm.selectedTab = tab
            }
        } label: {
            HStack(spacing: 0) {
                Rectangle()
                    .fill(active ? palette.inkPrimary : Color.clear)
                    .frame(width: 2.5, height: 20)

                HStack(spacing: 10) {
                    Image(systemName: tab.icon)
                        .font(.system(size: collapsed ? 14 : 12.5, weight: active ? .semibold : .regular))
                        .foregroundStyle(active ? palette.inkPrimary : palette.inkTertiary)
                        .frame(width: collapsed ? nil : 16)
                        .frame(maxWidth: collapsed ? .infinity : nil)

                    if !collapsed {
                        Text(tab.title)
                            .font(.system(size: 12.5, weight: active ? .semibold : .regular))
                            .foregroundStyle(active ? palette.inkPrimary : palette.inkSecondary)
                            .lineLimit(1)

                        Spacer()

                        Text("⌘\(tab.shortcutDigit)")
                            .font(.system(size: 9.5, design: .monospaced))
                            .foregroundStyle(palette.inkTertiary)
                    }
                }
                .padding(.leading, collapsed ? 7.5 : 15.5)
                .padding(.trailing, collapsed ? 10 : 18)
                .padding(.vertical, 9)
            }
            .background(active ? palette.surfaceHover : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("\(tab.title) (⌘\(tab.shortcutDigit))")
    }
}

// MARK: - Paper & Blackboard Switch Acoustics Popover

private struct SwitchSoundPopover: View {
    @Bindable var vm: TypingViewModel
    let palette: StudioPalette

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Switch Acoustics")
                    .font(.system(size: 15, design: .serif))
                    .foregroundStyle(palette.inkPrimary)
                Spacer()
                Button {
                    vm.previewSwitchSound()
                } label: {
                    Text("Test Key")
                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.amber)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3.5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .strokeBorder(palette.amber.opacity(0.45), lineWidth: 0.75)
                        )
                }
                .buttonStyle(StudioTactileButtonStyle())
            }

            Rectangle().fill(palette.hairline).frame(height: 0.75)

            VStack(spacing: 0) {
                ForEach(Array(SwitchSoundProfile.allCases.enumerated()), id: \.element.id) { idx, profile in
                    let active = vm.switchProfile == profile
                    Button {
                        vm.switchProfile = profile
                        if profile != .silent {
                            vm.isSoundEnabled = true
                            vm.previewSwitchSound()
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 1.5) {
                                Text(profile.title)
                                    .font(.system(size: 12, weight: active ? .semibold : .regular))
                                    .foregroundStyle(active ? palette.inkPrimary : palette.inkSecondary)
                                Text(profile.subtitle)
                                    .font(.system(size: 10))
                                    .foregroundStyle(palette.inkTertiary)
                            }
                            Spacer()
                            if active {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(palette.amber)
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 7)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .studioLedgerRow(palette: palette, isSelected: active)

                    if idx < SwitchSoundProfile.allCases.count - 1 {
                        Rectangle().fill(palette.hairline).frame(height: 0.75)
                    }
                }
            }

            StudioDraftingSlider(
                title: "Keystroke Volume",
                value: Binding(
                    get: { vm.isSoundEnabled && vm.switchProfile != .silent ? vm.soundVolume : 0.0 },
                    set: { next in
                        vm.soundVolume = next
                        if next > 0.01 && !vm.isSoundEnabled {
                            vm.isSoundEnabled = true
                        }
                    }
                ),
                palette: palette,
                defaultValue: 0.74,
                leadingLabel: "QUIET",
                trailingLabel: "FULL",
                compact: true
            )
        }
        .padding(14)
        .frame(width: 256)
        .background(palette.surfaceElevated)
        .preferredColorScheme(palette.preferredColorScheme)
    }
}

// MARK: - Window Chrome Configurator

private struct CadenceWindowConfigurator: NSViewRepresentable {
    let isDark: Bool
    let canvasColor: Color
    let isTranslucent: Bool

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            apply(to: view.window)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            apply(to: nsView.window)
        }
    }

    @MainActor
    private func apply(to window: NSWindow?) {
        guard let window else { return }
        window.identifier = NSUserInterfaceItemIdentifier("cadence-main")
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        window.isOpaque = !isTranslucent
        window.backgroundColor = isTranslucent ? .clear : NSColor(canvasColor)
        window.minSize = NSSize(width: 960, height: 640)
        window.invalidateShadow()
    }
}
