import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Pure CoreGraphics Retina .icns generator for Cadence (zero iconutil/sips dependency).
func drawIcon(size: Int) -> Data? {
    let s = CGFloat(size)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }

    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    // macOS Squircle Base
    let pad = s * 0.085
    let rect = CGRect(x: pad, y: pad, width: s - pad * 2, height: s - pad * 2)
    let cornerR = rect.width * 0.225
    let squircle = CGPath(roundedRect: rect, cornerWidth: cornerR, cornerHeight: cornerR, transform: nil)

    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    // Deep Slate-Obsidian Gradient
    let bgColors = [
        CGColor(red: 0.05, green: 0.075, blue: 0.125, alpha: 1.0),
        CGColor(red: 0.075, green: 0.105, blue: 0.165, alpha: 1.0),
        CGColor(red: 0.03, green: 0.042, blue: 0.075, alpha: 1.0)
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.52, 1.0]) {
        ctx.drawLinearGradient(
            grad,
            start: CGPoint(x: rect.minX, y: rect.maxY),
            end: CGPoint(x: rect.maxX, y: rect.minY),
            options: []
        )
    }

    // Soft Glacial & Amber Ambient Blooms
    if let bloom1 = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            CGColor(red: 0.56, green: 0.80, blue: 0.96, alpha: 0.34),
            CGColor(red: 0.56, green: 0.80, blue: 0.96, alpha: 0.0)
        ] as CFArray,
        locations: [0.0, 1.0]
    ) {
        ctx.drawRadialGradient(
            bloom1,
            startCenter: CGPoint(x: s * 0.32, y: s * 0.72),
            startRadius: 0,
            endCenter: CGPoint(x: s * 0.32, y: s * 0.72),
            endRadius: s * 0.52,
            options: []
        )
    }

    if let bloom2 = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            CGColor(red: 0.96, green: 0.74, blue: 0.44, alpha: 0.24),
            CGColor(red: 0.96, green: 0.74, blue: 0.44, alpha: 0.0)
        ] as CFArray,
        locations: [0.0, 1.0]
    ) {
        ctx.drawRadialGradient(
            bloom2,
            startCenter: CGPoint(x: s * 0.74, y: s * 0.28),
            startRadius: 0,
            endCenter: CGPoint(x: s * 0.74, y: s * 0.28),
            endRadius: s * 0.42,
            options: []
        )
    }

    // Sculpted Floating Liquid Glass Keycap (outer bevel + inner top-dish)
    let capW = s * 0.54
    let capRect = CGRect(x: (s - capW) / 2, y: (s - capW) / 2, width: capW, height: capW)
    let capPath = CGPath(roundedRect: capRect, cornerWidth: capW * 0.24, cornerHeight: capW * 0.24, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.02), blur: s * 0.06, color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.55))
    ctx.addPath(capPath)
    ctx.setFillColor(CGColor(red: 0.10, green: 0.135, blue: 0.20, alpha: 0.88))
    ctx.fillPath()
    ctx.restoreGState()

    // Specular rim on keycap
    ctx.addPath(capPath)
    ctx.setStrokeColor(CGColor(red: 0.85, green: 0.93, blue: 1.0, alpha: 0.35))
    ctx.setLineWidth(max(1.0, s * 0.010))
    ctx.strokePath()

    // Inner recessed keycap dish
    let dishInset = capW * 0.12
    let dishRect = capRect.insetBy(dx: dishInset, dy: dishInset).offsetBy(dx: 0, dy: s * 0.012)
    let dishPath = CGPath(roundedRect: dishRect, cornerWidth: dishRect.width * 0.22, cornerHeight: dishRect.width * 0.22, transform: nil)
    ctx.saveGState()
    ctx.addPath(dishPath)
    ctx.clip()
    if let dishGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            CGColor(red: 0.16, green: 0.21, blue: 0.30, alpha: 0.92),
            CGColor(red: 0.08, green: 0.11, blue: 0.17, alpha: 0.95)
        ] as CFArray,
        locations: [0.0, 1.0]
    ) {
        ctx.drawLinearGradient(
            dishGrad,
            start: CGPoint(x: dishRect.minX, y: dishRect.maxY),
            end: CGPoint(x: dishRect.maxX, y: dishRect.minY),
            options: []
        )
    }
    ctx.restoreGState()

    // Luminous Horological Caret Beam + Cadence Pulse Dots inside the keycap
    let beamW = max(2.0, s * 0.042)
    let beamH = s * 0.21
    let beamRect = CGRect(x: s * 0.44 - beamW / 2, y: s * 0.50 - beamH / 2 + s * 0.01, width: beamW, height: beamH)
    let beamPath = CGPath(roundedRect: beamRect, cornerWidth: beamW / 2, cornerHeight: beamW / 2, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.045, color: CGColor(red: 0.56, green: 0.82, blue: 0.98, alpha: 0.95))
    ctx.addPath(beamPath)
    ctx.setFillColor(CGColor(red: 0.92, green: 0.97, blue: 1.0, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // Warm Golden Cadence Trailing Dot (echoing Monkeytype + Horology)
    let dotR = s * 0.036
    let dotRect = CGRect(x: s * 0.57 - dotR, y: s * 0.43 - dotR, width: dotR * 2, height: dotR * 2)
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.03, color: CGColor(red: 0.96, green: 0.74, blue: 0.44, alpha: 0.9))
    ctx.setFillColor(CGColor(red: 0.96, green: 0.76, blue: 0.46, alpha: 1.0))
    ctx.fillEllipse(in: dotRect)
    ctx.restoreGState()

    ctx.restoreGState()

    // Outer Squircle Specular Hairline
    ctx.addPath(squircle)
    ctx.setStrokeColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.22))
    ctx.setLineWidth(max(1.0, s * 0.008))
    ctx.strokePath()

    guard let image = ctx.makeImage() else { return nil }
    let out = NSMutableData()
    guard let dest = CGImageDestinationCreateWithData(out, UTType.png.identifier as CFString, 1, nil) else {
        return nil
    }
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else { return nil }
    return out as Data
}

func makeICNS(outputPath: String) throws {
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
    for (typeCode, size) in entries {
        guard let png = drawIcon(size: size) else { continue }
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
    print("Generated native ICNS (\(icns.count) bytes) at \(outputPath)")
}

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: swift generate_icon.swift <output.icns>\n", stderr)
    exit(1)
}
try makeICNS(outputPath: CommandLine.arguments[1])
