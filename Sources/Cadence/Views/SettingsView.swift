import CadenceCore
import SwiftUI

struct SettingsView: View {
    @Bindable var vm: TypingViewModel
    let palette: StudioPalette

    private let shortcuts: [(String, String)] = [
        ("Tab", "Instant restart"),
        ("⌥⌫", "Clear current word"),
        ("⌘R", "Restart test"),
        ("⇧⌘R", "Repeat exact words"),
        ("⌘K", "Command Palette"),
        ("⌥⌘T", "Flip Paper / Blackboard"),
        ("⌘\\", "Collapse / expand rail"),
        ("⌘G", "Toggle frosted surface"),
        ("⌘M", "Mute / unmute switch audio"),
        ("⌘,", "Open / close Preferences"),
        ("⌘Z", "Undo clear history")
    ]

    var body: some View {
        HStack(spacing: 0) {
            // Left Scrollable Preferences Pane
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("STUDIO CALIBRATION")
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .tracking(1.3)
                                .foregroundStyle(palette.inkTertiary)
                            Text("Preferences")
                                .font(.system(size: 26, design: .serif))
                                .foregroundStyle(palette.inkPrimary)
                        }

                        Spacer()

                        Button {
                            withAnimation(.easeOut(duration: 0.16)) {
                                vm.isShowingSettings = false
                            }
                        } label: {
                            Text("Done")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palette.ctaInk)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(palette.ctaFill))
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                        .keyboardShortcut(.cancelAction)
                    }

                    Rectangle().fill(palette.hairline).frame(height: 0.85)

                    // 1. Studio Surface (Match macOS / Blackboard / Paper + Frosted Slider + Motion)
                    VStack(alignment: .leading, spacing: 10) {
                        sectionEyebrow("STUDIO SURFACE")

                        HStack(spacing: 10) {
                            ForEach(StudioSurfaceMode.allCases) { mode in
                                let active = vm.surfaceMode == mode
                                Button {
                                    vm.surfaceMode = mode
                                } label: {
                                    VStack(alignment: .leading, spacing: 5) {
                                        HStack(spacing: 6) {
                                            surfaceSwatch(for: mode)
                                            Text(mode.label)
                                                .font(.system(size: 12, weight: active ? .semibold : .medium))
                                                .foregroundStyle(palette.inkPrimary)
                                        }
                                        Text(mode.subtitle)
                                            .font(.system(size: 10))
                                            .foregroundStyle(palette.inkSecondary)
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(11)
                                    .background(
                                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                                            .fill(active ? palette.surfaceElevated : palette.surfaceSubtle)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                                    .strokeBorder(active ? palette.inkPrimary : palette.hairline, lineWidth: active ? 1.2 : 0.8)
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        prefToggle(
                            title: "Translucent Window Surface",
                            subtitle: "Frosted behind-window blur that lets your desktop softly show through Paper or Blackboard (⌘G)",
                            isOn: $vm.isTranslucentGlass
                        )
                        .padding(.top, 4)

                        StudioDraftingSlider(
                            title: "Translucency Intensity",
                            value: Binding(
                                get: { vm.isTranslucentGlass ? vm.translucencyLevel : 0.0 },
                                set: { next in
                                    vm.translucencyLevel = next
                                    if next > 0.01 && !vm.isTranslucentGlass {
                                        vm.isTranslucentGlass = true
                                    }
                                }
                            ),
                            palette: palette,
                            defaultValue: 1.0,
                            leadingLabel: "MATTE",
                            trailingLabel: "FROSTED"
                        )
                        .opacity(vm.isTranslucentGlass ? 1.0 : 0.55)

                        prefToggle(
                            title: "Subtle Studio Motion",
                            subtitle: "Spring caret glide, rolling numerals & active border beams — strictly 0% idle CPU",
                            isOn: $vm.subtleMotionEnabled
                        )
                    }

                    Rectangle().fill(palette.hairline).frame(height: 0.85)

                    // 2. Switch Acoustics
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            sectionEyebrow("SWITCH ACOUSTICS")
                            Spacer()
                            Button {
                                vm.previewSwitchSound()
                            } label: {
                                Label("Test Key", systemImage: "waveform")
                                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(palette.amber)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .strokeBorder(palette.amber.opacity(0.45), lineWidth: 0.8)
                                    )
                            }
                            .buttonStyle(StudioTactileButtonStyle())
                        }

                        StudioSegmentedControl(
                            items: SwitchSoundProfile.allCases,
                            selection: Binding(
                                get: { vm.switchProfile },
                                set: { next in
                                    vm.switchProfile = next
                                    if next != .silent {
                                        vm.isSoundEnabled = true
                                        vm.previewSwitchSound()
                                    }
                                }
                            ),
                            title: { $0.title },
                            palette: palette
                        )

                        Text(vm.switchProfile.subtitle)
                            .font(.system(size: 10.5, design: .serif))
                            .italic()
                            .foregroundStyle(palette.inkSecondary)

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
                            trailingLabel: "FULL"
                        )
                    }

                    Rectangle().fill(palette.hairline).frame(height: 0.85)

                    // 3. Caret, Typography & Ghost Pace
                    VStack(alignment: .leading, spacing: 12) {
                        sectionEyebrow("CARET & TYPOGRAPHY")

                        HStack(spacing: 18) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Caret Style")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundStyle(palette.inkSecondary)
                                StudioSegmentedControl(
                                    items: CaretStyle.allCases,
                                    selection: $vm.caretStyle,
                                    title: { $0.title },
                                    palette: palette,
                                    compact: true
                                )
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Type Scale")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundStyle(palette.inkSecondary)
                                StudioSegmentedControl(
                                    items: FontScalePreset.allCases,
                                    selection: $vm.fontScale,
                                    title: { $0.title },
                                    palette: palette,
                                    compact: true
                                )
                            }
                        }

                        prefToggle(
                            title: "Smooth Gliding Caret",
                            subtitle: "Spring-interpolated caret movement between glyphs",
                            isOn: $vm.smoothCaret
                        )

                        prefToggle(
                            title: "Show Live WPM & Accuracy",
                            subtitle: "Display rolling speed and accuracy while typing",
                            isOn: $vm.showLiveWPM
                        )
                    }

                    Rectangle().fill(palette.hairline).frame(height: 0.85)

                    // 4. Ghost Pace Caret
                    VStack(alignment: .leading, spacing: 10) {
                        sectionEyebrow("GHOST PACE CARET")

                        StudioSegmentedControl(
                            items: PaceCaretMode.allCases,
                            selection: $vm.paceCaretMode,
                            title: { $0.title },
                            palette: palette
                        )

                        if vm.paceCaretMode != .off {
                            StudioDraftingSlider(
                                title: "Target Pace",
                                value: Binding(
                                    get: { Double(vm.paceTargetWPM) },
                                    set: { vm.paceTargetWPM = Int($0.rounded()) }
                                ),
                                palette: palette,
                                range: 30.0...180.0,
                                stepCount: 30,
                                defaultValue: 80.0,
                                leadingLabel: "30 WPM",
                                trailingLabel: "180 WPM",
                                valueFormatter: { "\(Int($0.rounded())) wpm" }
                            )
                        }
                    }

                    Rectangle().fill(palette.hairline).frame(height: 0.85)

                    // 5. Typing Discipline
                    VStack(alignment: .leading, spacing: 12) {
                        sectionEyebrow("TYPING DISCIPLINE")

                        prefToggle(
                            title: "Blind Mode",
                            subtitle: "Hide terracotta error highlights until the session finishes",
                            isOn: $vm.blindMode
                        )
                        prefToggle(
                            title: "Stop on Error",
                            subtitle: "Require the exact letter before advancing the caret",
                            isOn: $vm.stopOnError
                        )
                        prefToggle(
                            title: "Capital Letters",
                            subtitle: "Off = lowercase only across quotes, punctuation & code",
                            isOn: $vm.allowCapitals
                        )
                    }

                    Rectangle().fill(palette.hairline).frame(height: 0.85)

                    // 6. Welcome Setup Replay
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Welcome Setup")
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundStyle(palette.inkPrimary)
                            Text("Revisit surface choice, switch acoustics audition, and shortcuts")
                                .font(.system(size: 10.5))
                                .foregroundStyle(palette.inkSecondary)
                        }
                        Spacer()
                        Button {
                            withAnimation(.easeOut(duration: 0.16)) {
                                vm.replayOnboarding()
                            }
                        } label: {
                            Text("Replay…")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(palette.inkPrimary)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .strokeBorder(palette.hairlineStrong, lineWidth: 0.85)
                                )
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 42)
                .padding(.bottom, 28)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Rectangle().fill(palette.hairline).frame(width: 1)

            // Right Quiet Reference Column: Keyboard Shortcuts & Studio Data
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("REFERENCE")
                        .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(palette.inkTertiary)
                    Text("Shortcuts")
                        .font(.system(size: 18, design: .serif))
                        .foregroundStyle(palette.inkPrimary)
                }

                Rectangle().fill(palette.hairline).frame(height: 0.85)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(shortcuts, id: \.0) { key, desc in
                            HStack(spacing: 10) {
                                Text(desc)
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(palette.inkSecondary)
                                Spacer()
                                Text(key)
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(palette.inkPrimary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2.5)
                                    .background(
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(palette.surfaceSubtle)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                    .strokeBorder(palette.hairline, lineWidth: 0.75)
                                            )
                                    )
                            }
                            .padding(.vertical, 7.5)

                            Rectangle().fill(palette.hairline).frame(height: 0.75)
                        }
                    }
                }

                Spacer(minLength: 8)

                Rectangle().fill(palette.hairline).frame(height: 0.85)

                VStack(alignment: .leading, spacing: 10) {
                    Button {
                        vm.revealDataFolderInFinder()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "folder")
                                .font(.system(size: 11))
                            Text("Open Data Folder")
                                .font(.system(size: 11.5, weight: .medium))
                        }
                        .foregroundStyle(palette.inkPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(palette.surfaceSubtle)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
                                )
                        )
                    }
                    .buttonStyle(StudioTactileButtonStyle())

                    HStack(spacing: 8) {
                        StudioCadenceMark(size: 16, color: palette.inkPrimary, accentColor: palette.amber)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Cadence 2.0.0")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(palette.inkPrimary)
                            Text("Atelier Astra · Calm things, carefully made.")
                                .font(.system(size: 9.5, design: .serif))
                                .italic()
                                .foregroundStyle(palette.inkTertiary)
                        }
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 42)
            .padding(.bottom, 26)
            .frame(width: 276)
            .frame(maxHeight: .infinity)
        }
    }

    private func sectionEyebrow(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 9, weight: .semibold, design: .monospaced))
            .tracking(1.2)
            .foregroundStyle(palette.inkTertiary)
    }

    @ViewBuilder
    private func surfaceSwatch(for mode: StudioSurfaceMode) -> some View {
        switch mode {
        case .blackboard:
            Circle()
                .fill(StudioPalette.blackboard.canvas)
                .overlay(Circle().strokeBorder(palette.hairlineStrong, lineWidth: 1))
                .frame(width: 13, height: 13)
        case .paper:
            Circle()
                .fill(StudioPalette.paper.canvas)
                .overlay(Circle().strokeBorder(palette.hairlineStrong, lineWidth: 1))
                .frame(width: 13, height: 13)
        case .system:
            ZStack {
                Circle().fill(StudioPalette.paper.canvas)
                Circle()
                    .trim(from: 0, to: 0.5)
                    .fill(StudioPalette.blackboard.canvas)
                    .rotationEffect(.degrees(90))
                Circle().strokeBorder(palette.hairlineStrong, lineWidth: 1)
            }
            .frame(width: 13, height: 13)
        }
    }

    private func prefToggle(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(palette.inkPrimary)
                Text(subtitle)
                    .font(.system(size: 10.5))
                    .foregroundStyle(palette.inkSecondary)
            }
            Spacer(minLength: 12)
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(palette.sage)
        }
    }
}
