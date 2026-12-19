import CadenceCore
import SwiftUI

/// Calm 3-step fresh-install onboarding sheet in Paper & Blackboard Studio style.
/// Always skippable via Skip or Esc; never shown to upgrading users.
struct OnboardingOverlayView: View {
    @Bindable var vm: TypingViewModel
    let palette: StudioPalette
    let onFinish: () -> Void

    @State private var step: Int = 0
    private let totalSteps = 3

    var body: some View {
        ZStack {
            Color.black.opacity(palette.isDark ? 0.56 : 0.24)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack(spacing: 10) {
                    StudioCadenceMark(size: 18, color: palette.inkPrimary, accentColor: palette.amber)
                    Text("Cadence")
                        .font(.system(size: 16, design: .serif))
                        .foregroundStyle(palette.inkPrimary)

                    Text("·")
                        .foregroundStyle(palette.inkTertiary)

                    Text(String(format: "%02d / %02d", step + 1, totalSteps))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(palette.inkTertiary)

                    Spacer()

                    Button {
                        onFinish()
                    } label: {
                        Text("Skip")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(palette.inkSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
                            )
                    }
                    .buttonStyle(StudioTactileButtonStyle())
                    .keyboardShortcut(.cancelAction)
                    .help("Skip welcome setup (Esc)")
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 14)

                // Precision 3-segment drafting step bar
                HStack(spacing: 5) {
                    ForEach(0..<totalSteps, id: \.self) { idx in
                        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                            .fill(idx <= step ? palette.amber : palette.hairline)
                            .frame(height: 2.5)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 18)

                Rectangle().fill(palette.hairline).frame(height: 0.85)

                // Active Step
                Group {
                    switch step {
                    case 0: stepSurfaceChoice
                    case 1: stepSwitchAcoustics
                    default: stepRhythmAndShortcuts
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 22)
                .frame(minHeight: 274, alignment: .topLeading)
                .animation(.easeOut(duration: 0.18), value: step)

                Rectangle().fill(palette.hairline).frame(height: 0.85)

                // Footer Navigation
                HStack(spacing: 10) {
                    if step > 0 {
                        Button {
                            withAnimation(.easeOut(duration: 0.16)) { step -= 1 }
                        } label: {
                            Text("Back")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(palette.inkSecondary)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .strokeBorder(palette.hairlineStrong, lineWidth: 0.85)
                                )
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                    } else {
                        Text("Press Esc anytime to skip")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(palette.inkTertiary)
                    }

                    Spacer()

                    if step < totalSteps - 1 {
                        Button {
                            withAnimation(.easeOut(duration: 0.16)) { step += 1 }
                        } label: {
                            Text("Continue")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palette.ctaInk)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7.5)
                                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(palette.ctaFill))
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                    } else {
                        Button {
                            onFinish()
                        } label: {
                            Text("Start Typing")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palette.ctaInk)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 7.5)
                                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(palette.ctaFill))
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
            .frame(width: 540)
            .background(palette.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(palette.hairlineStrong, lineWidth: 0.9)
            )
            .shadow(color: Color.black.opacity(palette.isDark ? 0.55 : 0.18), radius: 28, y: 14)
        }
    }

    // MARK: - Step 1: Surface & Feel

    private var stepSurfaceChoice: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Choose your drafting surface.")
                    .font(.system(size: 21, design: .serif))
                    .foregroundStyle(palette.inkPrimary)
                Text("Cadence matches macOS Light & Dark automatically with adjustable frosted translucency — or switch anytime with ⌥⌘T.")
                    .font(.system(size: 12))
                    .foregroundStyle(palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                ForEach(StudioSurfaceMode.allCases) { mode in
                    let active = vm.surfaceMode == mode
                    Button {
                        vm.surfaceMode = mode
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                surfaceSwatch(for: mode)
                                Text(mode.label)
                                    .font(.system(size: 12, weight: active ? .semibold : .medium))
                                    .foregroundStyle(palette.inkPrimary)
                            }
                            Text(mode.subtitle)
                                .font(.system(size: 10))
                                .foregroundStyle(palette.inkSecondary)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(11)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(active ? palette.surfaceHover : palette.surfaceSubtle)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .strokeBorder(active ? palette.inkPrimary : palette.hairline, lineWidth: active ? 1.2 : 0.8)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            StudioDraftingSlider(
                title: "Window Translucency",
                value: $vm.translucencyLevel,
                palette: palette,
                defaultValue: 1.0,
                leadingLabel: "MATTE",
                trailingLabel: "FROSTED"
            )
        }
    }

    // MARK: - Step 2: Switch Acoustics

    private var stepSwitchAcoustics: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tune your keystroke acoustics.")
                        .font(.system(size: 21, design: .serif))
                        .foregroundStyle(palette.inkPrimary)
                    Text("Synthesized live in stereo with zero audio files. Tap any switch profile to audition.")
                        .font(.system(size: 12))
                        .foregroundStyle(palette.inkSecondary)
                }
                Spacer()
                Button {
                    vm.previewSwitchSound()
                } label: {
                    Label("Audition", systemImage: "waveform")
                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                        .foregroundStyle(palette.amber)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4.5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .strokeBorder(palette.amber.opacity(0.45), lineWidth: 0.8)
                        )
                }
                .buttonStyle(StudioTactileButtonStyle())
            }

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
                            Text(profile.title)
                                .font(.system(size: 12.5, weight: active ? .semibold : .regular))
                                .foregroundStyle(palette.inkPrimary)
                                .frame(width: 96, alignment: .leading)
                            Text(profile.subtitle)
                                .font(.system(size: 11))
                                .foregroundStyle(palette.inkSecondary)
                            Spacer()
                            if active {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10.5, weight: .bold))
                                    .foregroundStyle(palette.amber)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8.5)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .studioLedgerRow(palette: palette, isSelected: active)

                    if idx < SwitchSoundProfile.allCases.count - 1 {
                        Rectangle().fill(palette.hairline).frame(height: 0.75)
                    }
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(palette.hairline, lineWidth: 0.75)
            )
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }

    // MARK: - Step 3: Rhythm & Shortcuts

    private var stepRhythmAndShortcuts: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Built for quiet focus.")
                    .font(.system(size: 21, design: .serif))
                    .foregroundStyle(palette.inkPrimary)
                Text("Chrome fades automatically once you begin typing, and idles at strictly 0% CPU when you pause.")
                    .font(.system(size: 12))
                    .foregroundStyle(palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 0) {
                shortcutRow(key: "Tab", title: "Instant Restart", detail: "Begin a fresh word stream without leaving the home row")
                Rectangle().fill(palette.hairline).frame(height: 0.75)
                shortcutRow(key: "⌥⌫", title: "Clear Word", detail: "Erase the current word in a single keystroke")
                Rectangle().fill(palette.hairline).frame(height: 0.75)
                shortcutRow(key: "⌘K", title: "Command Palette", detail: "Jump to any mode, word bank, switch sound, or surface")
                Rectangle().fill(palette.hairline).frame(height: 0.75)
                shortcutRow(key: "⌥⌘T · ⌘\\", title: "Surface & Rail", detail: "Flip Paper / Blackboard or toggle the compact 74pt rail")
            }
            .background(palette.surfaceSubtle)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(palette.hairline, lineWidth: 0.75)
            )
        }
    }

    private func shortcutRow(key: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Text(key)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(palette.amber)
                .frame(width: 76, alignment: .leading)
            VStack(alignment: .leading, spacing: 1.5) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary)
                Text(detail)
                    .font(.system(size: 10.5))
                    .foregroundStyle(palette.inkSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9.5)
    }

    @ViewBuilder
    private func surfaceSwatch(for mode: StudioSurfaceMode) -> some View {
        switch mode {
        case .blackboard:
            Circle()
                .fill(StudioPalette.blackboard.canvas)
                .overlay(Circle().strokeBorder(palette.hairlineStrong, lineWidth: 1))
                .frame(width: 12, height: 12)
        case .paper:
            Circle()
                .fill(StudioPalette.paper.canvas)
                .overlay(Circle().strokeBorder(palette.hairlineStrong, lineWidth: 1))
                .frame(width: 12, height: 12)
        case .system:
            ZStack {
                Circle().fill(StudioPalette.paper.canvas)
                Circle()
                    .trim(from: 0, to: 0.5)
                    .fill(StudioPalette.blackboard.canvas)
                    .rotationEffect(.degrees(90))
                Circle().strokeBorder(palette.hairlineStrong, lineWidth: 1)
            }
            .frame(width: 12, height: 12)
        }
    }
}
