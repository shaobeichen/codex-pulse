import AppKit
import SwiftUI

/// The floating icon is a tiny nonactivating window. AppKit may detach an
/// NSPopover from such an anchor, so place the details in screen coordinates.
final class BadgeDetails: NSPanel {
    private let content: NSHostingView<Panel>
    private let scroll = NSScrollView()

    init(state: PulseState) {
        content = NSHostingView(rootView: Panel(state: state))
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        level = .floating
        collectionBehavior = [.transient, .fullScreenAuxiliary, .moveToActiveSpace]
        animationBehavior = .none
        scroll.hasVerticalScroller = true
        scroll.scrollerStyle = .overlay
        scroll.autohidesScrollers = true
        scroll.drawsBackground = false
        scroll.wantsLayer = true
        scroll.layer?.cornerRadius = 16
        scroll.layer?.masksToBounds = true
        scroll.layer?.borderWidth = 0.5
        contentView = scroll
        content.sizingOptions = [.intrinsicContentSize]
        scroll.documentView = content
    }
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override func resignKey() {
        super.resignKey()
        if isVisible { orderOut(nil) }
    }
    override func cancelOperation(_ sender: Any?) { dismiss() }
    func dismiss() { if isVisible { orderOut(nil) } }

    func fit(above anchor: NSWindow) {
        guard let display = anchor.screen ?? NSScreen.main else { return }
        let desired = content.fittingSize
        let rect = Placement.details(anchor: anchor.frame, size: desired,
                                     screen: display.frame, visible: display.visibleFrame)
        effectiveAppearance.performAsCurrentDrawingAppearance {
            scroll.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
            scroll.layer?.borderColor = NSColor.separatorColor.cgColor
        }
        if content.frame.size != desired { content.setFrameSize(desired) }
        if frame != rect { setFrame(rect, display:false) }
    }

    func present(above anchor: NSWindow) {
        fit(above: anchor)
        scroll.contentView.scroll(to: .zero)
        scroll.reflectScrolledClipView(scroll.contentView)
        makeKeyAndOrderFront(nil)
    }
}
