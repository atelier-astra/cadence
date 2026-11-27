import SwiftUI

struct HistoryView: View {
    @Bindable var vm: TypingViewModel

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .short
        return df
    }()

    var body: some View {
        VStack(spacing: 16) {
            // Top 3 Overview Metric Cards
            HStack(spacing: 14) {
                overviewCard(
                    title: "Best Speed",
                    value: vm.bestOverallWPM > 0 ? "\(Int(vm.bestOverallWPM.rounded()))" : "—",
                    unit: "wpm",
                    icon: "crown.fill",
                    accent: vm.theme.secondaryAccent
                )
                overviewCard(
                    title: "Recent Avg",
                    value: vm.averageWPM > 0 ? "\(Int(vm.averageWPM.rounded()))" : "—",
                    unit: "wpm",
                    icon: "speedometer",
                    accent: vm.theme.accent
                )
                overviewCard(
                    title: "Avg Accuracy",
                    value: vm.history.isEmpty ? "—" : "\(Int(vm.averageAccuracy.rounded()))%",
                    unit: "\(vm.history.count) tests",
                    icon: "checkmark.seal.fill",
                    accent: vm.theme.accent
                )
            }

            HStack(alignment: .top, spacing: 16) {
                // Left Column: Personal Best Matrix (Time & Words)
                VStack(alignment: .leading, spacing: 14) {
                    Text("Personal Bests")
                        .font(.system(size: 16, design: .serif))
                        .foregroundStyle(Color.white)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("TIME")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(1.6)
                            .foregroundStyle(Color.white.opacity(0.42))

                        HStack(spacing: 8) {
                            ForEach([15, 30, 60, 120], id: \.self) { secs in
                                pbCell(label: "\(secs)s", record: vm.personalBest(mode: .time, subValue: secs))
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("WORDS")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(1.6)
                            .foregroundStyle(Color.white.opacity(0.42))

                        HStack(spacing: 8) {
                            ForEach([10, 25, 50, 100], id: \.self) { count in
                                pbCell(label: "\(count)w", record: vm.personalBest(mode: .words, subValue: count))
                            }
                        }
                    }

                    if vm.history.count >= 2 {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("RECENT PACE TREND")
                                    .font(.system(size: 9.5, weight: .semibold))
                                    .tracking(1.5)
                                    .foregroundStyle(Color.white.opacity(0.42))
                                Spacer()
                                Text("last \(min(16, vm.history.count))")
                                    .font(.system(size: 9.5))
                                    .foregroundStyle(Color.white.opacity(0.36))
                            }
                            HistorySparkline(
                                values: vm.history.prefix(16).reversed().map(\.wpm),
                                accent: vm.theme.accent
                            )
                            .frame(height: 44)
                        }
                    }

                    Spacer(minLength: 0)
                }
                .padding(18)
                .frame(width: 344, height: 320, alignment: .topLeading)
                .liquidGlass(in: RoundedRectangle(cornerRadius: 24, style: .continuous), tint: vm.theme.accent)

                // Right Column: Recent Tests Log
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Recent Sessions")
                            .font(.system(size: 16, design: .serif))
                            .foregroundStyle(Color.white)
                        Spacer()
                        if !vm.history.isEmpty {
                            Button("Clear") {
                                vm.clearHistory()
                            }
                            .font(.system(size: 11.5))
                            .foregroundStyle(Color.white.opacity(0.44))
                            .buttonStyle(.plain)
                        }
                    }

                    if vm.history.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "keyboard")
                                .font(.system(size: 24, weight: .light))
                                .foregroundStyle(vm.theme.accent.opacity(0.7))
                            Text("Complete a typing test to build your cadence history.")
                                .font(.system(size: 13.5, design: .serif))
                                .italic()
                                .foregroundStyle(Color.white.opacity(0.46))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 7) {
                                ForEach(vm.history.prefix(40)) { item in
                                    let t = CadenceTheme.forID(item.themeID)
                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(t.accent)
                                            .frame(width: 7, height: 7)
                                            .shadow(color: t.accent.opacity(0.8), radius: 4)

                                        VStack(alignment: .leading, spacing: 1.5) {
                                            HStack(spacing: 6) {
                                                Text("\(Int(item.wpm.rounded())) wpm")
                                                    .font(.system(size: 13.5, weight: .semibold))
                                                    .monospacedDigit()
                                                    .foregroundStyle(Color.white.opacity(0.94))
                                                Text("· \(Int(item.accuracy.rounded()))% acc")
                                                    .font(.system(size: 12))
                                                    .monospacedDigit()
                                                    .foregroundStyle(Color.white.opacity(0.54))
                                                if item.isPersonalBest {
                                                    Image(systemName: "crown.fill")
                                                        .font(.system(size: 9.5))
                                                        .foregroundStyle(vm.theme.secondaryAccent)
                                                }
                                            }
                                            Text("\(item.modeBadge) · \(item.wordSet.title) · \(Self.dateFormatter.string(from: item.timestamp))")
                                                .font(.system(size: 10.5))
                                                .foregroundStyle(Color.white.opacity(0.40))
                                        }

                                        Spacer()

                                        Text("\(Int(item.consistency.rounded()))%")
                                            .font(.system(size: 11.5, weight: .medium))
                                            .monospacedDigit()
                                            .foregroundStyle(t.accent.opacity(0.85))
                                            .help("Pace consistency")
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8.5)
                                    .background(
                                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                                            .fill(Color.white.opacity(0.045))
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, minHeight: 320, maxHeight: 320)
                .liquidGlass(in: RoundedRectangle(cornerRadius: 24, style: .continuous), tint: vm.theme.secondaryAccent)
            }
        }
        .frame(maxWidth: 850)
    }

    private func overviewCard(title: String, value: String, unit: String, icon: String, accent: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(accent)
                .frame(width: 36, height: 36)
                .background(Circle().fill(accent.opacity(0.14)))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.50))
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(.system(size: 24, weight: .light))
                        .monospacedDigit()
                        .foregroundStyle(Color.white)
                    Text(unit)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.46))
                }
            }
            Spacer()
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .liquidGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous), tint: accent)
    }

    private func pbCell(label: String, record: TestResultRecord?) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.46))
            Text(record != nil ? "\(Int(record!.wpm.rounded()))" : "—")
                .font(.system(size: 22, weight: .light))
                .monospacedDigit()
                .foregroundStyle(record != nil ? vm.theme.accent : Color.white.opacity(0.28))
            Text(record != nil ? "\(Int(record!.accuracy.rounded()))%" : " ")
                .font(.system(size: 10))
                .monospacedDigit()
                .foregroundStyle(Color.white.opacity(0.42))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(Color.white.opacity(0.045))
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.07), lineWidth: 0.7)
                )
        )
    }
}

private struct HistorySparkline: View {
    let values: [Double]
    let accent: Color

    var body: some View {
        Canvas { ctx, size in
            guard values.count >= 2 else { return }
            let minV = max(0, (values.min() ?? 0) - 8)
            let maxV = max(minV + 20, (values.max() ?? 100) + 6)
            let w = size.width
            let h = size.height

            let pts: [CGPoint] = values.enumerated().map { idx, v in
                let x = CGFloat(idx) / CGFloat(values.count - 1) * w
                let norm = (v - minV) / (maxV - minV)
                let y = h - CGFloat(norm) * (h - 8) - 4
                return CGPoint(x: x, y: y)
            }

            var path = Path()
            path.move(to: pts[0])
            for i in 1..<pts.count {
                let midX = (pts[i - 1].x + pts[i].x) / 2
                path.addCurve(to: pts[i], control1: CGPoint(x: midX, y: pts[i - 1].y), control2: CGPoint(x: midX, y: pts[i].y))
            }

            var area = path
            area.addLine(to: CGPoint(x: w, y: h))
            area.addLine(to: CGPoint(x: 0, y: h))
            area.closeSubpath()

            ctx.fill(
                area,
                with: .linearGradient(
                    Gradient(colors: [accent.opacity(0.24), accent.opacity(0.0)]),
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: 0, y: h)
                )
            )
            ctx.stroke(path, with: .color(accent), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            if let last = pts.last {
                ctx.fill(Path(ellipseIn: CGRect(x: last.x - 3, y: last.y - 3, width: 6, height: 6)), with: .color(.white))
            }
        }
    }
}
