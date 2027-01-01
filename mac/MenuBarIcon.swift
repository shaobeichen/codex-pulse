import AppKit

enum MenuBarIcon {
    // The menu bar always uses a white glyph. Only the chat badge uses the quality color.
    static func image(for symbol: String) -> NSImage? {
        guard let glyph = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 15, weight: .medium)) else { return nil }
        let size = NSSize(width: ceil(glyph.size.width) + 2, height: ceil(glyph.size.height) + 2)
        let image = NSImage(size: size, flipped: false) { bounds in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.saveGState()
            // A subtle edge keeps the white symbol visible against a light wallpaper.
            context.setShadow(offset: .zero, blur: 1.3, color: NSColor.black.withAlphaComponent(0.65).cgColor)
            context.beginTransparencyLayer(auxiliaryInfo: nil)
            glyph.draw(in: bounds.insetBy(dx: 1, dy: 1))
            NSColor.white.setFill()
            bounds.fill(using: .sourceIn)
            context.endTransparencyLayer()
            context.restoreGState()
            return true
        }
        image.isTemplate = false
        image.accessibilityDescription = "Codex Pulse"
        return image
    }
}
