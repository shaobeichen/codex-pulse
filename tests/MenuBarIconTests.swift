import AppKit

@main
enum MenuBarIconTests {
    static func main() throws {
        let symbols = ["pause.circle", "ellipsis.circle", "checkmark.circle.fill",
                       "exclamationmark.triangle.fill", "exclamationmark.circle.fill"]
        let backgrounds = [NSColor(calibratedRed: 0.02, green: 0.17, blue: 0.31, alpha: 1), NSColor.white]
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 400, pixelsHigh: 136,
                                      bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                      colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)!
        for (row, background) in backgrounds.enumerated() {
            background.setFill()
            NSRect(x: 0, y: row * 68, width: 400, height: 68).fill()
            for (col, name) in symbols.enumerated() {
                let icon = MenuBarIcon.image(for: name)!
                precondition(!icon.isTemplate && icon.size.height <= 22, name)
                let w = icon.size.width, h = icon.size.height
                icon.draw(in: NSRect(x: CGFloat(col * 80 + 40) - w, y: CGFloat(row * 68 + 34) - h,
                                     width: w * 2, height: h * 2))
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        for col in symbols.indices {
            let light = (0..<68).flatMap { y in
                (col*80..<(col+1)*80).map { x in bitmap.colorAt(x: x, y: y)!.redComponent }
            }
            let dark = (68..<136).flatMap { y in
                (col*80..<(col+1)*80).map { x in bitmap.colorAt(x: x, y: y)!.redComponent }
            }
            precondition(light.filter { $0 < 0.92 }.count > 20, "Missing edge")
            precondition(dark.filter { $0 > 0.97 }.count > 20, "Missing white foreground")
        }
        try bitmap.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: "build/menu-test.png"))
        print("Passed menu bar icons on light and dark backgrounds.")
    }
}
