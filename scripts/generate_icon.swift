import AppKit
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: swift generate_icon.swift <output_icns_path>\n", stderr)
    exit(1)
}

let outputPath = CommandLine.arguments[1]

func renderIconPNG(dimension: Int) -> Data? {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: dimension,
        pixelsHigh: dimension,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        return nil
    }

    NSGraphicsContext.saveGraphicsState()
    guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else {
        NSGraphicsContext.restoreGraphicsState()
        return nil
    }
    NSGraphicsContext.current = ctx
    let scale = CGFloat(dimension) / 1024.0
    ctx.cgContext.scaleBy(x: scale, y: scale)

    // Background rounded squircle with sleek dark indigo-charcoal gradient
    let bgRect = NSRect(x: 64, y: 64, width: 896, height: 896)
    let bgPath = NSBezierPath(roundedRect: bgRect, xRadius: 200, yRadius: 200)
    let gradient = NSGradient(
        starting: NSColor(red: 0.17, green: 0.19, blue: 0.27, alpha: 1.0),
        ending: NSColor(red: 0.08, green: 0.09, blue: 0.13, alpha: 1.0)
    )
    gradient?.draw(in: bgPath, angle: -65)

    // Subtle glowing border
    NSColor(red: 0.32, green: 0.82, blue: 1.0, alpha: 0.45).setStroke()
    bgPath.lineWidth = 10
    bgPath.stroke()

    // Cat ears
    let leftEar = NSBezierPath()
    leftEar.move(to: NSPoint(x: 255, y: 580))
    leftEar.line(to: NSPoint(x: 245, y: 815))
    leftEar.line(to: NSPoint(x: 425, y: 715))
    leftEar.close()

    let rightEar = NSBezierPath()
    rightEar.move(to: NSPoint(x: 769, y: 580))
    rightEar.line(to: NSPoint(x: 779, y: 815))
    rightEar.line(to: NSPoint(x: 599, y: 715))
    rightEar.close()

    let coatColor = NSColor(red: 0.12, green: 0.13, blue: 0.16, alpha: 1.0)
    let outlineColor = NSColor(red: 0.03, green: 0.03, blue: 0.05, alpha: 1.0)

    coatColor.setFill()
    leftEar.fill()
    rightEar.fill()
    outlineColor.setStroke()
    leftEar.lineWidth = 14
    rightEar.lineWidth = 14
    leftEar.stroke()
    rightEar.stroke()

    // Inner ears
    let innerPink = NSColor(red: 0.88, green: 0.50, blue: 0.60, alpha: 1.0)
    innerPink.setFill()
    let leftInner = NSBezierPath()
    leftInner.move(to: NSPoint(x: 285, y: 615))
    leftInner.line(to: NSPoint(x: 282, y: 750))
    leftInner.line(to: NSPoint(x: 385, y: 695))
    leftInner.close()
    leftInner.fill()

    let rightInner = NSBezierPath()
    rightInner.move(to: NSPoint(x: 739, y: 615))
    rightInner.line(to: NSPoint(x: 742, y: 750))
    rightInner.line(to: NSPoint(x: 639, y: 695))
    rightInner.close()
    rightInner.fill()

    // Cat head
    let headPath = NSBezierPath(ovalIn: NSRect(x: 222, y: 310, width: 580, height: 430))
    coatColor.setFill()
    headPath.fill()
    outlineColor.setStroke()
    headPath.lineWidth = 14
    headPath.stroke()

    // Big golden-amber eyes
    let amber = NSColor(red: 0.98, green: 0.78, blue: 0.24, alpha: 1.0)
    for cx in [395.0, 629.0] {
        let eye = NSBezierPath(ovalIn: NSRect(x: cx - 52, y: 475, width: 104, height: 112))
        amber.setFill()
        eye.fill()

        let pupil = NSBezierPath(ovalIn: NSRect(x: cx - 30, y: 495, width: 60, height: 74))
        NSColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0).setFill()
        pupil.fill()

        let shine = NSBezierPath(ovalIn: NSRect(x: cx - 22, y: 540, width: 26, height: 26))
        NSColor.white.setFill()
        shine.fill()
    }

    // Cute nose & mouth
    let nose = NSBezierPath()
    nose.move(to: NSPoint(x: 492, y: 462))
    nose.line(to: NSPoint(x: 532, y: 462))
    nose.line(to: NSPoint(x: 512, y: 438))
    nose.close()
    innerPink.setFill()
    nose.fill()

    let mouth = NSBezierPath()
    mouth.move(to: NSPoint(x: 462, y: 422))
    mouth.curve(to: NSPoint(x: 512, y: 432), controlPoint1: NSPoint(x: 478, y: 396), controlPoint2: NSPoint(x: 500, y: 400))
    mouth.curve(to: NSPoint(x: 562, y: 422), controlPoint1: NSPoint(x: 524, y: 400), controlPoint2: NSPoint(x: 546, y: 396))
    NSColor.white.withAlphaComponent(0.85).setStroke()
    mouth.lineWidth = 10
    mouth.lineCapStyle = .round
    mouth.stroke()

    // Stylized glowing mini keyboard bar at bottom
    let kbRect = NSRect(x: 200, y: 170, width: 624, height: 118)
    let kbPath = NSBezierPath(roundedRect: kbRect, xRadius: 28, yRadius: 28)
    NSColor(red: 0.14, green: 0.16, blue: 0.22, alpha: 1.0).setFill()
    kbPath.fill()
    NSColor(red: 0.32, green: 0.82, blue: 1.0, alpha: 0.85).setStroke()
    kbPath.lineWidth = 6
    kbPath.stroke()

    for row in 0..<2 {
        for col in 0..<8 {
            let kx = 232.0 + Double(col) * 71.0
            let ky = 232.0 - Double(row) * 44.0
            let key = NSBezierPath(roundedRect: NSRect(x: kx, y: ky, width: 56, height: 30), xRadius: 8, yRadius: 8)
            if (row == 0 && col == 2) || (row == 1 && col == 5) {
                NSColor(red: 0.32, green: 0.82, blue: 1.0, alpha: 1.0).setFill()
            } else {
                NSColor(red: 0.26, green: 0.29, blue: 0.38, alpha: 1.0).setFill()
            }
            key.fill()
        }
    }

    // Two cute paws resting on keyboard
    for px in [315.0, 625.0] {
        let paw = NSBezierPath(roundedRect: NSRect(x: px, y: 248, width: 100, height: 74), xRadius: 37, yRadius: 37)
        coatColor.setFill()
        paw.fill()
        outlineColor.setStroke()
        paw.lineWidth = 10
        paw.stroke()
    }

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

func bigEndianUInt32(_ value: UInt32) -> Data {
    var be = value.bigEndian
    return Data(bytes: &be, count: 4)
}

// Standard Apple ICNS PNG chunks
let entries: [(String, Int)] = [
    ("icp4", 16),
    ("icp5", 32),
    ("icp6", 64),
    ("ic07", 128),
    ("ic08", 256),
    ("ic09", 512),
    ("ic10", 1024),
    ("ic11", 32),
    ("ic12", 64),
    ("ic13", 256),
    ("ic14", 512)
]

var body = Data()
for (fourCC, dim) in entries {
    guard let png = renderIconPNG(dimension: dim) else { continue }
    body.append(contentsOf: fourCC.utf8)
    body.append(bigEndianUInt32(UInt32(8 + png.count)))
    body.append(png)
}

var icns = Data()
icns.append(contentsOf: "icns".utf8)
icns.append(bigEndianUInt32(UInt32(8 + body.count)))
icns.append(body)

try icns.write(to: URL(fileURLWithPath: outputPath))
