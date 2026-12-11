import AppKit
import Foundation

private extension NSColor {
    convenience init(rgb: UInt32, alpha: CGFloat = 1) {
        self.init(
            calibratedRed: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: alpha
        )
    }
}

let size = 1024
let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: size,
    pixelsHigh: size,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!
NSGraphicsContext.saveGraphicsState()
let graphics = NSGraphicsContext(bitmapImageRep: bitmap)!
NSGraphicsContext.current = graphics
graphics.imageInterpolation = .high
let context = graphics.cgContext
context.setAllowsAntialiasing(true)
context.setShouldAntialias(true)

let bounds = CGRect(x: 18, y: 18, width: 988, height: 988)
let iconShape = NSBezierPath(roundedRect: bounds, xRadius: 220, yRadius: 220)
NSGradient(colors: [NSColor(rgb: 0x142E3B), NSColor(rgb: 0x08151C)])!.draw(in: iconShape, angle: 55)

// Faint circuit traces frame the broom without competing with its silhouette.
let traceColor = NSColor(rgb: 0x50CBB3, alpha: 0.23)
for (start, bend, end) in [
    (CGPoint(x: 122, y: 740), CGPoint(x: 238, y: 740), CGPoint(x: 238, y: 824)),
    (CGPoint(x: 122, y: 740), CGPoint(x: 122, y: 654), CGPoint(x: 204, y: 654)),
    (CGPoint(x: 900, y: 325), CGPoint(x: 796, y: 325), CGPoint(x: 796, y: 238)),
    (CGPoint(x: 900, y: 325), CGPoint(x: 900, y: 410), CGPoint(x: 812, y: 410)),
    (CGPoint(x: 690, y: 894), CGPoint(x: 690, y: 824), CGPoint(x: 776, y: 824)),
    (CGPoint(x: 322, y: 120), CGPoint(x: 322, y: 190), CGPoint(x: 238, y: 190)),
] {
    let path = NSBezierPath()
    path.move(to: start); path.line(to: bend); path.line(to: end)
    path.lineWidth = 8; path.lineCapStyle = .round; path.lineJoinStyle = .round
    traceColor.setStroke(); path.stroke()
    NSColor(rgb: 0x71E8BD, alpha: 0.58).setFill()
    NSBezierPath(ovalIn: CGRect(x: end.x - 8, y: end.y - 8, width: 16, height: 16)).fill()
}

// A soft glow gives the tool a little depth against the board.
NSColor(rgb: 0x42D6AD, alpha: 0.10).setFill()
NSBezierPath(ovalIn: CGRect(x: 172, y: 170, width: 690, height: 690)).fill()

context.saveGState()
context.translateBy(x: 408, y: 288)
context.rotate(by: -37 * .pi / 180)

let handle = NSBezierPath(roundedRect: CGRect(x: -24, y: 14, width: 48, height: 486), xRadius: 24, yRadius: 24)
NSGradient(colors: [NSColor(rgb: 0xA0FFE0), NSColor(rgb: 0x39BEA4)])!.draw(in: handle, angle: 90)
NSColor(rgb: 0xD3FFF0, alpha: 0.72).setStroke()
handle.lineWidth = 5; handle.stroke()

NSColor(rgb: 0xB9FFE8).setFill()
NSBezierPath(roundedRect: CGRect(x: -18, y: 462, width: 36, height: 76), xRadius: 18, yRadius: 18).fill()
NSColor(rgb: 0x397A75).setFill()
NSBezierPath(roundedRect: CGRect(x: -34, y: 22, width: 68, height: 42), xRadius: 12, yRadius: 12).fill()

let bristles = NSBezierPath()
bristles.move(to: CGPoint(x: -30, y: 26))
bristles.line(to: CGPoint(x: 30, y: 26))
bristles.line(to: CGPoint(x: 104, y: -108))
bristles.curve(to: CGPoint(x: 69, y: -143), controlPoint1: CGPoint(x: 99, y: -135), controlPoint2: CGPoint(x: 91, y: -143))
bristles.line(to: CGPoint(x: 0, y: -124))
bristles.line(to: CGPoint(x: -68, y: -143))
bristles.curve(to: CGPoint(x: -104, y: -108), controlPoint1: CGPoint(x: -91, y: -143), controlPoint2: CGPoint(x: -99, y: -135))
bristles.close()
NSGradient(colors: [NSColor(rgb: 0x74F0C0), NSColor(rgb: 0x27AFA2)])!.draw(in: bristles, angle: 90)
NSColor(rgb: 0xD1FFF0, alpha: 0.86).setStroke(); bristles.lineWidth = 5; bristles.stroke()

NSColor(rgb: 0x167C78, alpha: 0.78).setStroke()
for offset in [-68.0, -42, -16, 12, 40, 67] {
    let strand = NSBezierPath(); strand.move(to: CGPoint(x: offset * 0.28, y: -34)); strand.line(to: CGPoint(x: offset, y: -121)); strand.lineWidth = 5; strand.lineCapStyle = .round; strand.stroke()
}
context.restoreGState()

graphics.flushGraphics()
NSGraphicsContext.restoreGraphicsState()

let destination = CommandLine.arguments.dropFirst().first ?? "AppIcon.png"
let png = bitmap.representation(using: .png, properties: [:])!
try png.write(to: URL(fileURLWithPath: destination), options: .atomic)
