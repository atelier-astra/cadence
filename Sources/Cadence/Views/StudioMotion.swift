import SwiftUI

// =============================================================================
// Atelier Astra Motion Primitives — Strict 0% Idle CPU Contract
// Every TimelineView mounts ONLY while actively needed and respects both
// macOS Reduce Motion and the user's in-app Subtle Motion setting.
// =============================================================================

/// Traveling hairline border beam for active states (open ⌘K Command Palette, active sessions).
/// Unmounts completely when `active == false`, `enabled == false`, or `Reduce Motion` is enabled.
struct StudioBorderBeamModifier: ViewModifier {
    let active: Bool
    let enabled: Bool
    let cornerRadius: CGFloat
    let tint: Color
    let secondaryTint: Color
    let lineWidth: CGFloat
    let duration: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.overlay {
            if active && enabled && !reduceMotion {
                TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { context in
                    let angle = (context.date.timeIntervalSinceReferenceDate / max(0.8, duration))
                        .truncatingRemainder(dividingBy: 1.0) * 360.0

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            AngularGradient(
                                stops: [
                                    .init(color: .clear, location: 0.00),
                                    .init(color: .clear, location: 0.70),
                                    .init(color: secondaryTint.opacity(0.42), location: 0.84),
                                    .init(color: tint.opacity(0.95), location: 0.94),
                                    .init(color: .clear, location: 1.00)
                                ],
                                center: .center,
                                angle: .degrees(angle)
                            ),
                            lineWidth: lineWidth
                        )
                }
                .allowsHitTesting(false)
            }
        }
    }
}

extension View {
    func studioBorderBeam(
        active: Bool,
        enabled: Bool,
        cornerRadius: CGFloat = 10,
        tint: Color,
        secondaryTint: Color,
        lineWidth: CGFloat = 1.25,
        duration: Double = 2.6
    ) -> some View {
        modifier(
            StudioBorderBeamModifier(
                active: active,
                enabled: enabled,
                cornerRadius: cornerRadius,
                tint: tint,
                secondaryTint: secondaryTint,
                lineWidth: lineWidth,
                duration: duration
            )
        )
    }

    /// Event-driven numeric rolling transition (0% idle CPU).
    func studioNumericRoll<V: Equatable>(value: V, enabled: Bool) -> some View {
        self
            .contentTransition(enabled ? .numericText() : .identity)
            .animation(enabled ? .snappy(duration: 0.24, extraBounce: 0.0) : nil, value: value)
    }
}
