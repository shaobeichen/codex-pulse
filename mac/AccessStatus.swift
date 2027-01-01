import ApplicationServices
import Foundation

// A missing text field, focus change or ordinary denial must never trigger a restart.
struct AccessStatus {
    enum Mode { case denied, ready, checking, restart }
    private(set) var mode = Mode.denied
    private var since: Date?
    mutating func update(trusted: Bool, disabled: Bool, now: Date = Date()) {
        if !trusted || !disabled {
            since = nil
            mode = trusted ? .ready : .denied
        } else if let start = since, now.timeIntervalSince(start) >= 1.5 {
            mode = .restart
        } else {
            if since == nil { since = now }
            mode = .checking
        }
    }
    static func apiDisabled() -> Bool {
        let system = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(system, 0.1)
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(system, kAXFocusedApplicationAttribute as CFString, &value) == .apiDisabled
    }
}
