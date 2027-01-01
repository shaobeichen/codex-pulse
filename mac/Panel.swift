import AppKit
import SwiftUI

let pulseHome = URL(string:"https://github.com/shaobeichen/codex-pulse")!

final class PulseState: ObservableObject {
    @Published var report = Report()
    @Published private(set) var expanded = false
    @Published private(set) var expansion: CGFloat = 0
    var resizeDetails: (() -> Void)?
    private var transition: Timer?

    func setExpanded(_ open: Bool, animated: Bool = false) {
        transition?.invalidate()
        transition = nil
        expanded = open
        let end: CGFloat = open ? 1 : 0
        let start = expansion
        guard animated, start != end, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
            expansion = end
            resizeDetails?()
            return
        }
        // Drive the content and its floating AppKit window from the same clock.
        let began = ProcessInfo.processInfo.systemUptime
        let duration = max(0.08, 0.18 * Double(abs(end - start)))
        let timer = Timer(timeInterval:1.0/60, repeats:true) { [weak self] timer in
            guard let self = self else { timer.invalidate(); return }
            let u = CGFloat(min(1, (ProcessInfo.processInfo.systemUptime - began) / duration))
            self.expansion = start + (end - start) * u * u * (3 - 2 * u)
            if u == 1 { timer.invalidate(); self.transition = nil; self.expansion = end }
            self.resizeDetails?()
        }
        transition = timer
        RunLoop.main.add(timer, forMode:.common)
    }
    @Published var progress = ""
    @Published var working = false
    @Published var paused = false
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
    @Published var records: [TestRecord] = RecentTests.load().filter { $0.verdict != nil }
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
        guard !working && !paused && !report.model.isEmpty else { return }
        let captured = report, job = Probe()
        records.removeAll { $0.applies(to: captured, now: Date()) }
        probe = job; working = true; progress = ""
        let library = Fingerprint(resources: Bundle.main.resourceURL!)
        DispatchQueue.global(qos: .userInitiated).async {
            var result: TestRecord?
            var failure = ""
            do {
                result = try job.run(captured, library: library, kind:.full) { _ in }
            } catch { failure = (error as? ProbeError)?.message ?? t("failed") }
            let output = result, message = failure
            DispatchQueue.main.async {
                self.working = false; self.probe = nil
                self.progress = message
                if let output = output {
                    self.records = RecentTests.save(output).filter { $0.verdict != nil }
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

    // Avoid reading the logo from disk on every disclosure frame.
    private static let logo = Bundle.main.url(forResource:"pulse",withExtension:"png")
        .flatMap { NSImage(contentsOf:$0) }

    private var brand: some View {
        VStack(alignment:.leading,spacing:6) {
            HStack(spacing:8) {
                if let logo = Self.logo {
                    Image(nsImage:logo).resizable().frame(width:27,height:27).accessibilityHidden(true)
                }
                Text("Codex Pulse").font(.system(size:17,weight:.bold))
            }
            HStack(spacing:4) {
                Text(t("star")).foregroundColor(.secondary)
                Text("·").foregroundColor(.secondary)
                Link(t("starLink"),destination:pulseHome).foregroundColor(.blue).fontWeight(.medium)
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
        VStack(spacing:0) {
            if state.expansion > 0 {
                block {
                    VStack(alignment:.leading,spacing:10) {
                        Button { state.paused.toggle() } label: {
                            rowLabel(state.paused ? "resume" : "pause",state.paused ? "play" : "pause")
                        }.disabled(state.working)
                        Toggle(isOn:$state.showBadge) { rowLabel("badge","waveform.path.ecg") }
                    }.toggleStyle(.switch).controlSize(.small).buttonStyle(.plain)
                }
                .padding(.bottom,8).fixedSize(horizontal:false, vertical:true)
                .frame(height:(78 * state.expansion).rounded(), alignment:.top)
                .clipped().opacity(Double(state.expansion))
                .allowsHitTesting(state.expanded)
            }
            HStack(spacing:8) {
                Button { state.setExpanded(!state.expanded,animated:true) } label: {
                    HStack(spacing:6) {
                        Image(systemName:"slider.horizontal.3")
                        Text(t("menu"))
                        Image(systemName:"chevron.down").font(.system(size:10,weight:.medium))
                            .rotationEffect(.degrees(180 * Double(state.expansion)))
                    }.padding(.vertical,4).contentShape(Rectangle())
                }.buttonStyle(.plain).foregroundColor(.secondary)
                Spacer()
                Link(t("aboutUs"), destination:pulseHome).foregroundColor(.blue)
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
        }.help(fp.source == t("fullInfo") ? fp.source : fp.source + " · " + t("weight"))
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
            if !state.progress.isEmpty {
                Text(state.progress).font(.callout).foregroundColor(.secondary)
                    .fixedSize(horizontal:false,vertical:true)
            }
            Button {
                if state.working { state.probe?.cancel() } else { state.checkOnce() }
            } label: {
                HStack(spacing:6) {
                    if state.working {
                        ProgressView().controlSize(.small)
                        Text(t("running") + " · " + t("stop"))
                    } else {
                        Image(systemName:"touchid")
                        Text(t("oneCheck")).fontWeight(.semibold)
                    }
                }.frame(maxWidth:.infinity,minHeight:24)
            }.buttonStyle(PrimaryAction())
                .disabled(!state.working && (state.paused || r.model.isEmpty))
                .help(t(state.working ? "stop" : "oneHelp"))
            options
        }.padding(16).frame(width:354).fixedSize(horizontal:false,vertical:true)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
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
        popover.animates = false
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
        tick()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.tick() }
        timer?.tolerance = 0.4
    }
    func applicationWillTerminate(_ notification: Notification) { state.probe?.cancel() }
    @objc func toggle() {
        badge?.dismissDetails()
        if popover.isShown { popover.performClose(nil); return }
        guard let button = item.button else { return }
        state.setExpanded(false)
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }
    func tick() {
        state.refreshPermission()
        checkAfterSettings()
        if state.canInsert { autoRestarted = false }
        if state.restartPending && !state.working {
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
}
