import AppKit
import CadenceCore
import SwiftUI

// =============================================================================
// Atelier Astra Design System — Cadence SwiftUI Tokens & Primitives
// Target: macOS 14.0+, Swift 6
// Reference: https://github.com/atelier-astra/design-system
// =============================================================================

/// Tactile Paper & Blackboard design token palette.
/// - **Archival Drafting Paper (Light):** Warm cotton paper + deep charcoal ink + mineral accents.
/// - **Matte Blackboard (Dark):** Mineral chalkboard slate + warm chalk ink + pastel chalk accents.
struct StudioPalette: Sendable {
    let isDark: Bool

    let canvas: Color
    let sidebar: Color
    let surfaceElevated: Color
    let surfaceSubtle: Color
    let surfaceHover: Color
    let hairline: Color
    let hairlineStrong: Color

    let inkPrimary: Color
    let inkSecondary: Color
    let inkTertiary: Color

    let ctaFill: Color
    let ctaInk: Color

    let amber: Color
    let sage: Color
    let terracotta: Color
    let slate: Color
    let plum: Color

    var preferredColorScheme: ColorScheme {
        isDark ? .dark : .light
    }

    static let blackboard = StudioPalette(
        isDark: true,
        canvas: Color(red: 0.090, green: 0.102, blue: 0.098),          // #171A19
        sidebar: Color(red: 0.071, green: 0.082, blue: 0.078),         // #121514
        surfaceElevated: Color(red: 0.118, green: 0.133, blue: 0.125), // #1E2220
        surfaceSubtle: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.042),
        surfaceHover: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.068),
        hairline: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.11),
        hairlineStrong: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.24),
        inkPrimary: Color(red: 0.941, green: 0.925, blue: 0.890),      // #F0ECE3 warm chalk
        inkSecondary: Color(red: 0.608, green: 0.624, blue: 0.592),    // #9B9F97 chalk dust
        inkTertiary: Color(red: 0.424, green: 0.443, blue: 0.416),     // #6C716A
        ctaFill: Color(red: 0.941, green: 0.925, blue: 0.890),         // #F0ECE3 chalk block
        ctaInk: Color(red: 0.082, green: 0.094, blue: 0.090),          // #151817
        amber: Color(red: 0.898, green: 0.710, blue: 0.404),           // #E5B567 chalk ochre
        sage: Color(red: 0.525, green: 0.722, blue: 0.569),            // #86B891 sage chalk
        terracotta: Color(red: 0.875, green: 0.478, blue: 0.388),      // #DF7A63 terracotta chalk
        slate: Color(red: 0.529, green: 0.671, blue: 0.761),           // #87ABC2 slate chalk
        plum: Color(red: 0.718, green: 0.600, blue: 0.788)             // #B799C9 lavender chalk
    )

    static let paper = StudioPalette(
        isDark: false,
        canvas: Color(red: 0.969, green: 0.957, blue: 0.929),          // #F7F4ED archival cotton paper
        sidebar: Color(red: 0.937, green: 0.925, blue: 0.890),         // #EFECE3 warm linen rail
        surfaceElevated: Color(red: 0.988, green: 0.984, blue: 0.969), // #FCFBF7 crisp sheet
        surfaceSubtle: Color(red: 0.102, green: 0.098, blue: 0.090).opacity(0.040),
        surfaceHover: Color(red: 0.102, green: 0.098, blue: 0.090).opacity(0.062),
        hairline: Color(red: 0.875, green: 0.851, blue: 0.800),        // #DFD9CC ruled ink
        hairlineStrong: Color(red: 0.765, green: 0.737, blue: 0.682),  // #C3BCAE
        inkPrimary: Color(red: 0.102, green: 0.098, blue: 0.090),      // #1A1917 charcoal ink
        inkSecondary: Color(red: 0.420, green: 0.396, blue: 0.361),    // #6B655C warm stone
        inkTertiary: Color(red: 0.588, green: 0.561, blue: 0.514),     // #968F83
        ctaFill: Color(red: 0.114, green: 0.110, blue: 0.102),         // #1D1C1A matte ink block
        ctaInk: Color(red: 0.969, green: 0.957, blue: 0.929),          // #F7F4ED
        amber: Color(red: 0.706, green: 0.510, blue: 0.165),           // #B4822A drafting ochre
        sage: Color(red: 0.267, green: 0.431, blue: 0.318),            // #446E51 forest sage
        terracotta: Color(red: 0.761, green: 0.322, blue: 0.212),      // #C25236 vermilion clay
        slate: Color(red: 0.302, green: 0.420, blue: 0.490),           // #4D6B7D drafting slate
        plum: Color(red: 0.478, green: 0.361, blue: 0.541)             // #7A5C8A mineral plum
    )

    static func resolve(_ mode: StudioSurfaceMode, systemScheme: ColorScheme) -> StudioPalette {
        switch mode {
        case .blackboard: .blackboard
        case .paper: .paper
        case .system: systemScheme == .dark ? .blackboard : .paper
        }
    }

    func canvasTintOpacity(translucencyLevel level: Double, isTranslucent: Bool) -> Double {
        TypingMetrics.canvasTintOpacity(isDark: isDark, translucencyLevel: level, isTranslucent: isTranslucent)
    }

    func sidebarTintOpacity(translucencyLevel level: Double, isTranslucent: Bool) -> Double {
        TypingMetrics.sidebarTintOpacity(isDark: isDark, translucencyLevel: level, isTranslucent: isTranslucent)
    }
}

/// M2 Minimal Cadence Brand Mark — open keycap outline + centered vertical caret + warm ochre cadence beat.
/// Matches `Scripts/generate_icon.swift` and the inline web SVG identically.
struct StudioCadenceMark: View {
    var size: CGFloat = 20
    let color: Color
    let accentColor: Color

    var body: some View {
        Canvas { ctx, sz in
            let s = min(sz.width, sz.height)
            let lineW = max(1.4, s * 0.112)
            let inset = lineW * 0.9 + s * 0.06
            let keyRect = CGRect(
                x: inset,
                y: inset,
                width: s - inset * 2,
                height: s - inset * 2
            )
            let r = keyRect.width * 0.24

            // SwiftUI Canvas y-axis points DOWN: upper-right gap is at (maxX, minY)
            let topGapEndX = keyRect.maxX - r * 1.45
            let rightGapStartY = keyRect.minY + r * 1.45

            var frame = Path()
            frame.move(to: CGPoint(x: keyRect.maxX, y: rightGapStartY))
            frame.addLine(to: CGPoint(x: keyRect.maxX, y: keyRect.maxY - r))
            frame.addArc(
                tangent1End: CGPoint(x: keyRect.maxX, y: keyRect.maxY),
                tangent2End: CGPoint(x: keyRect.maxX - r, y: keyRect.maxY),
                radius: r
            )
            frame.addLine(to: CGPoint(x: keyRect.minX + r, y: keyRect.maxY))
            frame.addArc(
                tangent1End: CGPoint(x: keyRect.minX, y: keyRect.maxY),
                tangent2End: CGPoint(x: keyRect.minX, y: keyRect.maxY - r),
                radius: r
            )
            frame.addLine(to: CGPoint(x: keyRect.minX, y: keyRect.minY + r))
            frame.addArc(
                tangent1End: CGPoint(x: keyRect.minX, y: keyRect.minY),
                tangent2End: CGPoint(x: keyRect.minX + r, y: keyRect.minY),
                radius: r
            )
            frame.addLine(to: CGPoint(x: topGapEndX, y: keyRect.minY))

            ctx.stroke(
                frame,
                with: .color(color),
                style: StrokeStyle(lineWidth: lineW, lineCap: .round, lineJoin: .round)
            )

            // Centered vertical typing caret
            let caretHalfH = keyRect.height * 0.23
            var caret = Path()
            caret.move(to: CGPoint(x: keyRect.midX, y: keyRect.midY - caretHalfH))
            caret.addLine(to: CGPoint(x: keyRect.midX, y: keyRect.midY + caretHalfH))
            ctx.stroke(
                caret,
                with: .color(color),
                style: StrokeStyle(lineWidth: lineW, lineCap: .round)
            )

            // Single warm ochre cadence beat nestled in the upper-right opening
            let dotR = max(1.3, lineW * 0.84)
            let dotCenter = CGPoint(
                x: keyRect.maxX - r * 0.22,
                y: keyRect.minY + r * 0.22
            )
            ctx.fill(
                Path(ellipseIn: CGRect(x: dotCenter.x - dotR, y: dotCenter.y - dotR, width: dotR * 2, height: dotR * 2)),
                with: .color(accentColor)
            )
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Tactile press-scale & subtle hover micro-interaction for matte ink/chalk controls.
struct StudioTactileButtonStyle: ButtonStyle {
    var scaleAmount: CGFloat = 0.982

    func makeBody(configuration: Configuration) -> some View {
        Content(configuration: configuration, scaleAmount: scaleAmount)
    }

    private struct Content: View {
        let configuration: Configuration
        let scaleAmount: CGFloat
        @State private var isHovered = false

        var body: some View {
            configuration.label
                .opacity(configuration.isPressed ? 0.86 : (isHovered ? 0.94 : 1.0))
                .scaleEffect(configuration.isPressed ? scaleAmount : 1.0)
                .animation(.spring(response: 0.18, dampingFraction: 0.80), value: configuration.isPressed)
                .animation(.easeOut(duration: 0.12), value: isHovered)
                .onHover { isHovered = $0 }
        }
    }
}

/// Flat hairline ledger row hover & selection tint (zero nested card borders).
struct StudioLedgerRowModifier: ViewModifier {
    let palette: StudioPalette
    let isSelected: Bool
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .background(
                Rectangle()
                    .fill(
                        isSelected
                            ? palette.surfaceHover
                            : (isHovered ? palette.surfaceSubtle : Color.clear)
                    )
            )
            .onHover { hovering in
                withAnimation(.easeOut(duration: 0.10)) {
                    isHovered = hovering
                }
            }
    }
}

extension View {
    func studioLedgerRow(palette: StudioPalette, isSelected: Bool = false) -> some View {
        modifier(StudioLedgerRowModifier(palette: palette, isSelected: isSelected))
    }
}

/// Deterministic one-shot procedural mineral/cotton grain overlay (0% idle CPU).
struct StudioGrainOverlay: View {
    let isDark: Bool

    var body: some View {
        Canvas(opaque: false, rendersAsynchronously: false) { ctx, size in
            var seed: UInt64 = isDark ? 0x517C_C1B7_2722_0A95 : 0x9E37_79B9_7F4A_7C15
            @inline(__always) func nextRand() -> UInt64 {
                seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                return seed
            }

            let dotCount = Int(min(2_600, (size.width * size.height) / 360))
            let lightSpeck = isDark
                ? Color(red: 0.95, green: 0.93, blue: 0.89).opacity(0.026)
                : Color(red: 0.18, green: 0.16, blue: 0.13).opacity(0.022)
            let darkSpeck = isDark
                ? Color.black.opacity(0.055)
                : Color(red: 0.45, green: 0.40, blue: 0.33).opacity(0.024)

            for i in 0..<dotCount {
                let rx = Double(nextRand() >> 32) / Double(UInt32.max)
                let ry = Double(nextRand() >> 32) / Double(UInt32.max)
                let x = CGFloat(rx) * size.width
                let y = CGFloat(ry) * size.height
                let side: CGFloat = (i & 3) == 0 ? 1.5 : 1.0
                ctx.fill(
                    Path(CGRect(x: x, y: y, width: side, height: side)),
                    with: .color((i & 1) == 0 ? lightSpeck : darkSpeck)
                )
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
    }
}

/// Native macOS behind-window frosted backdrop for translucent Paper & Blackboard surfaces.
struct StudioVisualEffectBackdrop: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let isDark: Bool

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .behindWindow
        view.state = .active
        view.material = material
        view.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.blendingMode = .behindWindow
        nsView.state = .active
        nsView.material = material
        nsView.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
    }
}

/// Crisp monospaced ink/chalk stamp badge (`NEW PB`, `TIME 30S`, `BLIND`, `STRICT`).
struct StudioStampBadge: View {
    let text: String
    let tint: Color

    var body: some View {
        Text(text)
            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
            .tracking(0.5)
            .foregroundStyle(tint)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(tint.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(tint.opacity(0.45), lineWidth: 0.75)
                    )
            )
    }
}

/// Full-width precision horizontal drafting tick-mark ruler with segmented chalk/mineral proportional bar.
struct DraftingRulerMeter: View {
    struct Segment: Identifiable, Sendable {
        let id: String
        let fraction: Double
        let color: Color
    }

    let segments: [Segment]
    let palette: StudioPalette
    var tickCount: Int = 56

    var body: some View {
        VStack(spacing: 4) {
            Canvas { ctx, size in
                guard tickCount > 1 else { return }
                let step = size.width / CGFloat(tickCount)
                for i in 0...tickCount {
                    let x = CGFloat(i) * step
                    let isMajor = i % 8 == 0
                    let h: CGFloat = isMajor ? 8 : 4.5
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: size.height - h))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    ctx.stroke(
                        path,
                        with: .color(palette.inkPrimary.opacity(isMajor ? 0.30 : 0.13)),
                        style: StrokeStyle(lineWidth: isMajor ? 1.0 : 0.7)
                    )
                }
            }
            .frame(height: 9)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(palette.surfaceSubtle)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                                .strokeBorder(palette.hairline, lineWidth: 0.7)
                        )

                    HStack(spacing: 1.5) {
                        ForEach(segments) { seg in
                            if seg.fraction > 0.002 {
                                Rectangle()
                                    .fill(seg.color)
                                    .frame(width: max(3, geo.size.width * CGFloat(min(1.0, seg.fraction))))
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 2.5, style: .continuous))
                    .animation(.easeOut(duration: 0.12), value: segments.map(\.fraction))
                }
            }
            .frame(height: 7.5)
        }
    }
}

/// Joined ink/chalk-bordered segmented control (`Time | Words | Quote | Zen`).
struct StudioSegmentedControl<Item: Identifiable & Hashable>: View {
    let items: [Item]
    @Binding var selection: Item
    let title: (Item) -> String
    let palette: StudioPalette
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                let active = selection == item
                Button {
                    withAnimation(.easeOut(duration: 0.16)) {
                        selection = item
                    }
                } label: {
                    Text(title(item))
                        .font(.system(size: compact ? 10.5 : 11.5, weight: active ? .semibold : .regular))
                        .foregroundStyle(active ? palette.ctaInk : palette.inkSecondary)
                        .padding(.horizontal, compact ? 9.5 : 12.5)
                        .padding(.vertical, compact ? 4.5 : 5.5)
                        .background(active ? palette.ctaFill : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if idx < items.count - 1 {
                    Rectangle()
                        .fill(palette.hairlineStrong)
                        .frame(width: 0.75)
                }
            }
        }
        .background(palette.surfaceElevated.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(palette.hairlineStrong, lineWidth: 0.85)
        )
        .fixedSize(horizontal: true, vertical: true)
    }
}

/// Precision Paper & Blackboard drafting slider with hairline ticks, ochre fill, and live readout.
struct StudioDraftingSlider: View {
    let title: String
    @Binding var value: Double
    let palette: StudioPalette
    var range: ClosedRange<Double> = 0.0...1.0
    var stepCount: Int = 50
    var defaultValue: Double? = 1.0
    var leadingLabel: String = "MATTE"
    var trailingLabel: String = "FROSTED"
    var valueFormatter: ((Double) -> String)? = nil
    var compact: Bool = false

    @State private var isDragging = false

    private var normalized: Double {
        let span = max(0.0001, range.upperBound - range.lowerBound)
        return min(1.0, max(0.0, (value - range.lowerBound) / span))
    }

    private var formattedValue: String {
        if let valueFormatter { return valueFormatter(value) }
        return "\(Int((normalized * 100).rounded()))%"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 5 : 7) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title)
                    .font(.system(size: compact ? 11 : 11.5, weight: .medium))
                    .foregroundStyle(palette.inkSecondary)

                Spacer()

                if let defaultValue, abs(value - defaultValue) > (range.upperBound - range.lowerBound) * 0.015 {
                    Button {
                        withAnimation(.easeOut(duration: 0.14)) {
                            value = defaultValue
                        }
                    } label: {
                        Text("Reset")
                            .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(palette.inkTertiary)
                    }
                    .buttonStyle(.plain)
                }

                Text(formattedValue)
                    .font(.system(size: compact ? 10.5 : 11, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(palette.inkPrimary)
                    .frame(minWidth: 34, alignment: .trailing)
            }

            GeometryReader { geo in
                let thumbDiameter: CGFloat = compact ? 12 : 13.5
                let usableWidth = max(1, geo.size.width - thumbDiameter)
                let fillWidth = thumbDiameter * 0.5 + usableWidth * CGFloat(normalized)
                let thumbX = usableWidth * CGFloat(normalized)

                ZStack(alignment: .leading) {
                    Canvas { ctx, sz in
                        let ticks = 10
                        for i in 0...ticks {
                            let frac = CGFloat(i) / CGFloat(ticks)
                            let x = thumbDiameter * 0.5 + usableWidth * frac
                            let major = (i == 0 || i == 5 || i == 10)
                            let tickH: CGFloat = major ? 5.5 : 3.5
                            var p = Path()
                            p.move(to: CGPoint(x: x, y: sz.height - tickH))
                            p.addLine(to: CGPoint(x: x, y: sz.height))
                            ctx.stroke(
                                p,
                                with: .color(palette.inkPrimary.opacity(major ? 0.26 : 0.12)),
                                style: StrokeStyle(lineWidth: major ? 0.9 : 0.7)
                            )
                        }
                    }
                    .frame(height: compact ? 20 : 22)

                    Capsule(style: .continuous)
                        .fill(palette.hairline)
                        .frame(height: 3)
                        .offset(y: -2)

                    Capsule(style: .continuous)
                        .fill(palette.amber)
                        .frame(width: max(3, fillWidth), height: 3)
                        .offset(y: -2)

                    Circle()
                        .fill(palette.surfaceElevated)
                        .frame(width: thumbDiameter, height: thumbDiameter)
                        .overlay(
                            Circle()
                                .strokeBorder(isDragging ? palette.amber : palette.inkPrimary, lineWidth: 1.5)
                        )
                        .shadow(color: Color.black.opacity(palette.isDark ? 0.45 : 0.16), radius: 3, y: 1)
                        .scaleEffect(isDragging ? 1.12 : 1.0)
                        .offset(x: thumbX, y: -2)
                        .animation(.easeOut(duration: 0.10), value: isDragging)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            isDragging = true
                            let raw = min(1.0, max(0.0, Double((drag.location.x - thumbDiameter * 0.5) / usableWidth)))
                            let steps = Double(max(1, stepCount))
                            let quantizedNorm = (raw * steps).rounded() / steps
                            let next = range.lowerBound + quantizedNorm * (range.upperBound - range.lowerBound)
                            if next != value {
                                value = next
                            }
                        }
                        .onEnded { _ in
                            isDragging = false
                        }
                )
            }
            .frame(height: compact ? 20 : 22)

            if !compact {
                HStack {
                    Text(leadingLabel)
                    Spacer()
                    Text(trailingLabel)
                }
                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                .tracking(0.9)
                .foregroundStyle(palette.inkTertiary)
            }
        }
        .padding(.horizontal, compact ? 10 : 12)
        .padding(.vertical, compact ? 8 : 10)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(palette.surfaceSubtle)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 0.75)
                )
        )
    }
}
