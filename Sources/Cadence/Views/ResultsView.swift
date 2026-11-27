import SwiftUI

struct ResultsView: View {
    @Bindable var vm: TypingViewModel
    let result: TestResultRecord
    @State private var copiedBadge = false
    @State private var hoveredSecond: Int?

    var body: some View {
        VStack(spacing: 18) {
            // Top Hero Row: WPM + Accuracy on Left, Smooth Interactive WPM/Raw/Errors Chart on Right
            HStack(alignment: .center, spacing: 22) {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 8) {
                            Text("wpm")
                                .font(.system(size: 14, design: .serif))
                                .italic()
                                .foregroundStyle(Color.white.opacity(0.54))
                            if result.isPersonalBest {
                                HStack(spacing: 4) {
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 9.5))
                                    Text("NEW PB")
                                        .font(.system(size: 9.5, weight: .bold))
                                        .tracking(1.1)
                                }
                                .foregroundStyle(Color(red: 0.06, green: 0.07, blue: 0.10))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule().fill(
                                        LinearGradient(
                                            colors: [Color.white, vm.theme.secondaryAccent],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                )
                                .shadow(color: vm.theme.secondaryAccent.opacity(0.65), radius: 8)
                            }
                        }

                        Text("\(Int(result.wpm.rounded()))")
                            .font(.system(size: 62, weight: .ultraLight))
                            .monospacedDigit()
                            .foregroundStyle(vm.theme.accent)
                            .shadow(color: vm.theme.accent.opacity(0.45), radius: 16)
                    }

                    // Swiss Horology Luminous Accuracy Dial Ring
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.09), lineWidth: 3.0)
                            Circle()
                                .trim(from: 0, to: min(1.0, max(0.02, result.accuracy / 100.0)))
                                .stroke(
                                    LinearGradient(
                                        colors: [vm.theme.secondaryAccent, vm.theme.accent, Color.white],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 3.0, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .shadow(color: vm.theme.accent.opacity(0.7), radius: 6)

                            Text("\(Int(result.accuracy.rounded()))%")
                                .font(.system(size: 16, weight: .light))
                                .monospacedDigit()
                                .foregroundStyle(Color.white.opacity(0.95))
                        }
                        .frame(width: 58, height: 58)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("accuracy")
                                .font(.system(size: 13.5, design: .serif))
                                .italic()
                                .foregroundStyle(Color.white.opacity(0.56))
                            Text("\(result.correctChars) clean")
                                .font(.system(size: 11))
                                .monospacedDigit()
                                .foregroundStyle(Color.white.opacity(0.38))
                        }
                    }
                }
                .frame(width: 174, alignment: .leading)

                // Interactive Monkeytype-Grade WPM / Raw / Errors Curve Chart
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        HStack(spacing: 12) {
                            chartLegendDot(color: vm.theme.accent, label: "wpm")
                            chartLegendDot(color: Color.white.opacity(0.40), label: "raw")
                            chartLegendDot(color: vm.theme.errorColor, label: "errors")
                        }
                        Spacer()
                        if let sec = hoveredSecond,
                           let pt = result.samples.first(where: { $0.second == sec }) {
                            Text("\(pt.second)s · \(Int(pt.wpm.rounded())) wpm · \(Int(pt.rawWpm.rounded())) raw\(pt.errors > 0 ? " · \(pt.errors) err" : "")")
                                .font(.system(size: 11, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(vm.theme.accent)
                        } else if let author = result.quoteAuthor {
                            Text("Quote · \(author)")
                                .font(.system(size: 11.5, design: .serif))
                                .italic()
                                .foregroundStyle(Color.white.opacity(0.48))
                        }
                    }

                    ResultCurveChart(
                        samples: result.samples,
                        accent: vm.theme.accent,
                        errorColor: vm.theme.errorColor,
                        hoveredSecond: $hoveredSecond
                    )
                    .frame(height: 176)
                }
                .padding(18)
                .frame(maxWidth: .infinity)
                .liquidGlass(in: RoundedRectangle(cornerRadius: 24, style: .continuous), tint: vm.theme.accent)
            }

            // 4 Liquid Glass Secondary Metric Tiles
            HStack(spacing: 12) {
                statTile(
                    label: "test type",
                    value: result.modeBadge,
                    detail: "\(result.wordSet.title)\(result.includePunctuation ? " · punct" : "")\(result.includeNumbers ? " · nums" : "")"
                )
                statTile(
                    label: "raw wpm",
                    value: "\(Int(result.rawWpm.rounded()))",
                    detail: String(format: "%.1fs elapsed", result.elapsedSeconds)
                )
                statTile(
                    label: "characters",
                    value: "\(result.correctChars)/\(result.incorrectChars)/\(result.extraChars)/\(result.missedChars)",
                    detail: "correct · wrong · extra · missed"
                )
                statTile(
                    label: "consistency",
                    value: "\(Int(result.consistency.rounded()))%",
                    detail: "pace stability"
                )
            }

            // Action Bar
            HStack(spacing: 12) {
                Button {
                    vm.restartTest()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12.5, weight: .bold))
                        Text("Next Test")
                            .font(.system(size: 13.5, weight: .semibold))
                        Text("Tab")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.black.opacity(0.14)))
                    }
                    .foregroundStyle(Color(red: 0.05, green: 0.07, blue: 0.11))
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.96), vm.theme.accent.opacity(0.84)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .shadow(color: vm.theme.accent.opacity(0.36), radius: 14, y: 4)
                }
                .buttonStyle(.plain)

                actionPill(icon: "arrow.counterclockwise", title: "Repeat") {
                    vm.repeatSameTest()
                }

                if vm.hasMissedWordsToPractice {
                    actionPill(icon: "target", title: "Practice Missed", tint: vm.theme.secondaryAccent) {
                        vm.practiceMissedWords()
                    }
                }

                actionPill(icon: copiedBadge ? "checkmark" : "doc.on.doc", title: copiedBadge ? "Copied" : "Copy") {
                    vm.copyLastResultSummary()
                    withAnimation(.easeOut(duration: 0.16)) { copiedBadge = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                        withAnimation(.easeOut(duration: 0.2)) { copiedBadge = false }
                    }
                }
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: 860)
    }

    private func chartLegendDot(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6.5, height: 6.5)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Color.white.opacity(0.48))
        }
    }

    private func statTile(label: String, value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11, design: .serif))
                .italic()
                .foregroundStyle(Color.white.opacity(0.48))
            Text(value)
                .font(.system(size: 20, weight: .light))
                .monospacedDigit()
                .foregroundStyle(Color.white.opacity(0.94))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(detail)
                .font(.system(size: 10))
                .foregroundStyle(Color.white.opacity(0.38))
                .lineLimit(1)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlass(in: RoundedRectangle(cornerRadius: 18, style: .continuous), tint: vm.theme.accent, fillOpacity: 0.20)
    }

    private func actionPill(icon: String, title: String, tint: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .medium))
                Text(title)
                    .font(.system(size: 12.5, weight: .medium))
            }
            .foregroundStyle(Color.white.opacity(0.86))
            .padding(.horizontal, 15)
            .padding(.vertical, 9.5)
            .liquidGlass(in: Capsule(), tint: tint, fillOpacity: 0.16)
        }
        .buttonStyle(.plain)
    }
}

private struct ResultCurveChart: View {
    let samples: [TestSamplePoint]
    let accent: Color
    let errorColor: Color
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
        // Horizontal horology gridlines
        for step in 0...3 {
            let frac = Double(step) / 3.0
            let y = padTop + CGFloat(1.0 - frac) * plotH
            var line = Path()
            line.move(to: CGPoint(x: padLeft, y: y))
            line.addLine(to: CGPoint(x: w - padRight, y: y))
            ctx.stroke(line, with: .color(Color.white.opacity(0.07)), lineWidth: 0.8)

            let labelVal = Int((yMax * frac).rounded())
            let text = Text("\(labelVal)")
                .font(.system(size: 9.5))
                .foregroundStyle(Color.white.opacity(0.36))
            ctx.draw(text, at: CGPoint(x: padLeft - 16, y: y), anchor: .center)
        }

        guard points.count >= 2 else { return }

        // Raw WPM dashed curve
        let rawPts = points.enumerated().map {
            CGPoint(x: xPos($0.offset, count: points.count, plotW: plotW), y: yPos($0.element.rawWpm, yMax: yMax, plotH: plotH))
        }
        ctx.stroke(
            smoothCurvePath(through: rawPts),
            with: .color(Color.white.opacity(0.28)),
            style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [4, 4])
        )

        // WPM area fill + luminous stroke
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
                    Gradient(colors: [accent.opacity(0.26), accent.opacity(0.0)]),
                    startPoint: CGPoint(x: 0, y: padTop),
                    endPoint: CGPoint(x: 0, y: padTop + plotH)
                )
            )
        }

        ctx.stroke(
            wpmPath,
            with: .color(accent),
            style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)
        )

        // Error cross markers
        for (idx, pt) in points.enumerated() where pt.errors > 0 {
            let p = CGPoint(x: xPos(idx, count: points.count, plotW: plotW), y: yPos(pt.wpm, yMax: yMax, plotH: plotH))
            var xMark = Path()
            xMark.move(to: CGPoint(x: p.x - 3.5, y: p.y - 3.5))
            xMark.addLine(to: CGPoint(x: p.x + 3.5, y: p.y + 3.5))
            xMark.move(to: CGPoint(x: p.x + 3.5, y: p.y - 3.5))
            xMark.addLine(to: CGPoint(x: p.x - 3.5, y: p.y + 3.5))
            ctx.stroke(xMark, with: .color(errorColor), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
        }

        // Hovered vertical hairline & luminous dot
        if let hovered = hoveredSecond,
           let idx = points.firstIndex(where: { $0.second == hovered }) {
            let px = xPos(idx, count: points.count, plotW: plotW)
            let py = yPos(points[idx].wpm, yMax: yMax, plotH: plotH)
            var guide = Path()
            guide.move(to: CGPoint(x: px, y: padTop))
            guide.addLine(to: CGPoint(x: px, y: padTop + plotH))
            ctx.stroke(guide, with: .color(Color.white.opacity(0.22)), lineWidth: 1)

            ctx.fill(
                Path(ellipseIn: CGRect(x: px - 4.5, y: py - 4.5, width: 9, height: 9)),
                with: .color(Color.white)
            )
            ctx.stroke(
                Path(ellipseIn: CGRect(x: px - 4.5, y: py - 4.5, width: 9, height: 9)),
                with: .color(accent),
                lineWidth: 2
            )
        }

        // X-axis second ticks
        let tickStride = max(1, points.count / 6)
        for idx in stride(from: 0, to: points.count, by: tickStride) {
            let label = Text("\(points[idx].second)s")
                .font(.system(size: 9.5))
                .foregroundStyle(Color.white.opacity(0.34))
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
