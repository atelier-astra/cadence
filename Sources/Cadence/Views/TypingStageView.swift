import AppKit
import CadenceCore
import SwiftUI

struct TypingStageView: View {
    @Bindable var vm: TypingViewModel
    let palette: StudioPalette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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

    private var animateMotion: Bool {
        vm.subtleMotionEnabled && !reduceMotion
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top Studio Mode & Configuration Bar (fades calmly while typing)
            topControlStrip
                .padding(.horizontal, 36)
                .padding(.top, 42)
                .opacity(vm.isTypingChromeDimmed ? 0.12 : 1.0)
                .allowsHitTesting(!vm.isTypingChromeDimmed)
                .animation(.easeOut(duration: 0.28), value: vm.isTypingChromeDimmed)

            Rectangle()
                .fill(palette.hairline)
                .frame(height: 0.75)
                .padding(.horizontal, 36)
                .padding(.top, 16)
                .opacity(vm.isTypingChromeDimmed ? 0.22 : 1.0)

            Spacer(minLength: 24)

            // Center Borderless Drafting Typing Deck
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    DraftingRulerMeter(
                        segments: [
                            DraftingRulerMeter.Segment(
                                id: "progress",
                                fraction: vm.testProgress,
                                color: vm.phase == .running ? palette.amber : palette.hairlineStrong
                            )
                        ],
                        palette: palette,
                        tickCount: 56
                    )

                    telemetryHeader
                }

                if vm.mode == .zen {
                    zenTypingCanvas
                } else {
                    wordStreamCanvas
                }

                Rectangle()
                    .fill(palette.hairline)
                    .frame(height: 0.75)
                    .opacity(vm.isTypingChromeDimmed ? 0.28 : 0.85)

                stageFooter
            }
            .frame(maxWidth: 820)
            .padding(.horizontal, 36)

            Spacer(minLength: 32)
        }
    }

    // MARK: - Flat Hairline Top Control Strip

    private var topControlStrip: some View {
        HStack(spacing: 12) {
            StudioSegmentedControl(
                items: TestMode.allCases,
                selection: $vm.mode,
                title: { $0.title },
                palette: palette,
                compact: true
            )

            if vm.mode == .time {
                joinedSubValues(
                    values: [15, 30, 60, 120],
                    selected: vm.timeLimit,
                    label: { "\($0)s" }
                ) { vm.timeLimit = $0 }
            } else if vm.mode == .words {
                joinedSubValues(
                    values: [10, 25, 50, 100],
                    selected: vm.wordLimit,
                    label: { "\($0)" }
                ) { vm.wordLimit = $0 }
            }

            if vm.mode == .time || vm.mode == .words {
                Button {
                    let all = WordSet.allCases
                    if let idx = all.firstIndex(of: vm.wordSet) {
                        vm.wordSet = all[(idx + 1) % all.count]
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: vm.wordSet == .code ? "chevron.left.forwardslash.chevron.right" : "text.book.closed")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(palette.amber)
                        Text(vm.wordSet.title)
                            .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(palette.inkPrimary)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(palette.surfaceSubtle)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .strokeBorder(palette.hairline, lineWidth: 0.75)
                            )
                    )
                }
                .buttonStyle(StudioTactileButtonStyle())
                .help("Cycle word bank: English · Extended · Code")
            }

            Spacer(minLength: 8)

            // Modifier toggles (punct / nums / caps)
            if vm.mode == .time || vm.mode == .words || vm.mode == .quote {
                HStack(spacing: 5) {
                    if vm.mode != .quote {
                        modifierStamp("@ punct", active: vm.includePunctuation) {
                            vm.includePunctuation.toggle()
                        }
                        modifierStamp("# nums", active: vm.includeNumbers) {
                            vm.includeNumbers.toggle()
                        }
                    }
                    modifierStamp("Aa caps", active: vm.allowCapitals) {
                        vm.allowCapitals.toggle()
                    }
                    .help("Toggle Capital Letters (Off = lowercase only)")
                }
            }
        }
    }

    private func joinedSubValues(
        values: [Int],
        selected: Int,
        label: @escaping (Int) -> String,
        onSelect: @escaping (Int) -> Void
    ) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(values.enumerated()), id: \.element) { idx, val in
                let active = selected == val
                Button {
                    onSelect(val)
                } label: {
                    Text(label(val))
                        .font(.system(size: 10.5, weight: active ? .semibold : .regular, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(active ? palette.inkPrimary : palette.inkTertiary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(active ? palette.surfaceHover : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if idx < values.count - 1 {
                    Rectangle()
                        .fill(palette.hairline)
                        .frame(width: 0.75, height: 14)
                }
            }
        }
        .background(palette.surfaceSubtle)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 0.75)
        )
    }

    private func modifierStamp(_ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 10, weight: active ? .semibold : .regular, design: .monospaced))
                .foregroundStyle(active ? palette.amber : palette.inkTertiary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4.5)
                .background(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(active ? palette.amber.opacity(0.10) : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .strokeBorder(active ? palette.amber.opacity(0.45) : palette.hairline, lineWidth: 0.75)
                        )
                )
        }
        .buttonStyle(StudioTactileButtonStyle())
    }

    // MARK: - Editorial Telemetry Header

    private var telemetryHeader: some View {
        HStack(alignment: .firstTextBaseline, spacing: 18) {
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
            .font(.system(size: 32, weight: .regular, design: .serif))
            .monospacedDigit()
            .foregroundStyle(vm.phase == .running ? palette.amber : palette.inkSecondary)
            .studioNumericRoll(value: vm.remainingSeconds + vm.completedWordsCount, enabled: animateMotion)

            if vm.showLiveWPM && vm.phase == .running {
                HStack(alignment: .firstTextBaseline, spacing: 16) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(vm.liveWPM.rounded()))")
                            .font(.system(size: 19, weight: .regular, design: .serif))
                            .monospacedDigit()
                            .foregroundStyle(palette.inkPrimary)
                            .studioNumericRoll(value: Int(vm.liveWPM.rounded()), enabled: animateMotion)
                        Text("wpm")
                            .font(.system(size: 11.5, design: .serif))
                            .italic()
                            .foregroundStyle(palette.inkSecondary)
                    }

                    if !vm.blindMode {
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text("\(Int(vm.liveAccuracy.rounded()))%")
                                .font(.system(size: 15, weight: .medium, design: .monospaced))
                                .monospacedDigit()
                                .foregroundStyle(palette.inkSecondary)
                            Text("acc")
                                .font(.system(size: 11, design: .serif))
                                .italic()
                                .foregroundStyle(palette.inkTertiary)
                        }
                    }

                    // Event-driven 5-bar ink cadence indicator (zero continuous timer)
                    HStack(spacing: 2.5) {
                        ForEach(0..<5, id: \.self) { idx in
                            let base: CGFloat = [4, 7, 10, 7, 4][idx]
                            let boost = CGFloat(vm.keystrokePulse) * [3, 5, 7, 4, 3][idx]
                            RoundedRectangle(cornerRadius: 1)
                                .fill(palette.amber.opacity(0.82))
                                .frame(width: 2, height: base + boost)
                        }
                    }
                    .animation(.easeOut(duration: 0.12), value: vm.keystrokePulse)
                }
                .transition(.opacity)
            } else if vm.phase == .ready {
                Text("Start typing to enter cadence…")
                    .font(.system(size: 13.5, design: .serif))
                    .italic()
                    .foregroundStyle(palette.inkTertiary)
            }

            Spacer()

            // Ghost Pace Caret Pill
            if vm.mode != .zen {
                if let paceWPM = vm.effectivePaceWPM, vm.phase == .running {
                    let delta = Int((vm.liveWPM - paceWPM).rounded())
                    HStack(spacing: 6) {
                        Circle()
                            .fill(palette.slate)
                            .frame(width: 5.5, height: 5.5)
                        Text(vm.paceLabel)
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(palette.inkSecondary)
                        Text(delta >= 0 ? "+\(delta)" : "\(delta)")
                            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(delta >= 0 ? palette.sage : palette.amber)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(palette.surfaceSubtle)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .strokeBorder(palette.hairline, lineWidth: 0.75)
                            )
                    )
                } else {
                    Button {
                        withAnimation(.easeOut(duration: 0.14)) {
                            vm.cyclePaceCaretMode()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(vm.paceCaretMode == .off ? palette.inkTertiary.opacity(0.45) : palette.slate)
                                .frame(width: 5.5, height: 5.5)
                            Text(vm.paceCaretMode == .off ? "PACE · OFF" : "PACE · \(vm.paceLabel)")
                                .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                .tracking(0.5)
                                .monospacedDigit()
                                .foregroundStyle(vm.paceCaretMode == .off ? palette.inkTertiary : palette.inkSecondary)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4.5)
                        .background(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(palette.surfaceSubtle)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .strokeBorder(palette.hairline, lineWidth: 0.75)
                                )
                        )
                    }
                    .buttonStyle(StudioTactileButtonStyle())
                    .help("Click to cycle Ghost Pace Caret (PB · Avg · Custom · Off)")
                }
            }
        }
        .frame(height: 36)
    }

    // MARK: - 3-Line Borderless Word Stream Canvas (0% Idle CPU)

    private var wordStreamCanvas: some View {
        let lineH = vm.fontScale.lineHeight
        let viewportHeight = lineH * 3.0

        return GeometryReader { geo in
            let availWidth = max(240, geo.size.width)
            let layout = computeWordLayout(availableWidth: availWidth)
            let activeLine = layout.caret.lineIndex
            let topVisibleLine = max(0, activeLine - 1)
            let yShift = -CGFloat(topVisibleLine) * lineH

            ZStack(alignment: .topLeading) {
                ForEach(layout.words.filter { $0.lineIndex >= topVisibleLine && $0.lineIndex <= topVisibleLine + 2 }) { item in
                    wordView(index: item.id, target: item.text)
                        .offset(
                            x: item.xOrigin,
                            y: CGFloat(item.lineIndex) * lineH + (lineH - vm.fontScale.pointSize * 1.2) * 0.5
                        )
                }

                // 60fps Ghost Pace Caret — strictly mounted ONLY while test is actively running (0% idle CPU)
                if vm.phase == .running, let paceWPM = vm.effectivePaceWPM {
                    if animateMotion {
                        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                            let liveElapsed: Double = {
                                if let start = vm.testStartDate {
                                    return max(0, timeline.date.timeIntervalSince(start))
                                }
                                return vm.elapsedSeconds
                            }()
                            ghostCaretOverlay(
                                words: layout.words,
                                elapsed: liveElapsed,
                                paceWPM: paceWPM,
                                lineHeight: lineH,
                                topVisibleLine: topVisibleLine
                            )
                        }
                    } else {
                        ghostCaretOverlay(
                            words: layout.words,
                            elapsed: vm.elapsedSeconds,
                            paceWPM: paceWPM,
                            lineHeight: lineH,
                            topVisibleLine: topVisibleLine
                        )
                    }
                }

                // Crisp Drafting Caret (zero idle animation timer)
                caretView(lineHeight: lineH)
                    .offset(
                        x: layout.caret.x,
                        y: layout.caret.y + (lineH - vm.fontScale.pointSize * 1.18) * 0.5
                    )
                    .animation(
                        (vm.smoothCaret && animateMotion) ? .spring(response: 0.13, dampingFraction: 0.86) : nil,
                        value: layout.caret
                    )
            }
            .offset(y: yShift)
            .animation(animateMotion ? .spring(response: 0.24, dampingFraction: 0.88) : nil, value: topVisibleLine)
        }
        .frame(height: viewportHeight)
        .clipped()
    }

    @ViewBuilder
    private func ghostCaretOverlay(
        words: [LaidOutWord],
        elapsed: Double,
        paceWPM: Double,
        lineHeight: CGFloat,
        topVisibleLine: Int
    ) -> some View {
        if let ghost = computeGhostCaretPos(
            words: words,
            elapsed: elapsed,
            paceWPM: paceWPM,
            lineHeight: lineHeight
        ),
           ghost.lineIndex >= max(0, topVisibleLine - 1),
           ghost.lineIndex <= topVisibleLine + 3 {
            ghostCaretView(lineHeight: lineHeight)
                .offset(
                    x: ghost.x,
                    y: ghost.y + (lineHeight - vm.fontScale.pointSize * 1.18) * 0.5
                )
                .allowsHitTesting(false)
        }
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
                caretX = curX + offsetChars * cw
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
            let slotLen = wordLen + 1.0
            if remaining <= slotLen {
                let clampedOffset = min(wordLen + 0.65, remaining)
                return CaretPos(
                    x: item.xOrigin + CGFloat(clampedOffset) * cw,
                    y: CGFloat(item.lineIndex) * lineHeight,
                    lineIndex: item.lineIndex
                )
            }
            remaining -= slotLen
        }

        if let last = words.last {
            let endX = last.xOrigin + CGFloat(last.text.count) * cw
            return CaretPos(x: endX, y: CGFloat(last.lineIndex) * lineHeight, lineIndex: last.lineIndex)
        }
        return nil
    }

    @ViewBuilder
    private func ghostCaretView(lineHeight: CGFloat) -> some View {
        switch vm.caretStyle {
        case .line:
            VStack(spacing: 1) {
                Circle()
                    .fill(palette.slate)
                    .frame(width: 4.5, height: 4.5)
                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(palette.slate.opacity(0.75))
                    .frame(width: 2.0, height: vm.fontScale.pointSize * 1.12)
            }
            .offset(x: -1.5, y: -4.5)
        case .block:
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(palette.slate.opacity(0.80), style: StrokeStyle(lineWidth: 1.2, dash: [3, 2]))
                .background(RoundedRectangle(cornerRadius: 4, style: .continuous).fill(palette.slate.opacity(0.10)))
                .frame(width: charWidth, height: vm.fontScale.pointSize * 1.16)
        case .underline:
            RoundedRectangle(cornerRadius: 1, style: .continuous)
                .fill(palette.slate.opacity(0.82))
                .frame(width: charWidth, height: 2.2)
                .offset(y: vm.fontScale.pointSize * 1.12)
        }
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
                        return isCorrectChar ? palette.inkPrimary : palette.terracotta
                    }
                    return isCurrent ? palette.inkSecondary : palette.inkTertiary
                }()

                Text(String(ch))
                    .font(monoFont)
                    .foregroundStyle(color)
            }

            if typedChars.count > targetChars.count && !vm.blindMode {
                ForEach(targetChars.count..<typedChars.count, id: \.self) { eIdx in
                    Text(String(typedChars[eIdx]))
                        .font(monoFont)
                        .foregroundStyle(palette.terracotta.opacity(0.82))
                }
            }
        }
        .overlay(alignment: .bottom) {
            if isPastWithError {
                Rectangle()
                    .fill(palette.terracotta.opacity(0.80))
                    .frame(height: 1.5)
                    .offset(y: 2)
            }
        }
    }

    @ViewBuilder
    private func caretView(lineHeight: CGFloat) -> some View {
        switch vm.caretStyle {
        case .line:
            RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                .fill(palette.amber)
                .frame(width: 2.4, height: vm.fontScale.pointSize * 1.18)
                .offset(x: -1.0)
        case .block:
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(palette.amber.opacity(0.20))
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(palette.amber, lineWidth: 1.2)
                )
                .frame(width: charWidth, height: vm.fontScale.pointSize * 1.18)
        case .underline:
            RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                .fill(palette.amber)
                .frame(width: charWidth, height: 2.6)
                .offset(y: vm.fontScale.pointSize * 1.12)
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
                        .foregroundStyle(palette.inkPrimary)
                     + Text("▏")
                        .font(monoFont)
                        .foregroundStyle(palette.amber))
                        .lineSpacing(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                    Color.clear
                        .frame(height: 1)
                        .id("zen-end")
                }
            }
            .frame(height: vm.fontScale.lineHeight * 3.0 + 12)
            .onChange(of: fullText) { _, _ in
                withAnimation(.easeOut(duration: 0.16)) {
                    proxy.scrollTo("zen-end", anchor: .bottom)
                }
            }
        }
    }

    // MARK: - Stage Footer

    private var stageFooter: some View {
        HStack(spacing: 12) {
            if let author = vm.currentQuoteAuthor {
                Text("— \(author)")
                    .font(.system(size: 13, design: .serif))
                    .italic()
                    .foregroundStyle(palette.inkSecondary)
            } else if vm.isMissedWordsPractice {
                HStack(spacing: 6) {
                    StudioStampBadge(text: "DRILL", tint: palette.amber)
                    Text("Practicing missed words")
                        .font(.system(size: 12.5, design: .serif))
                        .italic()
                        .foregroundStyle(palette.inkSecondary)
                }
            } else if vm.mode == .zen {
                Text("Free-flow Zen · press ⇧Return or Esc to finish")
                    .font(.system(size: 12, design: .serif))
                    .italic()
                    .foregroundStyle(palette.inkTertiary)
            } else {
                HStack(spacing: 14) {
                    keyHint(key: "Tab", label: "restart")
                    keyHint(key: "⌥⌫", label: "clear word")
                    keyHint(key: "⌘K", label: "commands")
                }
                .opacity(vm.isTypingChromeDimmed ? 0.20 : 1.0)
            }

            Spacer()

            Button {
                vm.restartTest()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 10.5, weight: .medium))
                    Text("Restart")
                        .font(.system(size: 11.5, weight: .medium))
                }
                .foregroundStyle(palette.inkSecondary)
                .padding(.horizontal, 11)
                .padding(.vertical, 5.5)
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
            .help("Restart Test (Tab)")
            .opacity(vm.isTypingChromeDimmed ? 0.24 : 1.0)
        }
    }

    private func keyHint(key: String, label: String) -> some View {
        HStack(spacing: 5) {
            Text(key)
                .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(palette.inkSecondary)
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
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(palette.inkTertiary)
        }
    }
}
