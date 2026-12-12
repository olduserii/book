import AppKit
import Foundation

let size = 1024
let rep = NSBitmapImageRep(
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
let context = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.current = context
let cg = context.cgContext

// Warm parchment cover background
let bgRect = CGRect(x: 0, y: 0, width: size, height: size)
cg.setFillColor(NSColor(red: 0.949, green: 0.933, blue: 0.898, alpha: 1.0).cgColor)
cg.fill(bgRect)

// Subtle geometric lattice
cg.setStrokeColor(NSColor(red: 0.78, green: 0.74, blue: 0.67, alpha: 0.25).cgColor)
cg.setLineWidth(3)
let step: CGFloat = 96
var x: CGFloat = -CGFloat(size)
while x < CGFloat(size * 2) {
    cg.move(to: CGPoint(x: x, y: 0))
    cg.addLine(to: CGPoint(x: x + CGFloat(size), y: CGFloat(size)))
    cg.move(to: CGPoint(x: x + CGFloat(size), y: 0))
    cg.addLine(to: CGPoint(x: x, y: CGFloat(size)))
    x += step
}
cg.strokePath()

// Helper to draw Moroccan quatrefoil medallions like the book cover
func drawQuatrefoil(center: CGPoint, radius: CGFloat, fill: NSColor, stroke: NSColor) {
    let offsets: [CGPoint] = [
        CGPoint(x: 0, y: radius * 0.55),
        CGPoint(x: 0, y: -radius * 0.55),
        CGPoint(x: radius * 0.55, y: 0),
        CGPoint(x: -radius * 0.55, y: 0)
    ]
    cg.setFillColor(fill.cgColor)
    for off in offsets {
        let r = CGRect(
            x: center.x + off.x - radius * 0.62,
            y: center.y + off.y - radius * 0.62,
            width: radius * 1.24,
            height: radius * 1.24
        )
        cg.fillEllipse(in: r)
    }
    cg.setStrokeColor(stroke.cgColor)
    cg.setLineWidth(6)
    let inner = CGRect(x: center.x - radius * 0.42, y: center.y - radius * 0.42, width: radius * 0.84, height: radius * 0.84)
    cg.strokeEllipse(in: inner)
}

drawQuatrefoil(center: CGPoint(x: 170, y: 240), radius: 190,
               fill: NSColor(red: 0.20, green: 0.62, blue: 0.58, alpha: 0.90),
               stroke: NSColor(red: 0.95, green: 0.93, blue: 0.90, alpha: 0.75))
drawQuatrefoil(center: CGPoint(x: 840, y: 210), radius: 135,
               fill: NSColor(red: 0.85, green: 0.50, blue: 0.27, alpha: 0.88),
               stroke: NSColor(red: 0.98, green: 0.95, blue: 0.90, alpha: 0.75))
drawQuatrefoil(center: CGPoint(x: 870, y: 800), radius: 150,
               fill: NSColor(red: 0.42, green: 0.46, blue: 0.66, alpha: 0.88),
               stroke: NSColor(red: 0.95, green: 0.93, blue: 0.90, alpha: 0.70))
drawQuatrefoil(center: CGPoint(x: 200, y: 820), radius: 105,
               fill: NSColor(red: 0.82, green: 0.53, blue: 0.55, alpha: 0.85),
               stroke: NSColor(red: 0.95, green: 0.93, blue: 0.90, alpha: 0.70))

// Center badge band
let bandRect = CGRect(x: 112, y: 390, width: 800, height: 244)
let bandPath = NSBezierPath(roundedRect: bandRect, xRadius: 56, yRadius: 56)
NSColor(red: 0.16, green: 0.18, blue: 0.20, alpha: 0.95).setFill()
bandPath.fill()

// Arabic calligraphy title
let paragraph = NSMutableParagraphStyle()
paragraph.alignment = .center
let arabicFont = NSFont(name: "GeezaPro-Bold", size: 150) ?? NSFont.boldSystemFont(ofSize: 140)
let attrs: [NSAttributedString.Key: Any] = [
    .font: arabicFont,
    .foregroundColor: NSColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1.0),
    .paragraphStyle: paragraph
]
let title = "التصريف" as NSString
title.draw(in: CGRect(x: 80, y: 418, width: 864, height: 200), withAttributes: attrs)

// Russian subtitle
let subFont = NSFont.systemFont(ofSize: 40, weight: .semibold)
let subAttrs: [NSAttributedString.Key: Any] = [
    .font: subFont,
    .foregroundColor: NSColor(red: 0.20, green: 0.22, blue: 0.25, alpha: 0.88),
    .paragraphStyle: paragraph
]
let subtitle = "МОРФОЛОГИЯ АРАБСКОГО" as NSString
subtitle.draw(in: CGRect(x: 80, y: 295, width: 864, height: 60), withAttributes: subAttrs)

NSGraphicsContext.restoreGraphicsState()

if let data = rep.representation(using: .png, properties: [:]) {
    let url = URL(fileURLWithPath: "TasrifApp/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png")
    try data.write(to: url)
    print("Generated AppIcon.png successfully.")
}
