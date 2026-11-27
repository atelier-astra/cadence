import AppKit
import SwiftUI

/// Sculptural directional top-lit Liquid Glass surface matching the Solstice Horology aesthetic.
struct LiquidGlassCard<S: InsettableShape>: ViewModifier {
    let shape: S
    let tint: Color
    let fillOpacity: Double
    let specularStrength: Double

    func body(content: Content) -> some View {
        content
            .background(
                shape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(fillOpacity * 0.48),
                                Color.black.opacity(fillOpacity)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        shape
                            .strokeBorder(
                                LinearGradient(
                                    stops: [
                                        .init(color: Color.white.opacity(0.32 * specularStrength), location: 0.0),
                                        .init(color: tint.opacity(0.18 * specularStrength), location: 0.30),
                                        .init(color: Color.white.opacity(0.04 * specularStrength), location: 0.70),
                                        .init(color: tint.opacity(0.18 * specularStrength), location: 1.0)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.95
                            )
                    )
            )
    }
}

extension View {
    func liquidGlass<S: InsettableShape>(
        in shape: S,
        tint: Color = .white,
        fillOpacity: Double = 0.24,
        specularStrength: Double = 1.0
    ) -> some View {
        modifier(
            LiquidGlassCard(
                shape: shape,
                tint: tint,
                fillOpacity: fillOpacity,
                specularStrength: specularStrength
            )
        )
    }
}

struct VisualEffectBlur: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.state = .active
    }
}

/// Living 60fps Atelier Liquid Glass backdrop with volumetric light shafts, gentle aurora ribbons,
/// and subtle starlight motes that respond softly to typing cadence.
struct CadenceBackdropView: View {
    let theme: CadenceTheme
    let isTranslucentGlass: Bool
    let backdropOpacity: Double
    let desktopBlurEnabled: Bool
    let keystrokePulse: Double
    let liveWPM: Double

    var body: some View {
        let effectiveAlpha = isTranslucentGlass ? backdropOpacity : 1.0
        let cadenceEnergy = min(1.0, (liveWPM / 120.0) * 0.55 + keystrokePulse * 0.45)

        ZStack {
            if isTranslucentGlass && desktopBlurEnabled {
                VisualEffectBlur(material: .hudWindow, blendingMode: .behindWindow)
                    .ignoresSafeArea()
            }

            // Deep layered atmospheric gradient
            LinearGradient(
                colors: [
                    theme.baseTop.opacity(effectiveAlpha),
                    theme.baseMid.opacity(effectiveAlpha * 0.97),
                    theme.baseBottom.opacity(effectiveAlpha)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Living 60fps procedural volumetric light & subtle floating dust/aurora
            TimelineView(.animation(minimumInterval: 1.0 / 45.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    drawLivingAtmosphere(
                        ctx: &ctx,
                        size: size,
                        time: t,
                        alpha: max(0.32, effectiveAlpha),
                        energy: cadenceEnergy
                    )
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            // Soft peripheral optical vignette for deep stage focus
            RadialGradient(
                colors: [.clear, Color.black.opacity(0.32 * effectiveAlpha)],
                center: .center,
                startRadius: 220,
                endRadius: 680
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    private func drawLivingAtmosphere(
        ctx: inout GraphicsContext,
        size: CGSize,
        time: Double,
        alpha: Double,
        energy: Double
    ) {
        let w = size.width
        let h = size.height

        // 1. Drifting dual ambient nebula blooms
        let driftX1 = CGFloat(sin(time * 0.14) * 34)
        let driftY1 = CGFloat(cos(time * 0.11) * 24)
        let c1 = CGPoint(x: w * 0.22 + driftX1, y: h * 0.20 + driftY1)
        let r1 = max(w, h) * 0.52
        ctx.fill(
            Path(ellipseIn: CGRect(x: c1.x - r1, y: c1.y - r1, width: r1 * 2, height: r1 * 2)),
            with: .radialGradient(
                Gradient(colors: [
                    theme.accent.opacity((0.15 + energy * 0.07) * alpha),
                    theme.accent.opacity(0.0)
                ]),
                center: c1,
                startRadius: 10,
                endRadius: r1
            )
        )

        let driftX2 = CGFloat(cos(time * 0.12) * 38)
        let driftY2 = CGFloat(sin(time * 0.09) * 26)
        let c2 = CGPoint(x: w * 0.80 + driftX2, y: h * 0.78 + driftY2)
        let r2 = max(w, h) * 0.46
        ctx.fill(
            Path(ellipseIn: CGRect(x: c2.x - r2, y: c2.y - r2, width: r2 * 2, height: r2 * 2)),
            with: .radialGradient(
                Gradient(colors: [
                    theme.secondaryAccent.opacity((0.12 + energy * 0.05) * alpha),
                    theme.secondaryAccent.opacity(0.0)
                ]),
                center: c2,
                startRadius: 10,
                endRadius: r2
            )
        )

        // 2. Whisper-quiet silk aurora wave ribbon behind the stage
        var ribbon = Path()
        let baseY = h * 0.46
        ribbon.move(to: CGPoint(x: 0, y: baseY))
        let steps = 28
        for i in 0...steps {
            let u = Double(i) / Double(steps)
            let x = CGFloat(u) * w
            let wave1 = sin(u * .pi * 2.2 + time * 0.26) * (24.0 + energy * 10.0)
            let wave2 = cos(u * .pi * 3.6 - time * 0.19) * 12.0
            ribbon.addLine(to: CGPoint(x: x, y: baseY + CGFloat(wave1 + wave2)))
        }
        ctx.stroke(
            ribbon,
            with: .linearGradient(
                Gradient(colors: [
                    theme.accent.opacity(0.0),
                    theme.accent.opacity((0.14 + energy * 0.08) * alpha),
                    theme.secondaryAccent.opacity((0.12 + energy * 0.06) * alpha),
                    theme.secondaryAccent.opacity(0.0)
                ]),
                startPoint: CGPoint(x: 0, y: baseY),
                endPoint: CGPoint(x: w, y: baseY)
            ),
            style: StrokeStyle(lineWidth: 26, lineCap: .round, lineJoin: .round)
        )

        // 3. Delicate diagonal glass light shafts
        for idx in 0..<3 {
            let frac = 0.22 + Double(idx) * 0.28 + sin(time * 0.08 + Double(idx)) * 0.03
            let topX = CGFloat(frac) * w
            var beam = Path()
            beam.move(to: CGPoint(x: topX - 50, y: 0))
            beam.addLine(to: CGPoint(x: topX + 35, y: 0))
            beam.addLine(to: CGPoint(x: topX - 110, y: h))
            beam.addLine(to: CGPoint(x: topX - 210, y: h))
            beam.closeSubpath()
            ctx.fill(
                beam,
                with: .linearGradient(
                    Gradient(colors: [
                        Color.white.opacity(0.032 * alpha),
                        Color.white.opacity(0.008 * alpha),
                        Color.clear
                    ]),
                    startPoint: CGPoint(x: topX, y: 0),
                    endPoint: CGPoint(x: topX - 140, y: h)
                )
            )
        }

        // 4. Fine ambient luminous dust motes / starlight (24 slow particles)
        for i in 0..<24 {
            let seed = Double(i) * 1.6180339
            let px = CGFloat((seed * 73.13 + time * (0.004 + Double(i % 3) * 0.002)).truncatingRemainder(dividingBy: 1.0)) * w
            let rawY = (seed * 41.7 + time * (0.006 + Double(i % 4) * 0.002)).truncatingRemainder(dividingBy: 1.0)
            let py = CGFloat(1.0 - rawY) * h
            let twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(time * 1.1 + seed * 9.0))
            let radius = CGFloat(0.9 + Double(i % 3) * 0.45)
            let color = (i % 3 == 0 ? theme.accent : (i % 3 == 1 ? theme.secondaryAccent : Color.white))
            ctx.fill(
                Path(ellipseIn: CGRect(x: px - radius, y: py - radius, width: radius * 2, height: radius * 2)),
                with: .color(color.opacity(0.28 * twinkle * alpha))
            )
        }
    }
}

/// Silky click-and-drag Liquid Glass micro-scrubber for switch volume.
struct LiquidGlassScrubber: View {
    let value: Double
    let isMuted: Bool
    let accent: Color
    let onChange: (Double) -> Void

    @State private var isHovering = false
    @State private var isDragging = false

    private var effective: Double {
        isMuted ? 0 : min(1, max(0, value))
    }

    var body: some View {
        GeometryReader { geo in
            let w = max(1, geo.size.width)
            let fillW = w * CGFloat(effective)
            let thumb: CGFloat = (isDragging || isHovering) ? 10 : 8

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.14))
                    .frame(height: 3.5)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.72), accent, Color.white.opacity(0.95)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, fillW), height: 3.5)
                    .shadow(color: accent.opacity(isMuted ? 0 : 0.65), radius: 4)

                Circle()
                    .fill(Color.white.opacity(isMuted ? 0.55 : 0.96))
                    .frame(width: thumb, height: thumb)
                    .shadow(color: accent.opacity(isMuted ? 0 : 0.65), radius: 4)
                    .offset(x: min(max(0, fillW - thumb / 2), w - thumb))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        isDragging = true
                        onChange(min(1, max(0, Double(g.location.x / w))))
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )
            .onHover { hovering in
                withAnimation(.easeOut(duration: 0.14)) {
                    isHovering = hovering
                }
            }
        }
        .frame(height: 18)
    }
}
