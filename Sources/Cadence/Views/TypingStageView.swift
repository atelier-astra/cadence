import AppKit
import SwiftUI

struct TypingStageView: View {
    @Bindable var vm: TypingViewModel
    @State private var caretPulseOn = true

    private struct LaidOutWord: Identifiable {
        let id: Int
        let text: String
        let lineIndex: Int
        let xOrigin: CGFloat
    }

    private struct CaretPos: Equatable {
        let x: CGFloat
        let y: CGFloat
        let lineIndex: Int
    }

    private var monoFont: Font {
        .system(size: vm.fontScale.pointSize, weight: .regular, design: .monospaced)
    }

    private var charWidth: CGFloat {
        let nsFont = NSFont.monospacedSystemFont(ofSize: vm.fontScale.pointSize, weight: .regular)
        return ("M" as NSString).size(withAttributes: [.font: nsFont]).width
    }

    var body: some View {
        VStack(spacing: 0) {
            // Monkeytype-inspired Floating Liquid Glass Config Bar
            configBar
                .opacity(vm.isTypingChromeDimmed ? 0.08 : 1.0)
                .allowsHitTesting(!vm.isTypingChromeDimmed)
                .animation(.easeInOut(duration: 0.35), value: vm.isTypingChromeDimmed)

            Spacer(minLength: 26)

            // Sculptural Liquid Glass Typing Deck
            VStack(alignment: .leading, spacing: 14) {
                // Top Live Progress Filament + Telemetry Strip
                VStack(alignment: .leading, spacing: 10) {
                    progressFilament
                    telemetryHeader
                }

                if vm.mode == .zen {
                    zenTypingCanvas
                } else {
                    wordStreamCanvas
                }

                // Bottom Stage Footer: Quote author / Practice indicator + Instant Restart Orb
                HStack(spacing: 12) {
                    if let author = vm.currentQuoteAuthor {
                        Text("— \(author)")
                            .font(.system(size: 12.5, design: .serif))
                            .italic()
                            .foregroundStyle(vm.theme.untypedText.opacity(0.82))
                    } else if vm.isMissedWordsPractice {
                        HStack(spacing: 6) {
                            Image(systemName: "target")
                                .font(.system(size: 11))
                            Text("Practicing missed words")
                                .font(.system(size: 12, design: .serif))
                                .italic()
                        }
                        .foregroundStyle(vm.theme.secondaryAccent)
                    } else if vm.mode == .zen {
                        Text("Free-flow Zen · press ⇧Return or ESC to finish")
                            .font(.system(size: 11.5, design: .serif))
                            .italic()
                            .foregroundStyle(vm.theme.untypedText.opacity(0.68))
                    } else {
                        HStack(spacing: 12) {
                            keyHint(key: "Tab", label: "restart")
                            keyHint(key: "⌥⌫", label: "clear word")
                        }
                        .opacity(vm.isTypingChromeDimmed ? 0.16 : 0.62)
                    }

                    Spacer()

                    Button {
                        vm.restartTest()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 11, weight: .medium))
                            Text("Restart")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundStyle(Color.white.opacity(0.72))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 5.5)
                        .liquidGlass(in: Capsule(), tint: vm.theme.accent, fillOpacity: 0.14)
                    }
                    .buttonStyle(.plain)
                    .help("Restart Test (Tab)")
                    .opacity(vm.isTypingChromeDimmed ? 0.20 : 1.0)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: 850)

            Spacer(minLength: 26)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.72).repeatForever(autoreverses: true)) {
                caretPulseOn.toggle()
            }
        }
    }

    // MARK: - Luminous Horological Progress Filament

    private var progressFilament: some View {
        GeometryReader { geo in
            let w = max(1, geo.size.width)
            let p = CGFloat(vm.testProgress)
            let fillW = w * p

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.06))
                    .frame(height: 2.2)

                if p > 0.002 {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    vm.theme.secondaryAccent.opacity(0.65),
                                    vm.theme.accent,
                                    Color.white.opacity(0.95)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: fillW, height: 2.2)
                        .shadow(color: vm.theme.accent.opacity(0.85), radius: 6)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 5, height: 5)
                        .shadow(color: vm.theme.accent, radius: 5)
                        .offset(x: max(0, fillW - 2.5))
                }
            }
            .animation(.easeOut(duration: 0.14), value: vm.testProgress)
        }
        .frame(height: 5)
    }

    // MARK: - Config Bar

    private var configBar: some View {
        HStack(spacing: 10) {
            if vm.mode == .time || vm.mode == .words {
                HStack(spacing: 4) {
                    modifierPill(icon: "at", label: "punct", active: vm.includePunctuation) {
                        vm.includePunctuation.toggle()
                    }
                    modifierPill(icon: "number", label: "nums", active: vm.includeNumbers) {
                        vm.includeNumbers.toggle()
                    }
                    modifierPill(icon: "textformat", label: "caps", active: vm.allowCapitals) {
                        vm.allowCapitals.toggle()
                    }
                    .help("Toggle Capital Letters (Off = lowercase only)")
                }
                barDivider
            } else if vm.mode == .quote {
                HStack(spacing: 4) {
                    modifierPill(icon: "textformat", label: "caps", active: vm.allowCapitals) {
                        vm.allowCapitals.toggle()
                    }
                    .help("Toggle Capital Letters (Off = lowercase only)")
                }
                barDivider
            }

            // Primary Test Modes
            HStack(spacing: 3) {
                ForEach(TestMode.allCases) { m in
                    let active = vm.mode == m
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.84)) {
                            vm.mode = m
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: m.icon)
                                .font(.system(size: 10.5, weight: .medium))
                            Text(m.title)
                                .font(.system(size: 12, weight: active ? .semibold : .regular))
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .foregroundStyle(active ? vm.theme.accent : Color.white.opacity(0.54))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5.5)
                        .background(
                            Capsule().fill(active ? vm.theme.accent.opacity(0.18) : .clear)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            if vm.mode == .time {
                barDivider
                HStack(spacing: 2) {
                    ForEach([15, 30, 60, 120], id: \.self) { secs in
                        subValuePill("\(secs)s", active: vm.timeLimit == secs) {
                            vm.timeLimit = secs
                        }
                    }
                }
            } else if vm.mode == .words {
                barDivider
                HStack(spacing: 2) {
                    ForEach([10, 25, 50, 100], id: \.self) { count in
                        subValuePill("\(count)", active: vm.wordLimit == count) {
                            vm.wordLimit = count
                        }
                    }
                }
            }

            if vm.mode == .time || vm.mode == .words {
                barDivider
                Button {
                    let all = WordSet.allCases
                    if let idx = all.firstIndex(of: vm.wordSet) {
                        vm.wordSet = all[(idx + 1) % all.count]
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: vm.wordSet == .code ? "chevron.left.forwardslash.chevron.right" : "globe")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(vm.theme.accent.opacity(0.85))
                        Text(vm.wordSet.title)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.76))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.white.opacity(0.06)))
                }
                .buttonStyle(.plain)
                .help("Cycle word bank: English · Extended · Code")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .liquidGlass(in: Capsule(), tint: vm.theme.accent, fillOpacity: 0.26)
    }

    private var barDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.12))
            .frame(width: 1, height: 14)
    }

    private func modifierPill(icon: String, label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                Text(label)
                    .font(.system(size: 11.5, weight: active ? .semibold : .regular))
            }
            .foregroundStyle(active ? vm.theme.accent : Color.white.opacity(0.48))
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Capsule().fill(active ? vm.theme.accent.opacity(0.16) : .clear))
        }
        .buttonStyle(.plain)
    }

    private func subValuePill(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: active ? .semibold : .regular))
                .monospacedDigit()
                .foregroundStyle(active ? vm.theme.accent : Color.white.opacity(0.48))
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Capsule().fill(active ? vm.theme.accent.opacity(0.16) : .clear))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Live Telemetry Header

    private var telemetryHeader: some View {
        HStack(alignment: .center, spacing: 16) {
            Group {
                switch vm.mode {
                case .time:
                    Text("\(vm.remainingSeconds)")
                case .words, .quote:
                    Text("\(vm.completedWordsCount)/\(vm.words.count)")
                case .zen:
                    Text("\(vm.words.count + (vm.currentInput.isEmpty ? 0 : 1))w")
                }
            }
            .font(.system(size: 28, weight: .ultraLight))
            .monospacedDigit()
            .foregroundStyle(vm.theme.accent)
            .shadow(color: vm.theme.accent.opacity(vm.phase == .running ? 0.45 : 0.0), radius: 10)
            .contentTransition(.numericText())
            .opacity(vm.phase == .running ? 1.0 : 0.44)

            if vm.showLiveWPM && vm.phase == .running {
                HStack(spacing: 14) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(vm.liveWPM.rounded()))")
                            .font(.system(size: 18, weight: .light))
                            .monospacedDigit()
                            .foregroundStyle(Color.white.opacity(0.88))
                        Text("wpm")
                            .font(.system(size: 11, design: .serif))
                            .italic()
                            .foregroundStyle(Color.white.opacity(0.44))
                    }

                    if !vm.blindMode {
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text("\(Int(vm.liveAccuracy.rounded()))%")
                                .font(.system(size: 16, weight: .light))
                                .monospacedDigit()
                                .foregroundStyle(Color.white.opacity(0.64))
                            Text("acc")
                                .font(.system(size: 11, design: .serif))
                                .italic()
                                .foregroundStyle(Color.white.opacity(0.38))
                        }
                    }

                    // Mini 5-Bar Live Cadence Rhythm Pulse
                    HStack(spacing: 2.5) {
                        ForEach(0..<5, id: \.self) { idx in
                            let base: CGFloat = [4, 7, 10, 7, 4][idx]
                            let boost = CGFloat(vm.keystrokePulse) * [4, 6, 8, 5, 3][idx]
                            Capsule()
                                .fill(vm.theme.accent.opacity(0.75))
                                .frame(width: 2.2, height: base + boost)
                        }
                    }
                    .animation(.easeOut(duration: 0.12), value: vm.keystrokePulse)
                }
                .transition(.opacity)
            } else if vm.phase == .ready {
                Text("Start typing to enter cadence…")
                    .font(.system(size: 13.5, design: .serif))
                    .italic()
                    .foregroundStyle(Color.white.opacity(0.38))
            }

            Spacer()

            // Ghost Pace Caret Live Delta / Quick Cycle Pill
            if vm.mode != .zen {
                if let paceWPM = vm.effectivePaceWPM, vm.phase == .running {
                    let delta = Int((vm.liveWPM - paceWPM).rounded())
                    HStack(spacing: 6) {
                        Image(systemName: "gauge.with.needle")
                            .font(.system(size: 10.5))
                            .foregroundStyle(vm.theme.secondaryAccent)
                        Text(vm.paceLabel)
                            .font(.system(size: 11, weight: .medium))
                            .monospacedDigit()
                            .foregroundStyle(Color.white.opacity(0.54))
                        Text(delta >= 0 ? "+\(delta)" : "\(delta)")
                            .font(.system(size: 11, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(delta >= 0 ? vm.theme.accent : vm.theme.secondaryAccent)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(vm.theme.secondaryAccent.opacity(0.11)))
                } else {
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            vm.cyclePaceCaretMode()
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "gauge.with.needle")
                                .font(.system(size: 10.5))
                                .foregroundStyle(vm.paceCaretMode == .off ? Color.white.opacity(0.36) : vm.theme.secondaryAccent)
                            Text(vm.paceCaretMode == .off ? "Pace Off" : "Pace · \(vm.paceLabel)")
                                .font(.system(size: 11, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(vm.paceCaretMode == .off ? Color.white.opacity(0.40) : Color.white.opacity(0.64))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(
                                vm.paceCaretMode == .off
                                    ? Color.white.opacity(0.045)
                                    : vm.theme.secondaryAccent.opacity(0.11)
                            )
                        )
                    }
                    .buttonStyle(.plain)
                    .help("Click to cycle Ghost Pace Caret (PB · Avg · Custom · Off)")
                }
            }
        }
        .frame(height: 32)
    }

    // MARK: - 3-Line Feathered Word Stream Canvas with Caret Spotlight Halo

    private var wordStreamCanvas: some View {
        let lineH = vm.fontScale.lineHeight
        let viewportHeight = lineH * 3.0 + 12

        return GeometryReader { geo in
            let availWidth = max(240, geo.size.width)
            let layout = computeWordLayout(availableWidth: availWidth)
            let activeLine = layout.caret.lineIndex
            let topVisibleLine = max(0, activeLine - 1)
            let yShift = -CGFloat(topVisibleLine) * lineH

            ZStack(alignment: .topLeading) {
                // Soft luminous ambient spotlight gliding behind the caret
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                vm.theme.accent.opacity(0.18 + vm.keystrokePulse * 0.10),
                                vm.theme.accent.opacity(0.0)
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: 34
                        )
                    )
                    .frame(width: 68, height: 68)
                    .position(x: layout.caret.x, y: layout.caret.y + lineH / 2.0)
                    .animation(
                        vm.smoothCaret ? .spring(response: 0.18, dampingFraction: 0.86) : nil,
                        value: layout.caret
                    )
                    .allowsHitTesting(false)

                // Visible words window
                ForEach(layout.words.filter { $0.lineIndex >= max(0, topVisibleLine - 1) && $0.lineIndex <= topVisibleLine + 4 }) { item in
                    wordView(index: item.id, target: item.text)
                        .position(
                            x: item.xOrigin + wordRenderWidth(index: item.id, target: item.text) / 2.0,
                            y: CGFloat(item.lineIndex) * lineH + lineH / 2.0
                        )
                }

                // Silky 60fps Ghost Pace Caret (races PB, Avg, or Custom target WPM)
                if let paceWPM = vm.effectivePaceWPM {
                    TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: vm.phase != .running)) { timeline in
                        let liveElapsed: Double = {
                            if vm.phase == .running, let start = vm.testStartDate {
                                return max(0, timeline.date.timeIntervalSince(start))
                            }
                            return vm.elapsedSeconds
                        }()
                        if let ghost = computeGhostCaretPos(
                            words: layout.words,
                            elapsed: liveElapsed,
                            paceWPM: paceWPM,
                            lineHeight: lineH
                        ), ghost.lineIndex >= max(0, topVisibleLine - 1),
                           ghost.lineIndex <= topVisibleLine + 3 {
                            ghostCaretView(lineHeight: lineH)
                                .position(x: ghost.x, y: ghost.y + lineH / 2.0)
                                .allowsHitTesting(false)
                        }
                    }
                }

                // Smooth Gliding Horological Caret
                caretView(lineHeight: lineH)
                    .position(
                        x: layout.caret.x,
                        y: layout.caret.y + lineH / 2.0
                    )
                    .animation(
                        vm.smoothCaret ? .spring(response: 0.13, dampingFraction: 0.86) : nil,
                        value: layout.caret
                    )
            }
            .offset(y: yShift)
            .animation(.spring(response: 0.28, dampingFraction: 0.86), value: topVisibleLine)
        }
        .frame(height: viewportHeight)
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .white, location: 0.06),
                    .init(color: .white, location: 0.92),
                    .init(color: .clear, location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    private func computeWordLayout(availableWidth: CGFloat) -> (words: [LaidOutWord], caret: CaretPos) {
        let cw = charWidth
        let spaceW = cw
        let lineH = vm.fontScale.lineHeight

        var placed: [LaidOutWord] = []
        placed.reserveCapacity(vm.words.count)

        var curX: CGFloat = 0
        var curLine: Int = 0
        var caretX: CGFloat = 0
        var caretY: CGFloat = 0
        var caretLine: Int = 0

        for idx in 0..<vm.words.count {
            let target = vm.words[idx]
            let typed = idx == vm.currentWordIndex ? vm.currentInput : (idx < vm.typedWords.count ? vm.typedWords[idx] : "")
            let charCount = max(target.count, typed.count)
            let wWidth = CGFloat(charCount) * cw

            if curX > 0 && curX + wWidth > availableWidth {
                curX = 0
                curLine += 1
            }

            placed.append(LaidOutWord(id: idx, text: target, lineIndex: curLine, xOrigin: curX))

            if idx == vm.currentWordIndex {
                caretLine = curLine
                caretY = CGFloat(curLine) * lineH
                let offsetChars = CGFloat(typed.count)
                switch vm.caretStyle {
                case .line:
                    caretX = curX + offsetChars * cw + 1
                case .block, .underline:
                    caretX = curX + offsetChars * cw + cw / 2.0
                }
            }

            curX += wWidth + spaceW
        }

        return (placed, CaretPos(x: caretX, y: caretY, lineIndex: caretLine))
    }

    private func computeGhostCaretPos(
        words: [LaidOutWord],
        elapsed: Double,
        paceWPM: Double,
        lineHeight: CGFloat
    ) -> CaretPos? {
        guard !words.isEmpty, paceWPM > 1 else { return nil }
        let cw = charWidth
        let charsPerSecond = (paceWPM * 5.0) / 60.0
        var remaining = max(0.0, elapsed * charsPerSecond)

        for item in words {
            let wordLen = Double(item.text.count)
            let slotLen = wordLen + 1.0 // word + trailing space
            if remaining <= slotLen {
                let clampedOffset = min(wordLen + 0.65, remaining)
                let baseX: CGFloat = switch vm.caretStyle {
                case .line:
                    item.xOrigin + CGFloat(clampedOffset) * cw + 1
                case .block, .underline:
                    item.xOrigin + CGFloat(clampedOffset) * cw + cw / 2.0
                }
                return CaretPos(
                    x: baseX,
                    y: CGFloat(item.lineIndex) * lineHeight,
                    lineIndex: item.lineIndex
                )
            }
            remaining -= slotLen
        }

        if let last = words.last {
            let endX = last.xOrigin + CGFloat(last.text.count) * cw + 1
            return CaretPos(x: endX, y: CGFloat(last.lineIndex) * lineHeight, lineIndex: last.lineIndex)
        }
        return nil
    }

    @ViewBuilder
    private func ghostCaretView(lineHeight: CGFloat) -> some View {
        let baseOpacity = vm.phase == .running ? 0.62 : 0.34
        switch vm.caretStyle {
        case .line:
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                    .fill(vm.theme.secondaryAccent)
                    .frame(width: 2.2, height: vm.fontScale.pointSize * 1.14)
                    .shadow(color: vm.theme.secondaryAccent.opacity(0.65), radius: 5)
                Circle()
                    .fill(vm.theme.secondaryAccent)
                    .frame(width: 4.5, height: 4.5)
                    .offset(y: -3.5)
            }
            .opacity(baseOpacity)
        case .block:
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(vm.theme.secondaryAccent.opacity(0.78), style: StrokeStyle(lineWidth: 1.2, dash: [3, 2]))
                .background(RoundedRectangle(cornerRadius: 5, style: .continuous).fill(vm.theme.secondaryAccent.opacity(0.12)))
                .frame(width: charWidth, height: vm.fontScale.pointSize * 1.14)
                .opacity(baseOpacity)
        case .underline:
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(vm.theme.secondaryAccent)
                .frame(width: charWidth, height: 2.4)
                .offset(y: vm.fontScale.pointSize * 0.62)
                .shadow(color: vm.theme.secondaryAccent.opacity(0.65), radius: 4)
                .opacity(baseOpacity)
        }
    }

    private func wordRenderWidth(index: Int, target: String) -> CGFloat {
        let typed = index == vm.currentWordIndex ? vm.currentInput : (index < vm.typedWords.count ? vm.typedWords[index] : "")
        return CGFloat(max(target.count, typed.count)) * charWidth
    }

    @ViewBuilder
    private func wordView(index: Int, target: String) -> some View {
        let typed = index == vm.currentWordIndex ? vm.currentInput : (index < vm.typedWords.count ? vm.typedWords[index] : "")
        let targetChars = Array(target)
        let typedChars = Array(typed)
        let isPastWithError = index < vm.currentWordIndex && typed != target && !vm.blindMode
        let isCurrent = index == vm.currentWordIndex

        HStack(spacing: 0) {
            ForEach(0..<targetChars.count, id: \.self) { cIdx in
                let ch = targetChars[cIdx]
                let isTyped = cIdx < typedChars.count
                let isCorrectChar = isTyped && (vm.blindMode || typedChars[cIdx] == ch)
                let color: Color = {
                    if isTyped {
                        return isCorrectChar ? vm.theme.correctText : vm.theme.errorColor
                    }
                    return isCurrent ? vm.theme.untypedText.opacity(1.0) : vm.theme.untypedText.opacity(0.76)
                }()

                Text(String(ch))
                    .font(monoFont)
                    .foregroundStyle(color)
                    .shadow(color: (isTyped && !isCorrectChar) ? vm.theme.errorColor.opacity(0.5) : .clear, radius: 4)
            }

            if typedChars.count > targetChars.count && !vm.blindMode {
                ForEach(targetChars.count..<typedChars.count, id: \.self) { eIdx in
                    Text(String(typedChars[eIdx]))
                        .font(monoFont)
                        .foregroundStyle(vm.theme.errorColor.opacity(0.84))
                }
            }
        }
        .overlay(alignment: .bottom) {
            if isPastWithError {
                Capsule()
                    .fill(vm.theme.errorColor.opacity(0.72))
                    .frame(height: 1.6)
                    .offset(y: 2)
            }
        }
    }

    @ViewBuilder
    private func caretView(lineHeight: CGFloat) -> some View {
        let opacity = vm.phase == .ready ? (caretPulseOn ? 0.96 : 0.25) : 0.98
        switch vm.caretStyle {
        case .line:
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white, vm.theme.accent],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 2.6, height: vm.fontScale.pointSize * 1.18)
                .shadow(color: vm.theme.accent.opacity(0.95), radius: 7)
                .opacity(opacity)
        case .block:
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(vm.theme.accent.opacity(0.28))
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .strokeBorder(vm.theme.accent.opacity(0.88), lineWidth: 1.2)
                )
                .frame(width: charWidth, height: vm.fontScale.pointSize * 1.18)
                .shadow(color: vm.theme.accent.opacity(0.5), radius: 6)
                .opacity(opacity)
        case .underline:
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(vm.theme.accent)
                .frame(width: charWidth, height: 2.8)
                .offset(y: vm.fontScale.pointSize * 0.62)
                .shadow(color: vm.theme.accent.opacity(0.9), radius: 5)
                .opacity(opacity)
        }
    }

    // MARK: - Zen Free-Flow Canvas

    private var zenTypingCanvas: some View {
        let fullText = (vm.words + (vm.currentInput.isEmpty ? [] : [vm.currentInput])).joined(separator: " ")
        return ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    (Text(fullText)
                        .font(monoFont)
                        .foregroundStyle(vm.theme.correctText)
                     + Text("▏")
                        .font(monoFont)
                        .foregroundStyle(vm.theme.accent.opacity(vm.phase == .ready ? (caretPulseOn ? 0.95 : 0.25) : 0.98)))
                        .lineSpacing(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                    Color.clear
                        .frame(height: 1)
                        .id("zen-end")
                }
            }
            .frame(height: vm.fontScale.lineHeight * 3.0 + 12)
            .mask(
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.0),
                        .init(color: .white, location: 0.06),
                        .init(color: .white, location: 0.88),
                        .init(color: .clear, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .onChange(of: fullText) { _, _ in
                withAnimation(.easeOut(duration: 0.16)) {
                    proxy.scrollTo("zen-end", anchor: .bottom)
                }
            }
        }
    }

    private func keyHint(key: String, label: String) -> some View {
        HStack(spacing: 5) {
            Text(key)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.80))
                .padding(.horizontal, 6)
                .padding(.vertical, 2.5)
                .background(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(Color.white.opacity(0.09))
                )
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Color.white.opacity(0.50))
        }
    }
}
