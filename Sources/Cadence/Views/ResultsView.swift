import CadenceCore
import SwiftUI

struct ResultsView: View {
    @Bindable var vm: TypingViewModel
    let result: TestResultRecord
    let palette: StudioPalette
    var isHistoryInspection: Bool = false
    var onBackToHistory: (() -> Void)? = nil

    @State private var hoveredSecond: Int?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                // Header Row
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(isHistoryInspection ? "SESSION RECORD" : "SESSION COMPLETE")
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .tracking(1.3)
                            .foregroundStyle(palette.inkTertiary)
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text(isHistoryInspection ? "Session Review" : "Cadence Summary")
                                .font(.system(size: 24, design: .serif))
                                .foregroundStyle(palette.inkPrimary)
                            if result.isPersonalBest {
                                StudioStampBadge(text: "NEW PB", tint: palette.amber)
                            }
                        }
                    }

                    Spacer()

                    if isHistoryInspection, let onBackToHistory {
                        Button(action: onBackToHistory) {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 10.5, weight: .semibold))
                                Text("Back to History")
                                    .font(.system(size: 11.5, weight: .medium))
                            }
                            .foregroundStyle(palette.inkPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .strokeBorder(palette.hairlineStrong, lineWidth: 0.85)
                            )
                        }
                        .buttonStyle(StudioTactileButtonStyle())
                    }
                }

                Rectangle().fill(palette.hairline).frame(height: 0.75)

                // Hero WPM + Horological Drafting Accuracy Dial + Curve Plot
                HStack(alignment: .top, spacing: 28) {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("NET SPEED")
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .tracking(1.2)
                                .foregroundStyle(palette.inkTertiary)

                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("\(Int(result.wpm.rounded()))")
                                    .font(.system(size: 54, weight: .regular, design: .serif))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.inkPrimary)
                                Text("wpm")
                                    .font(.system(size: 15, design: .serif))
                                    .italic()
                                    .foregroundStyle(palette.amber)
                            }
                        }

                        // Quiet Drafting Accuracy Ring (zero neon glow)
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .stroke(palette.hairline, lineWidth: 2.5)
                                Circle()
                                    .trim(from: 0, to: min(1.0, max(0.02, result.accuracy / 100.0)))
                                    .stroke(
                                        result.accuracy >= 95 ? palette.sage : (result.accuracy >= 88 ? palette.amber : palette.terracotta),
                                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                                    )
                                    .rotationEffect(.degrees(-90))

                                Text("\(Int(result.accuracy.rounded()))%")
                                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.inkPrimary)
                            }
                            .frame(width: 56, height: 56)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("accuracy")
                                    .font(.system(size: 13.5, design: .serif))
                                    .italic()
                                    .foregroundStyle(palette.inkSecondary)
                                Text("\(result.correctChars) clean chars")
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.inkTertiary)
                            }
                        }
                    }
                    .frame(width: 176, alignment: .leading)

                    Rectangle()
                        .fill(palette.hairline)
                        .frame(width: 0.75, height: 204)

                    // Flat Hairline-Ruled Interactive Pace Curve
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            HStack(spacing: 14) {
                                chartLegend(color: palette.amber, label: "wpm")
                                chartLegend(color: palette.inkSecondary, label: "raw", dashed: true)
                                chartLegend(color: palette.terracotta, label: "errors")
                            }
                            Spacer()
                            if let sec = hoveredSecond,
                               let pt = result.samples.first(where: { $0.second == sec }) {
                                Text("\(pt.second)s · \(Int(pt.wpm.rounded())) wpm · \(Int(pt.rawWpm.rounded())) raw\(pt.errors > 0 ? " · \(pt.errors) err" : "")")
                                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.amber)
                            } else if let author = result.quoteAuthor {
                                Text("Quote · \(author)")
                                    .font(.system(size: 12, design: .serif))
                                    .italic()
                                    .foregroundStyle(palette.inkSecondary)
                            } else {
                                Text("Hover curve to inspect per-second pace")
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundStyle(palette.inkTertiary)
                            }
                        }

                        ResultCurveChart(
                            samples: result.samples,
                            palette: palette,
                            hoveredSecond: $hoveredSecond
                        )
                        .frame(height: 176)
                    }
                    .frame(maxWidth: .infinity)
                }

                // Joined 4-Cell Metric Index Strip (Canonical Atelier Astra Pattern)
                HStack(spacing: 0) {
                    indexCell(
                        eyebrow: "TEST TYPE",
                        value: result.modeBadge,
                        detail: "\(result.wordSet.title)\(result.includePunctuation ? " · punct" : "")\(result.includeNumbers ? " · nums" : "")"
                    )
                    verticalRule
                    indexCell(
                        eyebrow: "RAW SPEED",
                        value: "\(Int(result.rawWpm.rounded())) wpm",
                        detail: String(format: "%.1fs elapsed", result.elapsedSeconds)
                    )
                    verticalRule
                    indexCell(
                        eyebrow: "CHARACTERS",
                        value: "\(result.correctChars)/\(result.incorrectChars)/\(result.extraChars)/\(result.missedChars)",
                        detail: "correct · wrong · extra · missed"
                    )
                    verticalRule
                    indexCell(
                        eyebrow: "CONSISTENCY",
                        value: "\(Int(result.consistency.rounded()))%",
                        detail: "pace stability"
                    )
                }
                .background(palette.surfaceSubtle)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 0.75)
                )

                // Precision Character Composition Ruler
                let totalChars = max(1, result.correctChars + result.incorrectChars + result.extraChars + result.missedChars)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("KEYSTROKE COMPOSITION")
                            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(palette.inkTertiary)
                        Spacer()
                        Text("\(result.correctChars) of \(totalChars) clean")
                            .font(.system(size: 10, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(palette.inkSecondary)
                    }
                    DraftingRulerMeter(
                        segments: [
                            .init(id: "correct", fraction: Double(result.correctChars) / Double(totalChars), color: palette.sage),
                            .init(id: "incorrect", fraction: Double(result.incorrectChars) / Double(totalChars), color: palette.terracotta),
                            .init(id: "extra", fraction: Double(result.extraChars) / Double(totalChars), color: palette.amber),
                            .init(id: "missed", fraction: Double(result.missedChars) / Double(totalChars), color: palette.slate)
                        ],
                        palette: palette,
                        tickCount: 48
                    )
                }

                // Action Bar
                HStack(spacing: 10) {
                    if !isHistoryInspection {
                        Button {
                            vm.restartTest()
                        } label: {
                            HStack(spacing: 8) {
                                Text("Next Test")
                                    .font(.system(size: 12.5, weight: .semibold))
                                Text("Tab")
                                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                    .padding(.horizontal, 5.5)
                                    .padding(.vertical, 2)
                                    .background(RoundedRectangle(cornerRadius: 3.5).fill(palette.ctaInk.opacity(0.16)))
                            }
                            .foregroundStyle(palette.ctaInk)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 9)
                            .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(palette.ctaFill))
                        }
                        .buttonStyle(StudioTactileButtonStyle())

                        secondaryAction(icon: "arrow.counterclockwise", title: "Repeat") {
                            vm.repeatSameTest()
                        }

                        if vm.hasMissedWordsToPractice {
                            secondaryAction(icon: "target", title: "Practice Missed", tint: palette.amber) {
                                vm.practiceMissedWords()
                            }
                        }
                    }

                    secondaryAction(icon: "doc.on.doc", title: "Copy Summary") {
                        vm.copyResultSummary(result)
                    }

                    Spacer()
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 36)
            .padding(.top, 42)
            .padding(.bottom, 30)
            .frame(maxWidth: 880, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
    }

    private var verticalRule: some View {
        Rectangle()
            .fill(palette.hairline)
            .frame(width: 0.75)
    }

    private func indexCell(eyebrow: String, value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(eyebrow)
                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                .tracking(1.1)
                .foregroundStyle(palette.inkTertiary)
            Text(value)
                .font(.system(size: 18, weight: .regular, design: .serif))
                .monospacedDigit()
                .foregroundStyle(palette.inkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(detail)
                .font(.system(size: 10))
                .foregroundStyle(palette.inkSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func chartLegend(color: Color, label: String, dashed: Bool = false) -> some View {
        HStack(spacing: 5) {
            if dashed {
                Rectangle()
                    .stroke(color, style: StrokeStyle(lineWidth: 1.5, dash: [3, 2]))
                    .frame(width: 11, height: 1.5)
            } else {
                Circle().fill(color).frame(width: 6, height: 6)
            }
            Text(label)
                .font(.system(size: 10.5, design: .monospaced))
                .foregroundStyle(palette.inkSecondary)
        }
    }

    private func secondaryAction(icon: String, title: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        let fg = tint ?? palette.inkPrimary
        return Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .medium))
                Text(title)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(fg)
            .padding(.horizontal, 14)
            .padding(.vertical, 8.5)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(palette.surfaceSubtle)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(tint?.opacity(0.55) ?? palette.hairlineStrong, lineWidth: 0.85)
                    )
            )
        }
        .buttonStyle(StudioTactileButtonStyle())
    }
}

private struct ResultCurveChart: View {
    let samples: [TestSamplePoint]
    let palette: StudioPalette
    @Binding var hoveredSecond: Int?

    private let padLeft: CGFloat = 34
    private let padRight: CGFloat = 10
    private let padTop: CGFloat = 10
    private let padBottom: CGFloat = 20

    private var normalizedPoints: [TestSamplePoint] {
        if samples.count >= 2 { return samples }
        if let first = samples.first {
            return [first, TestSamplePoint(second: first.second + 1, wpm: first.wpm, rawWpm: first.rawWpm, errors: 0)]
        }
        return []
    }

    private func xPos(_ index: Int, count: Int, plotW: CGFloat) -> CGFloat {
        guard count > 1 else { return padLeft }
        return padLeft + (CGFloat(index) / CGFloat(count - 1)) * plotW
    }

    private func yPos(_ val: Double, yMax: Double, plotH: CGFloat) -> CGFloat {
        let norm = min(1.0, max(0.0, val / yMax))
        return padTop + (1.0 - CGFloat(norm)) * plotH
    }

    var body: some View {
        let points = normalizedPoints
        let rawMax = points.map { max($0.wpm, $0.rawWpm) }.max() ?? 80.0
        let yMax = max(40.0, ceil(rawMax / 20.0) * 20.0)

        GeometryReader { geo in
            let w = max(1, geo.size.width)
            let h = max(1, geo.size.height)
            let plotW = max(1, w - padLeft - padRight)
            let plotH = max(1, h - padTop - padBottom)

            Canvas { ctx, _ in
                drawChart(ctx: &ctx, w: w, h: h, plotW: plotW, plotH: plotH, points: points, yMax: yMax)
            }
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let loc):
                    guard points.count >= 2 else { return }
                    let norm = max(0, min(1, (loc.x - padLeft) / plotW))
                    let idx = Int((norm * CGFloat(points.count - 1)).rounded())
                    hoveredSecond = points[max(0, min(points.count - 1, idx))].second
                case .ended:
                    hoveredSecond = nil
                }
            }
        }
    }

    private func drawChart(
        ctx: inout GraphicsContext,
        w: CGFloat,
        h: CGFloat,
        plotW: CGFloat,
        plotH: CGFloat,
        points: [TestSamplePoint],
        yMax: Double
    ) {
        // Hairline horizontal drafting grid
        for step in 0...3 {
            let frac = Double(step) / 3.0
            let y = padTop + CGFloat(1.0 - frac) * plotH
            var line = Path()
            line.move(to: CGPoint(x: padLeft, y: y))
            line.addLine(to: CGPoint(x: w - padRight, y: y))
            ctx.stroke(line, with: .color(palette.hairline), lineWidth: 0.75)

            let labelVal = Int((yMax * frac).rounded())
            let text = Text("\(labelVal)")
                .font(.system(size: 9.5, design: .monospaced))
                .foregroundStyle(palette.inkTertiary)
            ctx.draw(text, at: CGPoint(x: padLeft - 16, y: y), anchor: .center)
        }

        guard points.count >= 2 else { return }

        // Raw WPM dashed drafting line
        let rawPts = points.enumerated().map {
            CGPoint(x: xPos($0.offset, count: points.count, plotW: plotW), y: yPos($0.element.rawWpm, yMax: yMax, plotH: plotH))
        }
        ctx.stroke(
            smoothCurvePath(through: rawPts),
            with: .color(palette.inkSecondary.opacity(0.55)),
            style: StrokeStyle(lineWidth: 1.25, lineCap: .round, dash: [4, 4])
        )

        // Net WPM curve + understated mineral wash
        let wpmPts = points.enumerated().map {
            CGPoint(x: xPos($0.offset, count: points.count, plotW: plotW), y: yPos($0.element.wpm, yMax: yMax, plotH: plotH))
        }
        let wpmPath = smoothCurvePath(through: wpmPts)

        var areaPath = wpmPath
        if let last = wpmPts.last, let first = wpmPts.first {
            areaPath.addLine(to: CGPoint(x: last.x, y: padTop + plotH))
            areaPath.addLine(to: CGPoint(x: first.x, y: padTop + plotH))
            areaPath.closeSubpath()
            ctx.fill(
                areaPath,
                with: .linearGradient(
                    Gradient(colors: [palette.amber.opacity(palette.isDark ? 0.16 : 0.14), palette.amber.opacity(0.0)]),
                    startPoint: CGPoint(x: 0, y: padTop),
                    endPoint: CGPoint(x: 0, y: padTop + plotH)
                )
            )
        }

        ctx.stroke(
            wpmPath,
            with: .color(palette.amber),
            style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round)
        )

        // Error cross markers in vermilion / terracotta
        for (idx, pt) in points.enumerated() where pt.errors > 0 {
            let p = CGPoint(x: xPos(idx, count: points.count, plotW: plotW), y: yPos(pt.wpm, yMax: yMax, plotH: plotH))
            var xMark = Path()
            xMark.move(to: CGPoint(x: p.x - 3.5, y: p.y - 3.5))
            xMark.addLine(to: CGPoint(x: p.x + 3.5, y: p.y + 3.5))
            xMark.move(to: CGPoint(x: p.x + 3.5, y: p.y - 3.5))
            xMark.addLine(to: CGPoint(x: p.x - 3.5, y: p.y + 3.5))
            ctx.stroke(xMark, with: .color(palette.terracotta), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        }

        // Hover crosshair
        if let hovered = hoveredSecond,
           let idx = points.firstIndex(where: { $0.second == hovered }) {
            let px = xPos(idx, count: points.count, plotW: plotW)
            let py = yPos(points[idx].wpm, yMax: yMax, plotH: plotH)
            var guide = Path()
            guide.move(to: CGPoint(x: px, y: padTop))
            guide.addLine(to: CGPoint(x: px, y: padTop + plotH))
            ctx.stroke(guide, with: .color(palette.hairlineStrong), lineWidth: 1)

            ctx.fill(
                Path(ellipseIn: CGRect(x: px - 4, y: py - 4, width: 8, height: 8)),
                with: .color(palette.surfaceElevated)
            )
            ctx.stroke(
                Path(ellipseIn: CGRect(x: px - 4, y: py - 4, width: 8, height: 8)),
                with: .color(palette.amber),
                lineWidth: 1.8
            )
        }

        // X-axis second ticks
        let tickStride = max(1, points.count / 6)
        for idx in stride(from: 0, to: points.count, by: tickStride) {
            let label = Text("\(points[idx].second)s")
                .font(.system(size: 9.5, design: .monospaced))
                .foregroundStyle(palette.inkTertiary)
            ctx.draw(label, at: CGPoint(x: xPos(idx, count: points.count, plotW: plotW), y: h - 7), anchor: .center)
        }
    }

    private func smoothCurvePath(through pts: [CGPoint]) -> Path {
        var path = Path()
        guard let first = pts.first else { return path }
        path.move(to: first)
        guard pts.count > 1 else { return path }
        for i in 1..<pts.count {
            let prev = pts[i - 1]
            let curr = pts[i]
            let midX = (prev.x + curr.x) / 2.0
            path.addCurve(
                to: curr,
                control1: CGPoint(x: midX, y: prev.y),
                control2: CGPoint(x: midX, y: curr.y)
            )
        }
        return path
    }
}
