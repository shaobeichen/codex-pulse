import AppKit
import SwiftUI
import UserNotifications

final class PulseState: ObservableObject {
    @Published var report = Report()
    @Published var expanded = false
    @Published var progress = ""
    @Published var working = false
    @Published var paused = false
    @Published var asking = false
    var captured = Report()
    @Published var notificationError = false
    @Published var alerts = UserDefaults.standard.bool(forKey: "alerts")
    @Published var showBadge = (UserDefaults.standard.object(forKey: "showComposerBadge") as? Bool) ?? true {
        didSet { UserDefaults.standard.set(showBadge, forKey: "showComposerBadge") }
    }
    @Published var manualPlacement = UserDefaults.standard.array(forKey:"composerOffset") != nil
    @Published var language = UIStrings.preference {
        didSet {
            UserDefaults.standard.set(language, forKey:UIStrings.key)
            if !working { progress = "" }
            languageChanged?()
        }
    }
    var languageChanged: (() -> Void)?
    @Published private(set) var canInsert = false
    @Published private(set) var restartPending = false
    @Published var restartFailed = false
    var showGuide: (() -> Void)?
    var restart: (() -> Void)?
    var awaitingSettings = false
    var sawSettings = false
    var freshGrant = false
    private var access = AccessStatus()
    func refreshPermission() {
        let trusted = AXIsProcessTrusted()
        // Check the API on grant and retry while macOS is applying the change.
        access.update(trusted:trusted, disabled:trusted && !canInsert && AccessStatus.apiDisabled())
        if canInsert != (access.mode == .ready) {
            canInsert = access.mode == .ready
        }
        if canInsert {
            freshGrant = false
            awaitingSettings = false
            sawSettings = false
            if restartFailed { restartFailed = false }
        }
        let pending = access.mode == .restart || (freshGrant && !trusted)
        if restartPending != pending { restartPending = pending }
    }
    var resetPlacement: (() -> Void)?
    var probe: Probe?
    @Published var selection = TestKind.quick
    @Published var records: [TestRecord] = RecentTests.load()
    var assessment: Assessment { Assessment(report, records: records) }
    var color: Color {
        if paused { return .secondary }
        switch assessment.signal {
        case .idle: return .secondary
        case .observing: return .secondary
        case .stable,.verified: return Color(red: 0.08, green: 0.64, blue: 0.44)
        case .caution: return Color(red:0.92,green:0.67,blue:0.02)
        case .risk: return .red
        }
    }
    func checkOnce() {
        guard !working && !asking && !paused && !report.model.isEmpty else { return }
        records.removeAll { $0.kind != .quick && $0.applies(to: report, now: Date()) }
        selection = .single
        progress = ""
        start(report)
    }
    func ask(_ kind: TestKind) {
        expanded = false; selection = kind; captured = report; asking = true; progress = ""
    }
    func toggleAlerts() {
        if alerts {
            alerts = false
            UserDefaults.standard.set(false, forKey: "alerts")
            return
        }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.alerts = granted; self.notificationError = !granted
                UserDefaults.standard.set(granted, forKey: "alerts")
            }
        }
    }
    func start(_ captured: Report) {
        guard !working else { return }
        let job = Probe(), kind = selection
        probe = job; working = true; asking = false
        let library = Fingerprint(resources: Bundle.main.resourceURL!)
        DispatchQueue.global(qos: .userInitiated).async {
            var result: TestRecord?
            var failure = ""
            do {
                result = try job.run(captured, library: library, kind: kind) { i in
                    DispatchQueue.main.async { self.progress = "\(kind.label) · \(captured.model) · \(i)/\(kind.cost)" }
                }
            } catch { failure = (error as? ProbeError)?.message ?? t("failed") }
            let output = result, message = failure
            DispatchQueue.main.async {
                self.working = false; self.probe = nil
                self.progress = message
                if let output = output {
                    self.records = RecentTests.save(output)
                    if !output.applies(to: self.report, now: Date()) {
                        self.progress = t("switch")
                    }
                }
            }
        }
    }
}

private struct PrimaryAction: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(.vertical, 4).padding(.horizontal, 10)
            .foregroundColor(.white)
            .background(RoundedRectangle(cornerRadius: 7).fill(Color.blue))
            .opacity(enabled ? (configuration.isPressed ? 0.72 : 1) : 0.45)
            .contentShape(Rectangle())
    }
}

struct Panel: View {
    @ObservedObject var state: PulseState
    var result: Assessment { state.assessment }
    var r: Report { state.report }
    let repository = URL(string:"https://github.com/shaobeichen/codex-pulse")!

    private var brand: some View {
        VStack(alignment:.leading,spacing:6) {
            HStack(spacing:8) {
                if let path = Bundle.main.url(forResource:"pulse",withExtension:"png"),
                   let logo = NSImage(contentsOf:path) {
                    Image(nsImage:logo).resizable().frame(width:27,height:27).accessibilityHidden(true)
                }
                Text("Codex Pulse").font(.system(size:17,weight:.bold))
            }
            HStack(spacing:4) {
                Text(t("star")).foregroundColor(.secondary)
                Text("·").foregroundColor(.secondary)
                Link(t("starLink"),destination:repository).foregroundColor(.blue).fontWeight(.medium)
            }.font(.system(size:11.5)).lineLimit(1).minimumScaleFactor(0.82)
        }
    }

    private func block<Content:View>(_ color:Color = Color.secondary.opacity(0.09),
                                     @ViewBuilder body:() -> Content) -> some View {
        body().frame(maxWidth:.infinity,alignment:.leading).padding(10)
            .background(RoundedRectangle(cornerRadius:11).fill(color))
    }

    private func rowLabel(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName:symbol).frame(width:16, height:16)
            Text(t(title))
            Spacer(minLength:0)
        }.frame(minHeight:18).contentShape(Rectangle())
    }

    private var options: some View {
        VStack(alignment:.leading,spacing:9) {
            Button { state.expanded.toggle() } label: {
                HStack {
                    Label(t("menu"),systemImage:"slider.horizontal.3")
                    Spacer()
                    Image(systemName:state.expanded ? "chevron.up" : "chevron.down")
                }.padding(.vertical,5).contentShape(Rectangle())
            }.buttonStyle(.plain).foregroundColor(.secondary)
            if state.expanded {
                if !r.id.isEmpty {
                    block {
                        VStack(alignment:.leading,spacing:6) {
                            HStack {
                                Text(t("session") + "  #" + r.id)
                                Spacer()
                                if let load = r.loadPercent { Text(t("long",load)) }
                            }.foregroundColor(.secondary)
                            Text(r.model + "   " + r.effort).fontWeight(.medium)
                        }
                    }
                }
                block {
                    VStack(alignment:.leading,spacing:10) {
                        Button { state.ask(.quick) } label: { rowLabel("quick","bolt.fill") }
                        Button { state.ask(.fingerprint) } label: { rowLabel("probe","touchid") }
                    }.buttonStyle(.plain).disabled(state.paused || state.working || r.model.isEmpty)
                }
                block {
                    VStack(alignment:.leading,spacing:10) {
                        Button { state.paused.toggle() } label: {
                            rowLabel(state.paused ? "resume" : "pause",state.paused ? "play" : "pause")
                        }
                        Toggle(isOn:Binding(get:{state.alerts},set:{ _ in state.toggleAlerts() })) {
                            rowLabel("alerts","bell")
                        }
                        Toggle(isOn:$state.showBadge) {
                            rowLabel("badge","waveform.path.ecg")
                        }
                        if state.showBadge && state.manualPlacement {
                            Button(t("reposition")) { state.resetPlacement?() }.foregroundColor(.accentColor)
                        }
                    }.toggleStyle(.switch).controlSize(.small).buttonStyle(.plain)
                }
                block {
                    HStack {
                        Link(destination:repository) { Label(t("help"),systemImage:"book") }.foregroundColor(.blue)
                        Spacer()
                        Link(destination:URL(string:"https://lm.ikale.io/")!) { Label("Dubias",systemImage:"arrow.up.right") }.foregroundColor(.blue)
                    }
                }
            }
        }.font(.system(size:12.5))
    }

    private var fingerprint: some View {
        let fp = result.identity
        return HStack(spacing:7) {
            Image(systemName:"touchid").foregroundColor(.secondary)
            if let name = fp.model {
                Text(name).font(.system(size:13,weight:.semibold)).lineLimit(1).minimumScaleFactor(0.72)
                Spacer(minLength:0)
                Text(fp.label).font(.system(size:11)).foregroundColor(.secondary)
                if let weight = fp.weight {
                    Text(String(format:"%.1f%%",weight*100)).monospacedDigit().fontWeight(.semibold)
                }
            } else {
                Text(t("fp")).font(.callout)
                Spacer()
                Text(fp.label).foregroundColor(.secondary).font(.callout)
            }
        }.help(fp.source == t("singleInfo") ? fp.source : fp.source + " · " + t("weight"))
    }

    var body: some View {
        VStack(alignment:.leading,spacing:10) {
            brand
            block(state.color.opacity(0.09)) {
                HStack(spacing:10) {
                    Image(systemName:state.badgeSymbol).font(.system(size:24,weight:.semibold))
                        .foregroundColor(state.color).frame(width:32)
                    VStack(alignment:.leading,spacing:3) {
                        Text(state.paused ? t("paused") : result.title)
                            .font(.system(size:17,weight:.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                        if !state.paused && !result.reason.isEmpty {
                            Text(result.reason).foregroundColor(.secondary).font(.system(size:12))
                        }
                    }
                }
            }.help("Codex Pulse · " + r.model + " " + r.effort)
            block { fingerprint }
            if state.asking {
                Text(t("confirm",state.selection.label,state.captured.model,state.selection.cost))
                    .font(.callout).fixedSize(horizontal:false,vertical:true)
                HStack {
                    Button(t("cancel")) { state.asking = false }.buttonStyle(.plain)
                    Spacer()
                    Button(t("begin")) { state.start(state.captured) }.buttonStyle(PrimaryAction())
                }
            } else if state.working {
                HStack {
                    Text(state.progress.isEmpty ? t("running") : state.progress).font(.callout)
                    Spacer()
                    Button(t("stop")) { state.probe?.cancel() }.buttonStyle(.plain)
                }
            } else {
                if !state.progress.isEmpty { Text(state.progress).font(.callout).foregroundColor(.secondary) }
                Button { state.checkOnce() } label: {
                    HStack(spacing:6) {
                        Image(systemName:"touchid")
                        Text(t("oneCheck")).fontWeight(.semibold)
                    }.frame(maxWidth:.infinity).padding(.vertical,4)
                }.buttonStyle(PrimaryAction())
                    .disabled(state.paused || r.model.isEmpty)
                    .help(t("oneHelp"))
            }
            if !state.working && !state.asking { options }
            if state.notificationError { Text(t("alertFailed")).font(.callout) }
        }.padding(16).frame(width:354).fixedSize(horizontal:false,vertical:true)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    let state = PulseState()
    let monitor: Monitor
    let popover = NSPopover()
    var badge: ComposerBadge?
    var guide: GuideWindow?
    let loginItem = LoginItem()
    var preferencesWindow: PreferencesWindow?
    var restarting = false
    var autoRestarted = CommandLine.arguments.contains("--after-access-restart")
    var item: NSStatusItem!
    private var menuSymbol = ""
    var timer: Timer?
    var busy = false
    var hasRead = false
    var recent = [String: Date]()
    init(root: URL) { monitor = Monitor(root: root); super.init() }
    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self
        item.button?.action = #selector(statusClick)
        item.button?.sendAction(on:[.leftMouseUp, .rightMouseUp])
        // Register installed copies only, never a mounted DMG or a developer preview.
        if FileManager.default.urls(for:.applicationDirectory, in:[.userDomainMask,.localDomainMask]).contains(where: {
            Bundle.main.bundleURL.path.hasPrefix($0.standardizedFileURL.path + "/") || Bundle.main.bundleURL.deletingLastPathComponent().standardizedFileURL == $0.standardizedFileURL
        }) {
            loginItem.firstLaunch()
        }
        state.languageChanged = { [weak self] in
            guard let self = self else { return }
            self.preferencesWindow?.title = "Codex Pulse · " + t("settings")
            self.guide?.title = "Codex Pulse · " + t("guide")
            DispatchQueue.main.async { self.paint() }
        }
        state.restart = { [weak self] in self?.restartForAccess() }
        state.refreshPermission()
        item.button?.imagePosition = .imageLeading
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: Panel(state: state))
        badge = ComposerBadge(state, popover)
        state.showGuide = { [weak self] in
            guard let self = self else { return }
            self.badge?.dismissDetails()
            self.popover.performClose(nil)
            if self.guide == nil { self.guide = GuideWindow(state:self.state) }
            NSApp.activate(ignoringOtherApps:true)
            self.guide?.makeKeyAndOrderFront(nil)
        }
        if CommandLine.arguments.contains("--after-access-restart") {
            state.paused = CommandLine.arguments.contains("--paused")
            if CommandLine.arguments.contains("--show-guide") { state.showGuide?() }
        }
        UNUserNotificationCenter.current().delegate = self
        tick()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.tick() }
        timer?.tolerance = 0.4
    }
    func applicationWillTerminate(_ notification: Notification) { state.probe?.cancel() }
    @objc func toggle() {
        badge?.dismissDetails()
        if popover.isShown { popover.performClose(nil); return }
        guard let button = item.button else { return }
        state.expanded = false
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }
    func tick() {
        state.refreshPermission()
        checkAfterSettings()
        if state.canInsert { autoRestarted = false }
        if state.restartPending && !state.working && !state.asking {
            if !autoRestarted { restartForAccess() }
            else if !restarting && !state.restartFailed { state.restartFailed = true }
        }
        guard !busy else { return }
        if state.paused { paint(); return }
        busy = true
        DispatchQueue.global(qos: .utility).async {
            let next = self.monitor.poll()
            DispatchQueue.main.async {
                self.busy = false
                guard !self.state.paused else { return }
                let old = self.state.report
                if !self.state.working && old.thread != next.thread { self.state.progress = "" }
                if self.state.asking && (self.state.captured.thread != next.thread || self.state.captured.model != next.model || self.state.captured.effort != next.effort || self.state.captured.provider != next.provider) { self.state.asking = false }
                if self.hasRead && self.state.alerts && !next.issues.isEmpty && (old.id != next.id || old.note != next.note)
                    && abs(next.date.timeIntervalSinceNow) < 30 {
                    self.notify(next)
                }
                self.hasRead = true
                self.state.report = next; self.paint()
            }
        }
    }
    func paint() {
        let symbol = state.badgeSymbol
        if symbol != menuSymbol {
            item.button?.image = MenuBarIcon.image(for: symbol)
            menuSymbol = symbol
        }
        item.button?.toolTip = "Codex Pulse · " + state.hint
    }
    func notify(_ r: Report) {
        recent = recent.filter { Date().timeIntervalSince($0.value) < 300 }
        let key = r.id + r.note
        guard recent[key] == nil else { return }
        recent[key] = Date()
        let content = UNMutableNotificationContent()
        let assessment = Assessment(r,records:state.records)
        content.title = "Codex Pulse"
        content.body = assessment.reason
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler handler: @escaping (UNNotificationPresentationOptions) -> Void) {
        handler([.banner])
    }
}
