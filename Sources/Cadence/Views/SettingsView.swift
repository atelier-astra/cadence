import SwiftUI

struct SettingsView: View {
    @Bindable var vm: TypingViewModel

    private var shownOpacityPercent: Int {
        Int(((vm.isTranslucentGlass ? vm.backdropOpacity : 1.0) * 100).rounded())
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Studio Preferences")
                        .font(.system(size: 21, design: .serif))
                        .foregroundStyle(Color.white)
                    Text("Tune mechanical switch acoustics, caret motion, and Liquid Glass translucency")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Color.white.opacity(0.48))
                }
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        vm.selectedTab = .type
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Back to Typing")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(Color.white.opacity(0.92))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6.5)
                    .liquidGlass(in: Capsule(), tint: vm.theme.accent, fillOpacity: 0.20)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 4)

            HStack(alignment: .top, spacing: 16) {
                // LEFT COLUMN: Acoustics & Caret
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Acoustics & Caret")
                            .font(.system(size: 15.5, design: .serif))
                            .foregroundStyle(Color.white)
                        Spacer()
                        Button {
                            vm.previewSwitchSound()
                        } label: {
                            Label("Test Key", systemImage: "waveform")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(vm.theme.accent)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4.5)
                                .liquidGlass(in: Capsule(), tint: vm.theme.accent, fillOpacity: 0.16)
                        }
                        .buttonStyle(.plain)
                    }

                    // Switch Profile Selector
                    HStack(spacing: 5) {
                        ForEach(SwitchSoundProfile.allCases) { profile in
                            let active = vm.switchProfile == profile
                            Button {
                                vm.switchProfile = profile
                                if profile != .silent {
                                    vm.isSoundEnabled = true
                                    vm.previewSwitchSound()
                                }
                            } label: {
                                Text(profile.title)
                                    .font(.system(size: 10.5, weight: active ? .semibold : .regular))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .foregroundStyle(active ? Color.white : Color.white.opacity(0.54))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 9.5, style: .continuous)
                                            .fill(active ? vm.theme.accent.opacity(0.22) : Color.white.opacity(0.05))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 9.5, style: .continuous)
                                                    .strokeBorder(active ? vm.theme.accent.opacity(0.55) : Color.white.opacity(0.08), lineWidth: 0.8)
                                            )
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Switch Volume
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text("Keystroke Volume")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.76))
                            Spacer()
                            Text("\(Int((vm.soundVolume * 100).rounded()))%")
                                .font(.system(size: 11, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(vm.theme.accent)
                        }
                        Slider(value: $vm.soundVolume, in: 0...1)
                            .tint(vm.theme.accent)
                    }

                    Divider().overlay(Color.white.opacity(0.08))

                    // Caret Style & Font Size
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Caret Style")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.74))
                            HStack(spacing: 5) {
                                ForEach(CaretStyle.allCases) { style in
                                    pillChip(style.title, active: vm.caretStyle == style) {
                                        vm.caretStyle = style
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text("Type Scale")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.74))
                            HStack(spacing: 5) {
                                ForEach(FontScalePreset.allCases) { scale in
                                    pillChip(scale.title, active: vm.fontScale == scale) {
                                        vm.fontScale = scale
                                    }
                                }
                            }
                        }
                    }

                    settingToggleRow(
                        title: "Smooth Gliding Caret",
                        subtitle: "Spring-interpolated caret movement",
                        isOn: $vm.smoothCaret
                    )

                    settingToggleRow(
                        title: "Show Live WPM & Accuracy",
                        subtitle: nil,
                        isOn: $vm.showLiveWPM
                    )

                    Divider().overlay(Color.white.opacity(0.08))

                    // Ghost Pace Caret Controls
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Ghost Pace Caret")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.90))
                            Spacer()
                            if vm.paceCaretMode != .off {
                                Text("\(vm.paceTargetWPM) wpm target")
                                    .font(.system(size: 10.5, weight: .medium))
                                    .monospacedDigit()
                                    .foregroundStyle(vm.theme.secondaryAccent)
                            }
                        }

                        HStack(spacing: 5) {
                            ForEach(PaceCaretMode.allCases) { pMode in
                                pillChip(pMode.title, active: vm.paceCaretMode == pMode) {
                                    vm.paceCaretMode = pMode
                                }
                            }
                        }

                        if vm.paceCaretMode != .off {
                            Slider(
                                value: Binding(
                                    get: { Double(vm.paceTargetWPM) },
                                    set: { vm.paceTargetWPM = Int(($0 / 5.0).rounded() * 5.0) }
                                ),
                                in: 30...180
                            )
                            .tint(vm.theme.secondaryAccent)
                        }
                    }

                    Spacer(minLength: 0)
                }
                .padding(18)
                .frame(maxWidth: .infinity, minHeight: 412, maxHeight: 412, alignment: .topLeading)
                .liquidGlass(in: RoundedRectangle(cornerRadius: 24, style: .continuous), tint: vm.theme.accent)

                // RIGHT COLUMN: Glass & Discipline
                VStack(alignment: .leading, spacing: 12) {
                    Text("Glass & Behavior")
                        .font(.system(size: 15.5, design: .serif))
                        .foregroundStyle(Color.white)

                    HStack(spacing: 6) {
                        opacityPresetChip("Crystal", opacity: 0.16, blur: false)
                        opacityPresetChip("Frosted", opacity: 0.40, blur: true)
                        opacityPresetChip("Smoked", opacity: 0.68, blur: true)
                        opacityPresetChip("Deep", opacity: 1.0, blur: true)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text("Backdrop Opacity")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.76))
                            Spacer()
                            Text("\(shownOpacityPercent)%")
                                .font(.system(size: 11, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(vm.theme.accent)
                        }
                        Slider(
                            value: Binding(
                                get: { vm.isTranslucentGlass ? vm.backdropOpacity : 1.0 },
                                set: { vm.setBackdropOpacity($0) }
                            ),
                            in: 0.08...1.0
                        )
                        .tint(vm.theme.accent)
                    }

                    Divider().overlay(Color.white.opacity(0.08))

                    settingToggleRow(
                        title: "Frosted Desktop Blur",
                        subtitle: "Off = pure see-through glass HUD",
                        isOn: $vm.desktopBlurEnabled
                    )

                    settingToggleRow(
                        title: "Blind Mode",
                        subtitle: "Hide red error highlights until test finishes",
                        isOn: $vm.blindMode
                    )

                    settingToggleRow(
                        title: "Stop on Error",
                        subtitle: "Require the exact letter before advancing",
                        isOn: $vm.stopOnError
                    )

                    settingToggleRow(
                        title: "Capital Letters",
                        subtitle: "Off = lowercase only in quotes, punct & code",
                        isOn: $vm.allowCapitals
                    )

                    Spacer(minLength: 0)

                    HStack(spacing: 8) {
                        Button {
                            vm.revealDataFolderInFinder()
                        } label: {
                            Label("Data Folder", systemImage: "folder")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.80))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5.5)
                                .liquidGlass(in: Capsule(), tint: .white, fillOpacity: 0.12)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Text("Cadence 1.0 · Offline DSP")
                            .font(.system(size: 11, design: .serif))
                            .italic()
                            .foregroundStyle(Color.white.opacity(0.40))
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, minHeight: 412, maxHeight: 412, alignment: .topLeading)
                .liquidGlass(in: RoundedRectangle(cornerRadius: 24, style: .continuous), tint: vm.theme.secondaryAccent)
            }
        }
        .frame(maxWidth: 850)
    }

    private func pillChip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10.5, weight: active ? .semibold : .regular))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(active ? Color.white : Color.white.opacity(0.54))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5.5)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(active ? vm.theme.accent.opacity(0.22) : Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(active ? vm.theme.accent.opacity(0.55) : Color.white.opacity(0.08), lineWidth: 0.75)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private func opacityPresetChip(_ title: String, opacity: Double, blur: Bool) -> some View {
        let current = vm.isTranslucentGlass ? vm.backdropOpacity : 1.0
        let active = abs(current - opacity) < 0.06 && (opacity >= 0.99 || vm.desktopBlurEnabled == blur)
        return pillChip(title, active: active) {
            vm.applyOpacityPreset(opacity: opacity, blur: blur)
        }
    }

    private func settingToggleRow(title: String, subtitle: String?, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.90))
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(Color.white.opacity(0.45))
                }
            }
            Spacer(minLength: 8)
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(vm.theme.accent)
        }
    }
}
