import CadenceCore
import SwiftUI

struct HistoryView: View {
    @Bindable var vm: TypingViewModel
    let palette: StudioPalette

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }()

    var body: some View {
        if let inspected = vm.inspectedHistoryRecord {
            ResultsView(
                vm: vm,
                result: inspected,
                palette: palette,
                isHistoryInspection: true,
                onBackToHistory: {
                    withAnimation(.easeOut(duration: 0.16)) {
                        vm.inspectedHistoryRecord = nil
                    }
                }
            )
        } else {
            historyLedger
        }
    }

    private var historyLedger: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                // Header
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("ARCHIVE & RECORDS")
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .tracking(1.3)
                            .foregroundStyle(palette.inkTertiary)
                        Text("History")
                            .font(.system(size: 26, design: .serif))
                            .foregroundStyle(palette.inkPrimary)
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        Button {
                            vm.revealDataFolderInFinder()
                        } label: {
                            Label("Data Folder", systemImage: "folder")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(palette.inkSecondary)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5.5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
                                )
                        }
                        .buttonStyle(StudioTactileButtonStyle())

                        if !vm.history.isEmpty {
                            Button {
                                vm.clearHistory()
                            } label: {
                                Text("Clear History")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundStyle(palette.terracotta)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 5.5)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .strokeBorder(palette.terracotta.opacity(0.45), lineWidth: 0.8)
                                    )
                            }
                            .buttonStyle(StudioTactileButtonStyle())
                            .help("Clear all saved sessions (reversible via ⌘Z Undo)")
                        }
                    }
                }

                // Joined 4-Cell Summary Index Strip
                HStack(spacing: 0) {
                    summaryCell(
                        eyebrow: "BEST SPEED",
                        value: vm.bestOverallWPM > 0 ? "\(Int(vm.bestOverallWPM.rounded()))" : "—",
                        unit: "wpm",
                        accent: palette.amber
                    )
                    verticalRule
                    summaryCell(
                        eyebrow: "RECENT AVG",
                        value: vm.averageWPM > 0 ? "\(Int(vm.averageWPM.rounded()))" : "—",
                        unit: "wpm",
                        accent: palette.inkPrimary
                    )
                    verticalRule
                    summaryCell(
                        eyebrow: "AVG ACCURACY",
                        value: vm.history.isEmpty ? "—" : "\(Int(vm.averageAccuracy.rounded()))%",
                        unit: "last 20",
                        accent: palette.sage
                    )
                    verticalRule
                    summaryCell(
                        eyebrow: "SESSIONS",
                        value: "\(vm.history.count)",
                        unit: "logged",
                        accent: palette.slate
                    )
                }
                .background(palette.surfaceSubtle)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 0.75)
                )

                // Personal Bests Matrix + Sparkline
                HStack(alignment: .top, spacing: 26) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("PERSONAL BESTS · TIME")
                            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                            .tracking(1.2)
                            .foregroundStyle(palette.inkTertiary)

                        HStack(spacing: 0) {
                            ForEach(Array([15, 30, 60, 120].enumerated()), id: \.element) { idx, secs in
                                pbCell(label: "\(secs)s", record: vm.personalBest(mode: .time, subValue: secs))
                                if idx < 3 { verticalRule }
                            }
                        }
                        .background(palette.surfaceSubtle)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(palette.hairline, lineWidth: 0.75)
                        )
                    }
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("PERSONAL BESTS · WORDS")
                            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                            .tracking(1.2)
                            .foregroundStyle(palette.inkTertiary)

                        HStack(spacing: 0) {
                            ForEach(Array([10, 25, 50, 100].enumerated()), id: \.element) { idx, count in
                                pbCell(label: "\(count)w", record: vm.personalBest(mode: .words, subValue: count))
                                if idx < 3 { verticalRule }
                            }
                        }
                        .background(palette.surfaceSubtle)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(palette.hairline, lineWidth: 0.75)
                        )
                    }
                    .frame(maxWidth: .infinity)
                }

                if vm.history.count >= 2 {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("RECENT PACE TREND")
                                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                .tracking(1.2)
                                .foregroundStyle(palette.inkTertiary)
                            Spacer()
                            Text("Last \(min(20, vm.history.count)) sessions")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(palette.inkTertiary)
                        }
                        HistorySparkline(
                            values: vm.history.prefix(20).reversed().map(\.wpm),
                            palette: palette
                        )
                        .frame(height: 54)
                        .padding(.vertical, 4)
                    }
                }

                // Flat Hairline-Ruled Recent Sessions Ledger
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("RECENT SESSIONS")
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .tracking(1.2)
                            .foregroundStyle(palette.inkTertiary)
                        Spacer()
                        if !vm.history.isEmpty {
                            Text("Click any row to inspect curve")
                                .font(.system(size: 10.5, design: .serif))
                                .italic()
                                .foregroundStyle(palette.inkTertiary)
                        }
                    }
                    .padding(.bottom, 10)

                    Rectangle().fill(palette.hairlineStrong).frame(height: 0.85)

                    if vm.history.isEmpty {
                        VStack(spacing: 8) {
                            Text("No typing sessions recorded yet.")
                                .font(.system(size: 15, design: .serif))
                                .italic()
                                .foregroundStyle(palette.inkSecondary)
                            Text("Finish a Time, Words, or Quote test and your pace curves will appear here.")
                                .font(.system(size: 11.5))
                                .foregroundStyle(palette.inkTertiary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 44)
                    } else {
                        // Column Header Row
                        HStack(spacing: 12) {
                            Text("SPEED")
                                .frame(width: 112, alignment: .leading)
                            Text("ACC")
                                .frame(width: 56, alignment: .trailing)
                            Text("CONS")
                                .frame(width: 56, alignment: .trailing)
                            Text("MODE")
                                .frame(width: 150, alignment: .leading)
                            Spacer()
                            Text("RECORDED")
                                .frame(width: 150, alignment: .trailing)
                        }
                        .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                        .tracking(1.0)
                        .foregroundStyle(palette.inkTertiary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)

                        Rectangle().fill(palette.hairline).frame(height: 0.75)

                        ForEach(vm.history.prefix(60)) { item in
                            Button {
                                withAnimation(.easeOut(duration: 0.16)) {
                                    vm.inspectedHistoryRecord = item
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    HStack(spacing: 7) {
                                        Text("\(Int(item.wpm.rounded())) wpm")
                                            .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                                            .monospacedDigit()
                                            .foregroundStyle(palette.inkPrimary)
                                        if item.isPersonalBest {
                                            StudioStampBadge(text: "PB", tint: palette.amber)
                                        }
                                    }
                                    .frame(width: 112, alignment: .leading)

                                    Text("\(Int(item.accuracy.rounded()))%")
                                        .font(.system(size: 11.5, design: .monospaced))
                                        .monospacedDigit()
                                        .foregroundStyle(item.accuracy >= 95 ? palette.sage : palette.inkSecondary)
                                        .frame(width: 56, alignment: .trailing)

                                    Text("\(Int(item.consistency.rounded()))%")
                                        .font(.system(size: 11.5, design: .monospaced))
                                        .monospacedDigit()
                                        .foregroundStyle(palette.inkSecondary)
                                        .frame(width: 56, alignment: .trailing)

                                    Text("\(item.modeBadge) · \(item.wordSet.title)")
                                        .font(.system(size: 11.5))
                                        .foregroundStyle(palette.inkSecondary)
                                        .lineLimit(1)
                                        .frame(width: 150, alignment: .leading)

                                    Spacer()

                                    Text(Self.dateFormatter.string(from: item.timestamp))
                                        .font(.system(size: 10.5, design: .monospaced))
                                        .foregroundStyle(palette.inkTertiary)
                                        .frame(width: 150, alignment: .trailing)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 9)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .studioLedgerRow(palette: palette)

                            Rectangle().fill(palette.hairline).frame(height: 0.75)
                        }
                    }
                }
            }
            .padding(.horizontal, 36)
            .padding(.top, 42)
            .padding(.bottom, 30)
            .frame(maxWidth: 920, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
    }

    private var verticalRule: some View {
        Rectangle().fill(palette.hairline).frame(width: 0.75)
    }

    private func summaryCell(eyebrow: String, value: String, unit: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(eyebrow)
                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                .tracking(1.1)
                .foregroundStyle(palette.inkTertiary)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(value)
                    .font(.system(size: 26, weight: .regular, design: .serif))
                    .monospacedDigit()
                    .foregroundStyle(accent)
                Text(unit)
                    .font(.system(size: 11, design: .serif))
                    .italic()
                    .foregroundStyle(palette.inkSecondary)
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pbCell(label: String, record: TestResultRecord?) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(palette.inkTertiary)
            Text(record != nil ? "\(Int(record!.wpm.rounded()))" : "—")
                .font(.system(size: 22, weight: .regular, design: .serif))
                .monospacedDigit()
                .foregroundStyle(record != nil ? palette.inkPrimary : palette.inkTertiary)
            Text(record != nil ? "\(Int(record!.accuracy.rounded()))%" : " ")
                .font(.system(size: 10, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(record != nil ? palette.sage : palette.inkTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
    }
}

private struct HistorySparkline: View {
    let values: [Double]
    let palette: StudioPalette

    var body: some View {
        Canvas { ctx, size in
            guard values.count >= 2 else { return }
            let minV = max(0, (values.min() ?? 0) - 8)
            let maxV = max(minV + 20, (values.max() ?? 100) + 6)
            let w = size.width
            let h = size.height

            // Subtle baseline + midline hairlines
            for frac in [0.0, 0.5, 1.0] {
                let y = CGFloat(frac) * (h - 8) + 4
                var rule = Path()
                rule.move(to: CGPoint(x: 0, y: y))
                rule.addLine(to: CGPoint(x: w, y: y))
                ctx.stroke(rule, with: .color(palette.hairline), lineWidth: 0.65)
            }

            let pts: [CGPoint] = values.enumerated().map { idx, v in
                let x = CGFloat(idx) / CGFloat(values.count - 1) * w
                let norm = (v - minV) / (maxV - minV)
                let y = h - CGFloat(norm) * (h - 10) - 5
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
                    Gradient(colors: [palette.amber.opacity(palette.isDark ? 0.16 : 0.14), palette.amber.opacity(0.0)]),
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: 0, y: h)
                )
            )
            ctx.stroke(path, with: .color(palette.amber), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            if let last = pts.last {
                ctx.fill(Path(ellipseIn: CGRect(x: last.x - 3, y: last.y - 3, width: 6, height: 6)), with: .color(palette.inkPrimary))
            }
        }
    }
}
