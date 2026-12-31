import AppKit
import ApplicationServices
import SwiftUI

private final class PassivePanel: NSPanel {
    init(size: CGSize) {
        super.init(contentRect: CGRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .transient]
        animationBehavior = .none
    }
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

extension PulseState {
    var hint: String {
        if paused { return "Pulse 已暂停" }
        if working { return progress.isEmpty ? "正在抽测" : progress }
        let result = assessment
        if result.signal == .risk {
            return "疑似降智 · " + (report.qualityIssue ?? (result.title + "，建议复测"))
        }
        return result.title + " · " + result.reason
    }
    var badgeSymbol: String {
        if paused { return "pause.circle" }
        switch assessment.signal {
        case .risk: return "exclamationmark.circle.fill"
        case .caution: return "exclamationmark.triangle.fill"
        case .verified: return "checkmark.circle.fill"
        case .stable: return "waveform.path.ecg"
        case .observing, .idle: return "ellipsis.circle"
        }
    }
}

struct HintView: View {
    let message: String
    var body: some View {
        Text(message).font(.system(size: 12, weight: .medium)).foregroundColor(.white)
            .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 11).padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color(white: 0.13)))
            .frame(maxWidth: 300)
    }
}

final class BadgeButton: NSButton {
    var onHover: ((Bool) -> Void)?
    var move: ((CGPoint, Bool) -> Void)?
    private var down: CGPoint?
    private var dragging = false
    private var area: NSTrackingArea?
    override init(frame: NSRect) {
        super.init(frame: frame)
        isBordered = false; imagePosition = .imageOnly; title = ""
        focusRingType = .none
        wantsLayer = true; layer?.cornerRadius = 13
    }
    required init?(coder: NSCoder) { fatalError() }
    func refresh(_ state: PulseState) {
        let symbol = NSImage(systemSymbolName: state.badgeSymbol, accessibilityDescription: state.hint)?
            .withSymbolConfiguration(.init(pointSize: 15, weight: .semibold))
        symbol?.isTemplate = true; image = symbol
        contentTintColor = NSColor(state.color)
        setAccessibilityLabel("Codex Pulse，" + state.hint)
        setAccessibilityHelp("点击查看最近会话的详情，拖动调整位置")
    }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let old = area { removeTrackingArea(old) }
        let next = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                  owner: self, userInfo: nil)
        addTrackingArea(next); area = next
    }
    override func mouseEntered(with event: NSEvent) {
        layer?.backgroundColor = NSColor.labelColor.withAlphaComponent(0.08).cgColor
        if !dragging { onHover?(true) }
    }
    override func mouseExited(with event: NSEvent) { clearHover() }
    func clearHover() { layer?.backgroundColor = nil; onHover?(false) }
    override func mouseDown(with event: NSEvent) {
        down = NSEvent.mouseLocation; dragging = false; clearHover()
    }
    override func mouseDragged(with event: NSEvent) {
        guard let down = down else { return }
        let now = NSEvent.mouseLocation
        if dragging || hypot(now.x - down.x, now.y - down.y) > 3 {
            dragging = true; move?(now, false)
        }
    }
    override func mouseUp(with event: NSEvent) {
        guard down != nil else { return }
        down = nil
        if dragging { move?(NSEvent.mouseLocation, true) }
        else if bounds.contains(convert(event.locationInWindow, from: nil)) { performClick(nil) }
        dragging = false
    }
}

private struct Host {
    let pid: pid_t
    let frame: CGRect
    let mainTop: CGFloat
    static func current() -> Host? {
        guard let app = NSWorkspace.shared.frontmostApplication,
              ["com.openai.codex", "com.openai.chat"].contains(app.bundleIdentifier ?? ""),
              let mainTop = NSScreen.screens.first?.frame.maxY,
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [Object]
        else { return nil }
        for row in windows {
            guard row[kCGWindowOwnerPID as String] as? Int32 == app.processIdentifier,
                  row[kCGWindowLayer as String] as? Int == 0,
                  let bounds = row[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: bounds), rect.width > 100, rect.height > 100 else { continue }
            return Host(pid: app.processIdentifier, frame: Placement.cocoa(rect, mainTop: mainTop), mainTop: mainTop)
        }
        return nil
    }
}

// Read only nearby control labels and geometry. No screen capture or UI actions.
private final class ModelLocator {
    private var cached: AXUIElement?
    private var owner: pid_t = 0
    private func attribute(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(el, name as CFString, &value) == .success else { return nil }
        return value
    }
    private func rect(_ el: AXUIElement, _ host: Host) -> CGRect? {
        let role = attribute(el, kAXRoleAttribute) as? String ?? ""
        guard ["AXButton","AXPopUpButton","AXMenuButton","AXStaticText","AXComboBox"].contains(role) else { return nil }
        let labels = [kAXTitleAttribute, kAXDescriptionAttribute, kAXHelpAttribute, kAXValueAttribute]
        guard labels.contains(where: { k in
            guard let label = attribute(el, k) as? String, label.count < 125 else { return false }
            return label.matches(#"(?i)(?:\bgpt[-\s]?\d|选择模型|切换模型|模型选择|select model|choose model|switch model|model picker)"#)
        }) else { return nil }
        guard let p = attribute(el, kAXPositionAttribute), CFGetTypeID(p) == AXValueGetTypeID(),
              let s = attribute(el, kAXSizeAttribute), CFGetTypeID(s) == AXValueGetTypeID() else { return nil }
        var point = CGPoint.zero, size = CGSize.zero
        guard AXValueGetValue(p as! AXValue, .cgPoint, &point), AXValueGetValue(s as! AXValue, .cgSize, &size) else { return nil }
        let rect = Placement.cocoa(CGRect(origin: point, size: size), mainTop: host.mainTop)
        guard rect.midX > host.frame.midX, Placement.icon(in: host.frame, model: rect, offset: nil, collapsed: false) != nil else { return nil }
        return rect
    }
    func locate(_ host: Host) -> CGRect? {
        if host.pid == owner, let cached = cached, let frame = rect(cached, host) { return frame }
        cached = nil; owner = host.pid
        let app = AXUIElementCreateApplication(host.pid)
        AXUIElementSetMessagingTimeout(app, 0.06)
        let started = Date()
        for y in [37, 44, 61, 85] {
            for collapsed in [false, true] {
                guard let estimate = Placement.icon(in: host.frame, model: nil, offset: nil, collapsed: collapsed) else { continue }
                for dx in [65, 126, 25, 178] {
                    if Date().timeIntervalSince(started) > 0.35 { return nil }
                    var hit: AXUIElement?
                    let x = Float(estimate.midX + CGFloat(dx))
                    let top = Float(host.mainTop - host.frame.minY - CGFloat(y))
                    guard AXUIElementCopyElementAtPosition(app, x, top, &hit) == .success else { continue }
                    var candidate: (AXUIElement, CGRect)?
                    for _ in 0..<4 {
                        guard let el = hit else { break }
                        if let frame = rect(el, host) { candidate = (el, frame) }
                        guard let parent = attribute(el, kAXParentAttribute), CFGetTypeID(parent) == AXUIElementGetTypeID() else { break }
                        hit = (parent as! AXUIElement)
                    }
                    if let (el, frame) = candidate { cached = el; return frame }
                }
            }
        }
        return nil
    }
}

final class ComposerBadge {
    private let panel = PassivePanel(size: CGSize(width: Placement.side, height: Placement.side))
    private let bubble = PassivePanel(size: .zero)
    private let button = BadgeButton(frame: CGRect(x: 0, y: 0, width: Placement.side, height: Placement.side))
    private let state: PulseState
    private let menuPopover: NSPopover
    private let details: BadgeDetails
    private let locator = ModelLocator()
    private let queue = DispatchQueue(label: "pulse.model.location", qos: .userInitiated)
    private var timer: Timer?
    private var hoverJob: DispatchWorkItem?
    private var host: Host?
    private var located: CGRect?
    private var looking = false, dragging = false
    private var lastCheck = Date.distantPast
    private var previous = ""
    private var offset: CGPoint? {
        let a = UserDefaults.standard.array(forKey: "composerOffset") as? [Double]
        guard let pair = a, pair.count == 2 else { return nil }
        return CGPoint(x: pair[0], y: pair[1])
    }
    init(_ state: PulseState, _ details: NSPopover) {
        self.state = state; self.menuPopover = details
        self.details = BadgeDetails(state: state)
        panel.contentView = button; bubble.ignoresMouseEvents = true
        button.target = self; button.action = #selector(clicked)
        button.onHover = { [weak self] inside in self?.hover(inside) }
        button.move = { [weak self] point, done in self?.move(point, done) }
        state.insertPrompt = { [weak self] prompt in self?.fill(prompt) }
        state.resetPlacement = { [weak self] in
            UserDefaults.standard.removeObject(forKey: "composerOffset")
            self?.lastCheck = .distantPast; self?.located = nil
        }
        timer = Timer.scheduledTimer(withTimeInterval: 0.22, repeats: true) { [weak self] _ in self?.update() }
        update()
    }
    private var clearFeedback: DispatchWorkItem?
    private func fill(_ prompt: String) {
        clearFeedback?.cancel()
        state.refreshPermission()
        let target = host
        let wasMenu = menuPopover.isShown
        state.composerMessage = ""
        func copyFallback() {
            NSPasteboard.general.clearContents()
            let copied = NSPasteboard.general.setString(prompt,forType:.string)
            if copied {
                state.composerMessage = state.canInsert
                    ? "未能直接填入。已复制，请在输入框按 ⌘V。"
                    : "已复制。点击聊天输入框，按 ⌘V 粘贴。"
            } else { state.composerMessage = "复制失败，请将按钮拖到输入框。" }
            let clear = DispatchWorkItem { [weak self] in self?.state.composerMessage = "" }
            clearFeedback = clear
            DispatchQueue.main.asyncAfter(deadline:.now()+6, execute:clear)
        }
        guard state.canInsert, let target = target,
              let app = NSRunningApplication(processIdentifier:target.pid),
              !app.isHidden else { copyFallback(); return }
        details.dismiss()
        if wasMenu { menuPopover.performClose(nil) }
        app.activate(options:[])
        DispatchQueue.main.asyncAfter(deadline:.now()+0.16) { [weak self] in
            guard let self = self else { return }
            if Host.current()?.frame == target.frame, Composer.insert(prompt,pid:target.pid) { return }
            copyFallback()
            if Host.current()?.pid == target.pid { self.details.present(above:self.panel) }
        }
    }
    private func move(_ point: CGPoint, _ done: Bool) {
        guard let host = host else { return }
        dragging = !done
        let point = CGPoint(x: min(host.frame.maxX - 22, max(host.frame.minX + 22, point.x)),
                            y: min(host.frame.maxY - 22, max(host.frame.minY + 22, point.y)))
        let delta = Placement.offset(for: point, in: host.frame)
        panel.setFrameOrigin(CGPoint(x: point.x - 13, y: point.y - 13))
        if done { UserDefaults.standard.set([Double(delta.x), Double(delta.y)], forKey: "composerOffset") }
    }
    private func hide() {
        if panel.isVisible { panel.orderOut(nil); button.clearHover() }
        host = nil; located = nil; dragging = false
    }
    private func update() {
        if !state.showBadge { details.dismiss(); hide(); return }
        if menuPopover.isShown { hover(false); return }
        if details.isVisible {
            hover(false)
            if let app = NSWorkspace.shared.frontmostApplication, app.processIdentifier != ProcessInfo.processInfo.processIdentifier,
               app.processIdentifier != host?.pid { details.dismiss(); hide(); return }
            if let current = Host.current(), current.frame != host?.frame {
                details.dismiss()
            } else {
                details.fit(above: panel)
                return
            }
        }
        guard !dragging else { return }
        guard let current = Host.current() else { hide(); return }
        if host?.pid != current.pid || host?.frame != current.frame {
            located = nil; lastCheck = .distantPast
        }
        host = current
        let manual = offset
        let trusted = AXIsProcessTrusted()
        if trusted && manual == nil && !looking && Date().timeIntervalSince(lastCheck) > (located == nil ? 1.6 : 0.5) {
            looking = true; lastCheck = Date()
            queue.async { [weak self] in
                guard let self = self else { return }
                let result = self.locator.locate(current)
                DispatchQueue.main.async {
                    self.looking = false
                    if self.host?.pid == current.pid && self.host?.frame == current.frame { self.located = result }
                }
            }
        }
        // The user can always reposition the estimate without granting Accessibility.
        let mode = manual != nil ? "手动定位" : (trusted && located != nil ? "跟随模型按钮" : "估算位置")
        if state.placement != mode { state.placement = mode }
        let frame = Placement.icon(in: current.frame, model: located, offset: manual, collapsed: false)
            ?? Placement.icon(in: current.frame, model: nil, offset: nil, collapsed: false)
        guard let frame = frame else { hide(); return }
        if panel.frame != frame { button.clearHover(); panel.setFrame(frame, display: true) }
        let key = state.hint + state.badgeSymbol
        if previous != key {
            previous = key; button.refresh(state)
            if bubble.isVisible { showBubble() }
        }
        if !panel.isVisible { panel.orderFrontRegardless() }
    }
    func dismissDetails() { details.dismiss() }
    @objc private func clicked() {
        hover(false)
        if details.isVisible { details.dismiss(); return }
        if menuPopover.isShown { menuPopover.performClose(nil) }
        details.present(above: panel)
    }
    private func hover(_ inside: Bool) {
        hoverJob?.cancel()
        if !inside { bubble.orderOut(nil); return }
        let job = DispatchWorkItem { [weak self] in self?.showBubble() }
        hoverJob = job
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18, execute: job)
    }
    private func showBubble() {
        guard panel.isVisible, !details.isVisible, !menuPopover.isShown, panel.frame.contains(NSEvent.mouseLocation) else { return }
        let view = NSHostingView(rootView: HintView(message: state.hint))
        let size = view.fittingSize
        let screen = panel.screen?.visibleFrame ?? panel.frame.insetBy(dx: -300, dy: -100)
        let x = max(screen.minX + 4, min(panel.frame.midX - size.width / 2, screen.maxX - size.width - 4))
        let y = min(panel.frame.maxY + 10, screen.maxY - size.height)
        bubble.contentView = view
        bubble.setFrame(CGRect(origin: CGPoint(x:x, y:y), size:size), display: true)
        bubble.orderFrontRegardless()
    }
}

// Local preview only. The live badge floats above the host's own controls.
struct BadgePreview: View {
    let state: PulseState
    struct ButtonPreview: NSViewRepresentable {
        let state: PulseState
        func makeNSView(context: Context) -> BadgeButton { BadgeButton(frame: .zero) }
        func updateNSView(_ view: BadgeButton, context: Context) { view.refresh(state) }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HintView(message: state.hint).frame(width: 300)
            HStack(spacing: 5) {
                ButtonPreview(state: state).frame(width: 26, height: 26)
                Text("GPT-6.3 Astra").font(.system(size: 15))
                Text("高").foregroundColor(.secondary).font(.system(size: 15))
                Image(systemName: "mic").font(.system(size: 16)).padding(.horizontal, 12)
                Image(systemName: "waveform").foregroundColor(.white)
                    .frame(width: 32, height: 32).background(Circle().fill(Color.blue))
            }.padding(.leading, 137)
        }.padding(.horizontal, 18).padding(.vertical, 15)
            .background(Color(NSColor.textBackgroundColor))
    }
}
