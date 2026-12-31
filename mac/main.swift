import AppKit
import SwiftUI

let home = ProcessInfo.processInfo.environment["CODEX_HOME"].map { URL(fileURLWithPath: $0) }
    ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex")
let sessions = home.appendingPathComponent("sessions")
let args = CommandLine.arguments
if args.contains("--status") {
    let current = Monitor(root: sessions).poll()
    print(current.headline, current.model, current.effort, "issues=\(current.issues.count)", "checks=\(current.checks.count)")
    exit(current.id.isEmpty ? 1 : 0)
}
if args.contains("--test-bank") {
    let fp = Fingerprint(resources: Bundle.main.resourceURL!)
    let arrays = (1...3).map { seed in "[" + (0..<325).map { String(($0 * 37 + seed) % 355 + 1) }.joined(separator: ",") + "]" }
    do {
        guard fp.models.count == 23 else { throw ProbeError.bank }
        let result = try fp.score(arrays)
        print("Scored three synthetic samples against \(fp.models.count) entries:", result ?? "abstain")
    } catch { print(error); exit(1) }
    exit(0)
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
if args.contains("--badge-preview"), let path = args.last {
    let state = PulseState()
    state.report = Monitor(root: sessions).poll()
    let view = NSHostingView(rootView: BadgePreview(state: state))
    view.frame.size = view.fittingSize
    view.layoutSubtreeIfNeeded()
    if let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
        view.cacheDisplay(in: view.bounds, to: bitmap)
        try bitmap.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
        exit(0)
    }
    exit(1)
}
if args.contains("--preview"), let path = args.last {
    let state = PulseState()
    state.report = Monitor(root: sessions).poll()
    let panel = NSHostingView(rootView: Panel(state: state).background(Color(NSColor.windowBackgroundColor)))
    panel.frame.size = panel.fittingSize
    panel.layoutSubtreeIfNeeded()
    if let bitmap = panel.bitmapImageRepForCachingDisplay(in: panel.bounds) {
        panel.cacheDisplay(in: panel.bounds, to: bitmap)
        try bitmap.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
        exit(0)
    }
    exit(1)
}
if NSRunningApplication.runningApplications(withBundleIdentifier: "io.github.shaobeichen.codexpulse").count > 1 {
    exit(0)
}
let delegate = AppDelegate(root: sessions)
app.delegate = delegate
app.run()
