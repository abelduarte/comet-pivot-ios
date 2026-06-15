import AppKit

let outputPath = CommandLine.arguments.dropFirst().first ?? "CometPivot/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)

image.lockFocus()
let rect = NSRect(origin: .zero, size: size)

let gradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.06, green: 0.04, blue: 0.12, alpha: 1),
    NSColor(calibratedRed: 0.12, green: 0.22, blue: 0.44, alpha: 1),
    NSColor(calibratedRed: 0.83, green: 0.36, blue: 0.08, alpha: 1)
])!
gradient.draw(in: rect, angle: 32)

NSColor.white.withAlphaComponent(0.16).setFill()
NSBezierPath(ovalIn: NSRect(x: 178, y: 184, width: 668, height: 668)).fill()

NSColor.white.withAlphaComponent(0.92).setStroke()
let ring = NSBezierPath(ovalIn: NSRect(x: 222, y: 222, width: 580, height: 580))
ring.lineWidth = 28
ring.stroke()

NSColor.systemOrange.withAlphaComponent(0.96).setFill()
NSBezierPath(ovalIn: NSRect(x: 438, y: 438, width: 148, height: 148)).fill()

NSColor.systemTeal.withAlphaComponent(0.85).setStroke()
let orbit = NSBezierPath()
orbit.move(to: NSPoint(x: 236, y: 326))
orbit.curve(to: NSPoint(x: 782, y: 708), controlPoint1: NSPoint(x: 286, y: 760), controlPoint2: NSPoint(x: 612, y: 888))
orbit.lineWidth = 18
orbit.stroke()

NSColor.white.withAlphaComponent(0.94).setFill()
let comet = NSBezierPath()
comet.move(to: NSPoint(x: 742, y: 694))
comet.line(to: NSPoint(x: 836, y: 724))
comet.line(to: NSPoint(x: 778, y: 626))
comet.close()
comet.fill()

for (color, point) in [
    (NSColor.systemTeal, NSPoint(x: 330, y: 694)),
    (NSColor.systemPink, NSPoint(x: 656, y: 300)),
    (NSColor.systemYellow, NSPoint(x: 760, y: 520))
] {
    color.withAlphaComponent(0.9).setFill()
    NSBezierPath(ovalIn: NSRect(x: point.x - 30, y: point.y - 30, width: 60, height: 60)).fill()
}

image.unlockFocus()

guard
    let tiff = image.tiffRepresentation,
    let bitmap = NSBitmapImageRep(data: tiff),
    let png = bitmap.representation(using: .png, properties: [:])
else {
    fatalError("Could not render icon")
}

try png.write(to: URL(fileURLWithPath: outputPath))
