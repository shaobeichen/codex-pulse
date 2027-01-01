// Render the Pulse mark from docs/banner.svg directly at each macOS icon size.
// From the repository root:
//   xcrun swift mac/tools/AppIcon.swift build/AppIcon.iconset
//   iconutil -c icns build/AppIcon.iconset -o mac/Resources/AppIcon.icns
import Foundation
import CoreGraphics
import ImageIO

let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [r/255, g/255, b/255, a])!
}

func draw(_ pixels: Int, to url: URL) {
    let ctx = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8,
                        bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let side = CGFloat(pixels)
    let inset = (side * 0.098).rounded()
    let scale = (side - 2 * inset) / 104
    ctx.translateBy(x: inset, y: side - inset)
    ctx.scaleBy(x: scale, y: -scale)

    // Keep a transparent margin for the system's grid, with a light contact shadow.
    let rect = CGRect(x: 0, y: 0, width: 104, height: 104)
    let plate = CGPath(roundedRect: rect, cornerWidth: 24, cornerHeight: 24, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -side * 0.016), blur: side * 0.03,
                  color: rgb(0, 20, 26, 0.24))
    ctx.addPath(plate)
    ctx.setFillColor(rgb(106, 244, 197))
    ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(plate)
    ctx.clip()
    let colors = [rgb(144, 255, 217), rgb(106, 244, 197), rgb(65, 221, 177)]
    let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: nil)!
    ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0,y: 104), options: [])
    ctx.addPath(plate)
    ctx.setLineWidth(1.6)
    ctx.setStrokeColor(rgb(255, 255, 255, 0.45))
    ctx.strokePath()
    ctx.restoreGState()

    let points: [CGPoint] = [.init(x:17,y:55), .init(x:34,y:55), .init(x:43,y:23),
                            .init(x:58,y:80), .init(x:68,y:43), .init(x:74,y:55), .init(x:87,y:55)]
    ctx.addLines(between: points)
    ctx.setLineJoin(.round)
    ctx.setLineCap(.round)
    ctx.setLineWidth(pixels <= 32 ? 9 : 7)
    ctx.setStrokeColor(rgb(11, 36, 51))
    ctx.strokePath()
    let output = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(output, ctx.makeImage()!, nil)
    precondition(CGImageDestinationFinalize(output), "Unable to write \(url.lastPathComponent)")
}

for points in [16,32,128,256,512] {
    for factor in [1,2] {
        let suffix = factor == 2 ? "@2x" : ""
        draw(points * factor, to: folder.appendingPathComponent("icon_\(points)x\(points)\(suffix).png"))
    }
}
