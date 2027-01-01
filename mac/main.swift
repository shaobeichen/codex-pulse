import AppKit
import SwiftUI

let home = ProcessInfo.processInfo.environment["CODEX_HOME"].map { URL(fileURLWithPath: $0) }
    ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex")
let sessions = home.appendingPathComponent("sessions")
let args = CommandLine.arguments
if args.dropFirst().first == "--check-access" {
    exit(AXIsProcessTrusted() && !AccessStatus.apiDisabled() ? 0 : 1)
}
if args.dropFirst().first == "--login-status" {
    let item = LoginItem()
    print("login:", item.enabled ? "enabled" : "disabled", "system status:", item.status.rawValue)
    exit(0)
}
if args.contains("--status") {
    let current = Monitor(root: sessions).poll()
    let assessment = Assessment(current, records: RecentTests.load())
    print("composer:", AXIsProcessTrusted() ? "accessibility enabled" : "clipboard fallback")
    print(assessment.title, assessment.reason, current.model, current.effort, current.execution,
          "completed=\(current.completed.count)", "alerts=\(current.completed.filter { $0.alerts }.count)",
          "load=\(current.loadPercent ?? -1)%")
    exit(current.id.isEmpty ? 1 : 0)
}
// The command-line path requires explicit consent and a matching session.
// Never run a probe on app launch, status checks, or preview generation.
if args.dropFirst().first == "--quick-check" {
    guard args.count == 4, args[2] == "--confirm-one-request", args[3].count == 6 else {
        print("Usage: CodexPulse --quick-check --confirm-one-request THREAD_SUFFIX")
        exit(2)
    }
    let current = Monitor(root: sessions).poll()
    guard current.id == args[3] else { print(t("switch")); exit(2) }
    do {
        let record = try Probe().run(current, library: Fingerprint(resources: Bundle.main.resourceURL!), kind: .quick) { _ in }
        _ = RecentTests.save(record)
        UserDefaults.standard.synchronize()
        print(current.model, current.effort, record.summary)
        exit(record.misses == nil ? 1 : 0)
    } catch {
        print((error as? ProbeError)?.message ?? t("failed"))
        exit(1)
    }
}
if args.contains("--test-bank") {
    let fp = Fingerprint(resources: Bundle.main.resourceURL!)
    let arrays: [String] = (1...3).map { seed in
        let values: [String] = (0..<325).map { index in
            let value: Int = (index * 37 + seed) % 355 + 1
            return String(value)
        }
        return "[" + values.joined(separator: ",") + "]"
    }
    do {
        guard fp.models.count == 23 else { throw ProbeError.bank }
        let samples: [Object] = zip(arrays,[307,319,331]).map { ["text":$0.0, "count":$0.1] }
        let batch = try fp.triple(samples, model:"gpt-6.3-astra")
        print("Full fingerprint test:", batch.label)
        let one = try fp.single(arrays[0], count:325, model:"gpt-6.3-astra")
        guard one.decision == "partial", one.dubias != nil else { throw ProbeError.bank }
        print("ModelTrace Guard + Dubias single:", one.label)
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
// Allow only the outgoing instance of this same bundle during a restart.
let replacingPID: pid_t? = args.count > 2 && args[1] == "--after-access-restart" ? pid_t(args[2]) : nil
if NSRunningApplication.runningApplications(withBundleIdentifier: "io.github.shaobeichen.codexpulse").contains(where: {
    $0.processIdentifier != ProcessInfo.processInfo.processIdentifier &&
    !($0.processIdentifier == replacingPID && $0.bundleURL == Bundle.main.bundleURL)
}) {
    exit(0)
}
let delegate = AppDelegate(root: sessions)
app.delegate = delegate
app.run()
