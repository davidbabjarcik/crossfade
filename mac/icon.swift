// Draws the Crossfade logo as a macOS iconset: swift icon.swift <folder>.iconset
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

func color(_ hex: Int) -> CGColor {
    CGColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
}

func draw(_ px: Int) -> Data {
    let c = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let k = CGFloat(px) / 1024
    c.translateBy(x: 0, y: CGFloat(px)); c.scaleBy(x: k, y: -k)
    // Apple's icon grid: an 824 px tile centered on a 1024 px canvas.
    c.addPath(CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerWidth: 185, cornerHeight: 185, transform: nil))
    c.setFillColor(color(0x0f1113)); c.fillPath()
    // The logo is drawn on a 32 x 32 grid.
    c.translateBy(x: 100, y: 100); c.scaleBy(x: 824.0 / 32, y: 824.0 / 32)
    c.setLineWidth(3.2); c.setLineCap(.round)
    for (hex, y0, y1) in [(0xffb347, 10.0, 22.0), (0xe8e6e3, 22.0, 10.0)] {
        c.move(to: CGPoint(x: 5, y: y0))
        c.addCurve(to: CGPoint(x: 27, y: y1), control1: CGPoint(x: 13, y: y0), control2: CGPoint(x: 19, y: y1))
        c.setStrokeColor(color(hex)); c.strokePath()
    }
    return NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!
}

for size in [16, 32, 128, 256, 512] {
    try draw(size).write(to: out.appendingPathComponent("icon_\(size)x\(size).png"))
    try draw(size * 2).write(to: out.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
