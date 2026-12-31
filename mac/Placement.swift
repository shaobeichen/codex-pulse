import Foundation

/// AppKit points, measured from the lower left of the display, not pixels.
struct Placement {
    static let side: CGFloat = 26
    static let gap: CGFloat = 5
    static func icon(in window: CGRect, model: CGRect?, offset: CGPoint?, collapsed: Bool) -> CGRect? {
        guard window.width >= 470, window.height >= 320 else { return nil }
        let center: CGPoint
        if let offset = offset {
            center = CGPoint(x: window.maxX - offset.x, y: window.minY + offset.y)
        } else if let model = model {
            guard window.contains(model), model.width >= 26, model.width < 310,
                  model.height >= 10, model.height <= 62, model.midY < window.minY + 190 else { return nil }
            center = CGPoint(x: model.minX - side / 2 - gap, y: model.midY)
        } else {
            // Fallback for clients without Accessibility. Width is capped by the composer.
            let sidebar: CGFloat = collapsed || window.width < 820 ? 0 : 264
            let margin = max(22, (window.width - sidebar - 844) / 2)
            center = CGPoint(x: window.maxX - margin - 239, y: window.minY + 44)
        }
        let rect = CGRect(x: (center.x - side / 2).rounded(), y: (center.y - side / 2).rounded(),
                          width: side, height: side)
        guard window.insetBy(dx: 6, dy: 2).contains(rect) else { return nil }
        return rect
    }
    static func offset(for point: CGPoint, in window: CGRect) -> CGPoint {
        CGPoint(x: window.maxX - point.x, y: point.y - window.minY)
    }
    static func cocoa(_ rect: CGRect, mainTop: CGFloat) -> CGRect {
        CGRect(x: rect.minX, y: mainTop - rect.maxY, width: rect.width, height: rect.height)
    }
}
