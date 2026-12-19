import AppKit
import CoreGraphics
import Foundation

// =============================================================================
// Atelier Astra M2 Icon Generator — Cadence
// Matte Mineral Slate squircle + Warm Chalk open keycap & vertical caret
// + single Warm Ochre cadence beat dot.
// =============================================================================

guard CommandLine.arguments.count > 1 else {
    fputs("Usage: swift generate_icon.swift <output.icns>\n", stderr)
    exit(1)
}

let outputPath = CommandLine.arguments[1]

/// Draws an open rounded-square keycap path with a clean gap at the upper-right corner,
/// creating unmistakable visual kinship with Atelier Astra's M2 studio mark family.
func openKeycapPath(rect: CGRect, cornerRadius r: CGFloat) -> CGPath {
    let p = CGMutablePath()
    let minX = rect.minX, maxX = rect.maxX
    let minY = rect.minY, maxY = rect.maxY

    // CoreGraphics y-axis points UP:
    // top = maxY, bottom = minY, upper-right gap sits between top edge (before TR curve) and right edge (below TR curve).
    let topGapEndX = maxX - r * 1.45
    let rightGapStartY = maxY - r * 1.45

    // Start on right edge just below the upper-right opening, trace clockwise down around BR -> BL -> TL -> top edge
    p.move(to: CGPoint(x: maxX, y: rightGapStartY))
    // Right edge down to bottom-right corner
    p.addLine(to: CGPoint(x: maxX, y: minY + r))
    p.addArc(tangent1End: CGPoint(x: maxX, y: minY), tangent2End: CGPoint(x: maxX - r, y: minY), radius: r)
    // Bottom edge to bottom-left corner
    p.addLine(to: CGPoint(x: minX + r, y: minY))
    p.addArc(tangent1End: CGPoint(x: minX, y: minY), tangent2End: CGPoint(x: minX, y: minY + r), radius: r)
    // Left edge up to top-left corner
    p.addLine(to: CGPoint(x: minX, y: maxY - r))
    p.addArc(tangent1End: CGPoint(x: minX, y: maxY), tangent2End: CGPoint(x: minX + r, y: maxY), radius: r)
    // Top edge stopping before upper-right gap
    p.addLine(to: CGPoint(x: topGapEndX, y: maxY))

    return p
}

func renderIcon(pixelSize: Int) -> Data? {
    let size = CGFloat(pixelSize)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .calibratedRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }

    guard let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    let cs = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    func srgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
        CGColor(colorSpace: cs, components: [r, g, b, a]) ?? CGColor(red: r, green: g, blue: b, alpha: a)
    }

    // Standard macOS Big Sur / Sequoia / Tahoe squircle inset
    let margin = size * 0.092
    let cardRect = CGRect(x: margin, y: margin, width: size - margin * 2, height: size - margin * 2)
    let side = cardRect.width
    let cr = side * 0.225
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: cr, cornerHeight: cr, transform: nil)

    // Soft outer Dock drop shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -size * 0.018),
        blur: size * 0.038,
        color: srgb(0, 0, 0, 0.42)
    )
    ctx.addPath(cardPath)
    ctx.setFillColor(srgb(0.094, 0.106, 0.102))
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to squircle
    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.clip()

    // Matte Mineral Blackboard vertical light falloff (#202423 -> #181B1A -> #121514)
    if let slateGrad = CGGradient(
        colorsSpace: cs,
        colors: [
            srgb(0.125, 0.141, 0.137),
            srgb(0.094, 0.106, 0.102),
            srgb(0.072, 0.082, 0.079)
        ] as CFArray,
        locations: [0, 0.52, 1]
    ) {
        ctx.drawLinearGradient(
            slateGrad,
            start: CGPoint(x: cardRect.midX, y: cardRect.maxY),
            end: CGPoint(x: cardRect.midX, y: cardRect.minY),
            options: []
        )
    }

    // Subtle procedural matte chalkboard grain (skipped on tiny 16-32px icons to stay ultra-crisp)
    if pixelSize >= 64 {
        var state: UInt64 = 0x517C_C1B7_2722_0A95
        func nextRand() -> CGFloat {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return CGFloat((state >> 33) & 0xFFFF) / 65535.0
        }
        let grainCount = Int(min(9_000, side * 11))
        for _ in 0..<grainCount {
            let x = cardRect.minX + nextRand() * side
            let y = cardRect.minY + nextRand() * side
            let bright = nextRand() > 0.5
            ctx.setFillColor(bright ? srgb(0.96, 0.94, 0.90, 0.028) : srgb(0.04, 0.05, 0.04, 0.042))
            let d: CGFloat = (side >= 256 && nextRand() > 0.86) ? 1.8 : 1.1
            ctx.fill(CGRect(x: x, y: y, width: d, height: d))
        }
    }

    // M2 Cadence Mark:
    // 1. Open architectural keycap frame in warm chalk (#F1EDE4)
    let keycapSide = side * 0.52
    let strokeScale: CGFloat = pixelSize <= 32 ? 0.088 : 0.064
    let strokeW = max(1.4, side * strokeScale)
    let keycapRect = CGRect(
        x: cardRect.midX - keycapSide * 0.5 - side * 0.008,
        y: cardRect.midY - keycapSide * 0.5 - side * 0.008,
        width: keycapSide,
        height: keycapSide
    )
    let keycapCorner = keycapSide * 0.24

    ctx.saveGState()
    if pixelSize >= 128 {
        ctx.setShadow(
            offset: CGSize(width: 0, height: -strokeW * 0.14),
            blur: strokeW * 0.32,
            color: srgb(0, 0, 0, 0.42)
        )
    }
    ctx.setStrokeColor(srgb(0.945, 0.929, 0.894))
    ctx.setLineWidth(strokeW)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.addPath(openKeycapPath(rect: keycapRect, cornerRadius: keycapCorner))
    ctx.strokePath()

    // 2. Crisp vertical typing caret stroke centered inside keycap (warm chalk #F1EDE4)
    let caretX = keycapRect.midX
    let caretHalfH = keycapSide * 0.23
    ctx.move(to: CGPoint(x: caretX, y: keycapRect.midY - caretHalfH))
    ctx.addLine(to: CGPoint(x: caretX, y: keycapRect.midY + caretHalfH))
    ctx.strokePath()
    ctx.restoreGState()

    // 3. Single warm ochre cadence beat dot (#E5B567) nestled cleanly in the upper-right opening
    let dotR = max(1.3, strokeW * 0.86)
    let dotCenter = CGPoint(
        x: keycapRect.maxX - keycapCorner * 0.22,
        y: keycapRect.maxY - keycapCorner * 0.22
    )
    ctx.saveGState()
    if pixelSize >= 128 {
        ctx.setShadow(
            offset: CGSize(width: 0, height: -strokeW * 0.14),
            blur: strokeW * 0.34,
            color: srgb(0, 0, 0, 0.44)
        )
    }
    ctx.setFillColor(srgb(0.898, 0.710, 0.404))
    ctx.fillEllipse(in: CGRect(x: dotCenter.x - dotR, y: dotCenter.y - dotR, width: dotR * 2, height: dotR * 2))
    ctx.restoreGState()

    // Subtle matte specular squircle catchlight rim
    ctx.addPath(cardPath)
    ctx.setStrokeColor(srgb(0.96, 0.94, 0.90, 0.12))
    ctx.setLineWidth(max(1.0, side * 0.006))
    ctx.strokePath()

    ctx.restoreGState()

    return rep.representation(using: .png, properties: [:])
}

let entries: [(String, Int)] = [
    ("icp4", 16),
    ("icp5", 32),
    ("icp6", 64),
    ("ic07", 128),
    ("ic08", 256),
    ("ic09", 512),
    ("ic10", 1024)
]

var body = Data()
for (typeCode, px) in entries {
    guard let png = renderIcon(pixelSize: px) else { continue }
    body.append(typeCode.data(using: .ascii)!)
    var chunkLen = UInt32(8 + png.count).bigEndian
    body.append(Data(bytes: &chunkLen, count: 4))
    body.append(png)
}

var icns = Data("icns".utf8)
var totalLen = UInt32(8 + body.count).bigEndian
icns.append(Data(bytes: &totalLen, count: 4))
icns.append(body)

try icns.write(to: URL(fileURLWithPath: outputPath), options: .atomic)
print("Generated Cadence M2 AppIcon.icns (\(icns.count) bytes) at \(outputPath)")
