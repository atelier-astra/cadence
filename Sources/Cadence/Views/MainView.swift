import AppKit
import SwiftUI

struct MainView: View {
    @Bindable var vm: TypingViewModel
    @State private var showSoundPopover = false
    @State private var hoveredTheme: CadenceThemeID?
    @State private var keyMonitor: Any?

    var body: some View {
        ZStack {
            CadenceBackdropView(
                theme: vm.theme,
                isTranslucentGlass: vm.isTranslucentGlass,
                backdropOpacity: vm.backdropOpacity,
                desktopBlurEnabled: vm.desktopBlurEnabled,
                keystrokePulse: vm.keystrokePulse,
                liveWPM: vm.liveWPM
            )

            VStack(spacing: 0) {
                topNavigationBar
                    .padding(.top, 12)
                    .padding(.horizontal, 22)
                    .opacity(vm.isTypingChromeDimmed ? 0.14 : 1.0)
                    .animation(.easeInOut(duration: 0.35), value: vm.isTypingChromeDimmed)

                Spacer(minLength: 10)

                Group {
                    switch vm.selectedTab {
                    case .type:
                        if vm.phase == .finished, let result = vm.lastResult {
                            ResultsView(vm: vm, result: result)
                                .transition(.opacity.combined(with: .scale(scale: 0.985)))
                        } else {
                            TypingStageView(vm: vm)
                                .transition(.opacity)
                        }
                    case .history:
                        HistoryView(vm: vm)
                            .transition(.opacity.combined(with: .scale(scale: 0.985)))
                    case .settings:
                        SettingsView(vm: vm)
                            .transition(.opacity.combined(with: .scale(scale: 0.985)))
                    }
                }
                .padding(.horizontal, 28)
                .layoutPriority(1)
                .animation(.easeInOut(duration: 0.24), value: vm.selectedTab)
                .animation(.easeInOut(duration: 0.26), value: vm.phase)

                Spacer(minLength: 10)

                themeDock
                    .padding(.bottom, 16)
                    .padding(.horizontal, 22)
                    .opacity(vm.isTypingChromeDimmed ? 0.08 : 1.0)
                    .allowsHitTesting(!vm.isTypingChromeDimmed)
                    .animation(.easeInOut(duration: 0.35), value: vm.isTypingChromeDimmed)
            }
        }
        .onContinuousHover { phase in
            if case .active = phase {
                vm.notifyPointerMoved()
            }
        }
        .background(CadenceWindowChromeConfigurator())
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.42), value: vm.themeID)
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
            // Don't hijack keystrokes if a popover/sheet or text field is active
            if let firstResp = NSApp.keyWindow?.firstResponder, firstResp is NSTextView {
                return event
            }
            if vm.handleKeyDown(event) {
                return nil
            }
            return event
        }
    }

    // MARK: - Top Navigation Bar

    private var topNavigationBar: some View {
        HStack(spacing: 12) {
            // Atelier Astra Studio Mark + Editorial Serif Wordmark
            HStack(spacing: 9) {
                AtelierAstraMark(size: 24)

                VStack(alignment: .leading, spacing: 0.5) {
                    Text("Cadence")
                        .font(.system(size: 16, weight: .regular, design: .serif))
                        .foregroundStyle(Color.white.opacity(0.95))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    Text("BY ATELIER ASTRA")
                        .font(.system(size: 7.5, weight: .semibold, design: .rounded))
                        .tracking(1.1)
                        .foregroundStyle(Color(red: 63.0/255.0, green: 242.0/255.0, blue: 1.0).opacity(0.72))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .padding(.leading, 58)

            Spacer()

            // Center Liquid Glass 3-Tab Capsule
            HStack(spacing: 4) {
                ForEach(CadenceTab.allCases) { tab in
                    let selected = vm.selectedTab == tab
                    Button {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                            vm.selectedTab = tab
                        }
                    } label: {
                        HStack(spacing: 5.5) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 11.5, weight: .medium))
                            Text(tab.title)
                                .font(.system(size: 12, weight: selected ? .semibold : .regular))
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .foregroundStyle(selected ? Color.white : Color.white.opacity(0.48))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 6.5)
                        .background {
                            if selected {
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [vm.theme.accent.opacity(0.24), vm.theme.accent.opacity(0.08)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .liquidGlass(in: Capsule(), tint: vm.theme.accent, fillOpacity: 0.24)

            Spacer()

            // Right Minimal Orbs: Switch Acoustics Popover + Translucent Glass Toggle
            HStack(spacing: 8) {
                Button {
                    showSoundPopover.toggle()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: (vm.isSoundEnabled && vm.switchProfile != .silent) ? "speaker.wave.2.fill" : "speaker.slash")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle((vm.isSoundEnabled && vm.switchProfile != .silent) ? vm.theme.accent : Color.white.opacity(0.42))
                        Text(vm.switchProfile.title)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.76))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .padding(.horizontal, 11)
                    .frame(height: 30)
                    .liquidGlass(in: Capsule(), tint: vm.theme.accent, fillOpacity: showSoundPopover ? 0.24 : 0.14)
                }
                .buttonStyle(.plain)
                .help("Mechanical Switch Sound & Volume (⌘M)")
                .popover(isPresented: $showSoundPopover, arrowEdge: .bottom) {
                    SwitchSoundPopover(vm: vm)
                }

                Button {
                    vm.toggleTranslucentGlass()
                } label: {
                    Image(systemName: vm.isTranslucentGlass ? "square.on.square.intersection.dashed" : "square.on.square")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(vm.isTranslucentGlass ? vm.theme.accent : Color.white.opacity(0.68))
                        .frame(width: 30, height: 30)
                        .liquidGlass(
                            in: Circle(),
                            tint: vm.isTranslucentGlass ? vm.theme.accent : .white,
                            fillOpacity: vm.isTranslucentGlass ? 0.22 : 0.14
                        )
                }
                .buttonStyle(.plain)
                .help("Toggle Translucent Glass (⌘G)")
            }
        }
    }

    // MARK: - Theme Dock

    private var themeDock: some View {
        VStack(spacing: 6) {
            let shown = hoveredTheme.map { CadenceTheme.forID($0) } ?? vm.theme
            Text("\(shown.name) — \(shown.tagline)")
                .font(.system(size: 11, design: .serif))
                .italic()
                .foregroundStyle(Color.white.opacity(hoveredTheme != nil ? 0.64 : 0.40))
                .animation(.easeInOut(duration: 0.16), value: hoveredTheme)

            HStack(spacing: 3.5) {
                ForEach(CadenceTheme.all) { t in
                    let isSelected = vm.themeID == t.id
                    let isHovered = hoveredTheme == t.id
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            vm.themeID = t.id
                        }
                    } label: {
                        HStack(spacing: 5.5) {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.white.opacity(0.95), t.accent, t.secondaryAccent],
                                        center: UnitPoint(x: 0.3, y: 0.3),
                                        startRadius: 0,
                                        endRadius: 6
                                    )
                                )
                                .frame(width: 8, height: 8)
                                .shadow(color: t.accent.opacity(isSelected ? 0.95 : 0.32), radius: isSelected ? 6 : 2)

                            Text(t.name)
                                .font(.system(size: 11.5, weight: isSelected ? .medium : .regular, design: .serif))
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                                .foregroundStyle(isSelected ? Color.white : Color.white.opacity(isHovered ? 0.88 : 0.54))
                        }
                        .padding(.horizontal, 9.5)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(
                                isSelected
                                    ? t.accent.opacity(0.18)
                                    : Color.white.opacity(isHovered ? 0.08 : 0.0)
                            )
                        )
                    }
                    .buttonStyle(.plain)
                    .onHover { hovering in
                        withAnimation(.easeInOut(duration: 0.14)) {
                            hoveredTheme = hovering ? t.id : (hoveredTheme == t.id ? nil : hoveredTheme)
                        }
                    }
                }
            }
            .padding(5)
            .liquidGlass(in: Capsule(), tint: vm.theme.accent, fillOpacity: 0.26)
        }
    }
}

private struct SwitchSoundPopover: View {
    @Bindable var vm: TypingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Switch Acoustics")
                    .font(.system(size: 14.5, design: .serif))
                    .foregroundStyle(Color.white)
                Spacer()
                Button("Test") {
                    vm.previewSwitchSound()
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(vm.theme.accent)
                .buttonStyle(.plain)
            }

            VStack(spacing: 4) {
                ForEach(SwitchSoundProfile.allCases) { profile in
                    let active = vm.switchProfile == profile
                    Button {
                        vm.switchProfile = profile
                        if profile != .silent {
                            vm.isSoundEnabled = true
                            vm.previewSwitchSound()
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(profile.title)
                                    .font(.system(size: 12, weight: active ? .semibold : .regular))
                                    .foregroundStyle(active ? Color.white : Color.white.opacity(0.75))
                                Text(profile.subtitle)
                                    .font(.system(size: 10))
                                    .foregroundStyle(Color.white.opacity(0.42))
                            }
                            Spacer()
                            if active {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10.5, weight: .bold))
                                    .foregroundStyle(vm.theme.accent)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(active ? vm.theme.accent.opacity(0.18) : Color.white.opacity(0.04))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 9) {
                Button {
                    vm.isSoundEnabled.toggle()
                } label: {
                    Image(systemName: vm.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash")
                        .font(.system(size: 11.5))
                        .foregroundStyle(vm.isSoundEnabled ? vm.theme.accent : Color.white.opacity(0.45))
                }
                .buttonStyle(.plain)

                LiquidGlassScrubber(
                    value: vm.soundVolume,
                    isMuted: !vm.isSoundEnabled || vm.switchProfile == .silent,
                    accent: vm.theme.accent,
                    onChange: { v in
                        vm.soundVolume = v
                        if !vm.isSoundEnabled && v > 0.01 {
                            vm.isSoundEnabled = true
                        }
                    }
                )

                Text("\(Int(((vm.isSoundEnabled ? vm.soundVolume : 0) * 100).rounded()))%")
                    .font(.system(size: 10.5, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(Color.white.opacity(0.65))
                    .frame(width: 30, alignment: .trailing)
            }
        }
        .padding(14)
        .frame(width: 236)
        .background(vm.theme.baseTop.opacity(0.96))
        .preferredColorScheme(.dark)
    }
}

private struct CadenceWindowChromeConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                window.identifier = NSUserInterfaceItemIdentifier("cadence-main")
                window.titleVisibility = .hidden
                window.titlebarAppearsTransparent = true
                window.isMovableByWindowBackground = true
                window.backgroundColor = .clear
                window.isOpaque = false
                window.styleMask.insert(.fullSizeContentView)
                window.minSize = NSSize(width: 860, height: 600)
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}
