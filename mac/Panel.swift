import AppKit
import SwiftUI
import UserNotifications

final class PulseState: ObservableObject {
    @Published var report = Report()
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
    @Published var placement = "估算位置"
    var insertPrompt: ((String) -> Void)?
    @Published var composerMessage = ""
    @Published var canInsert = AXIsProcessTrusted()
    var showGuide: (() -> Void)?
    func refreshPermission() {
        let trusted = AXIsProcessTrusted()
        if canInsert != trusted {
            canInsert = trusted
            composerMessage = ""
        }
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
        case .observing: return .blue
        case .stable: return .teal
        case .verified: return Color(red: 0.08, green: 0.64, blue: 0.44)
        case .caution: return .orange
        case .risk: return .red
        }
    }
    func ask(_ kind: TestKind) {
        selection = kind; captured = report; asking = true; progress = ""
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
            } catch { failure = (error as? ProbeError)?.rawValue ?? "无法完成检测。" }
            let output = result, message = failure
            DispatchQueue.main.async {
                self.working = false; self.probe = nil
                self.progress = message
                if let output = output {
                    self.records = RecentTests.save(output)
                    if !output.applies(to: self.report, now: Date()) {
                        self.progress = "抽测已完成，当前会话或设置已变化。"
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
    private var captured: Report { state.captured }
    var r: Report { state.report }
    var result: Assessment { state.assessment }
    var headline: String { state.paused ? "已暂停观察" : result.title }
    func line(_ icon: String, _ label: String, _ value: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon).frame(width: 16).foregroundColor(.secondary)
            Text(label).foregroundColor(.secondary)
            Spacer()
            Text(value).font(.system(size: 12, weight: .medium, design: .monospaced))
                .lineLimit(1).minimumScaleFactor(0.75).textSelection(.enabled)
        }.font(.system(size: 13))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 4) {
                Text("顺手留颗 Star，作者能高兴一整天").foregroundColor(.secondary)
                Text("·").foregroundColor(.secondary)
                Link("行，给你一颗 Star",destination:URL(string:"https://github.com/shaobeichen/codex-pulse")!)
                    .fontWeight(.medium).foregroundColor(.blue)
            }.font(.system(size:12)).lineLimit(1).minimumScaleFactor(0.90)
                .frame(maxWidth:.infinity,alignment:.center)
            HStack(spacing: 7) {
                Image(systemName: "waveform.path.ecg").foregroundColor(state.color).font(.system(size: 19, weight: .bold))
                Text("Codex Pulse").font(.system(size: 15, weight: .semibold))
                Spacer()
                Button(action: { state.paused.toggle() }) {
                    Image(systemName: state.paused ? "play.fill" : "pause.fill").frame(width: 22, height: 20)
                }.help(state.paused ? "恢复观察" : "暂停观察")
                Button(action: { state.toggleAlerts() }) {
                    Image(systemName: state.alerts ? "bell.fill" : "bell.slash").frame(width: 22, height: 20)
                }.help(state.alerts ? "关闭异常通知" : "开启异常通知")
            }.buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Circle().fill(state.color).frame(width: 9, height: 9)
                    Text(headline).font(.system(size: 18, weight: .semibold))
                    Spacer()
                    if !r.id.isEmpty { Text("#" + r.id).font(.system(size: 11, design: .monospaced)).foregroundColor(.secondary) }
                }
                Text(state.paused ? "显示暂停前的状态。" : result.reason)
                    .font(.system(size: 12)).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
            }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(state.color.opacity(0.11)))
            Group {
                VStack(spacing: 11) {
                    line("cpu", "模型标识", r.model.isEmpty ? "未知" : r.model)
                    line("slider.horizontal.3", "推理设置", r.effort.isEmpty ? "未知" : r.effort)
                    if let tokens = r.reasoning { line("bolt", "本轮推理 Token", String(tokens)) }
                    if let load = r.loadPercent {
                        line("rectangle.stack", "最近请求输入 / 窗口", "约 \(load)%")
                    }
                    if r.commands > 0 { line("terminal", "本轮命令正常退出", "\(r.commands - r.failures) / \(r.commands)") }
                    if r.compactions > 0 { line("arrow.down.right.and.arrow.up.left", "已观察到压缩", "\(r.compactions) 次") }
                    if !r.checks.isEmpty { line("checkmark.circle", "明确要求通过", "\(r.checks.filter { $0 }.count) / \(r.checks.count)") }
                    if !r.completed.isEmpty {
                        HStack {
                            Text("最近 \(r.completed.count) 轮").font(.callout)
                            Spacer()
                            Text("\(r.completed.filter { $0.alerts }.count) 轮有提醒").font(.caption).foregroundColor(.secondary)
                        }
                        HStack(spacing: 4) {
                            ForEach(Array(r.completed.enumerated()), id: \.offset) { _, evidence in
                                Capsule().fill(evidence.alerts ? Color.orange : Color.teal.opacity(0.65)).frame(height: 5)
                            }
                        }.help("从左到右按完成时间排列。橙色有提醒，青色未触发规则。")
                        Text("仅检查设置变化和可见行为，不能证明答案正确。")
                            .font(.caption).foregroundColor(.secondary).frame(maxWidth:.infinity, alignment:.leading)
                    }
                }.padding(.horizontal, 3)
                Divider()
                Group {
                    ForEach(result.samples, id: \.kind) { record in
                        HStack {
                            Text(record.date.formatted(date: .omitted, time: .shortened))
                            Text(record.summary).fontWeight(.medium)
                            Spacer()
                        }.font(.callout)
                    }
                    if !result.samples.isEmpty {
                        Text("独立请求 · 同会话同设置下保留 30 分钟").font(.caption).foregroundColor(.secondary)
                    }
                    if state.asking {
                        Text("\(state.selection == .quick ? "用 4 道随机题检查筛选、计算、排序和约束推理" : "用 ModelTrace 比较数字指纹")。忽略用户配置，可能与当前路由不同。用本机 Codex 的默认登录向 \(captured.model) 发出 \(state.selection.cost) 次独立请求，消耗额度，不带原对话。")
                            .font(.callout).fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Button("取消") { state.asking = false }.buttonStyle(.plain).padding(.horizontal, 8)
                            Spacer()
                            Button("开始\(state.selection.label)") { state.start(captured) }.buttonStyle(PrimaryAction())
                        }
                    } else {
                        if !state.progress.isEmpty {
                            Text(state.progress).font(.callout).fixedSize(horizontal: false, vertical: true)
                        }
                        if state.working {
                            Button("停止检测") { state.probe?.cancel() }
                        } else {
                            HStack(spacing: 8) {
                                Button { state.ask(.quick) } label: {
                                    Text("能力快测 · 1 次").frame(maxWidth:.infinity).padding(.vertical,4)
                                }.buttonStyle(PrimaryAction())
                                Button { state.ask(.fingerprint) } label: {
                                    Text("模型指纹 · 3 次").frame(maxWidth:.infinity).padding(.vertical,8)
                                        .background(RoundedRectangle(cornerRadius:7).fill(Color.secondary.opacity(0.12)))
                                }.buttonStyle(.plain)
                            }.disabled(r.model.isEmpty || state.paused)
                        }
                    }
                }
            }
            Group {
                if let prompts = Shortcuts.shared {
                    ConversationRanking(batch:r.conversation)
                    Divider()
                    QuickPanel(state:state,prompts:prompts)
                }
            }
            HStack {
                Toggle("输入框旁显示图标", isOn: $state.showBadge).toggleStyle(.switch).controlSize(.small)
                Spacer()
                if state.showBadge && state.placement == "手动定位" {
                    Button("重置位置") { state.resetPlacement?() }.buttonStyle(.link)
                }
            }.font(.callout)
            if state.showBadge {
                Text("\(state.placement) · 拖动图标可校准。显示最近写入的会话。")
                    .font(.caption).foregroundColor(.secondary)
            }
            if state.notificationError { Text("请在系统设置中允许通知。").foregroundColor(.orange).font(.caption) }
            HStack {
                Text(r.id.isEmpty ? "本地观察 · 无额外请求" : "最近写入  " + r.date.formatted(date: .abbreviated, time: .shortened))
                Spacer()
                Link("说明", destination: URL(string:"https://github.com/shaobeichen/codex-pulse")!)
            }.font(.caption).foregroundColor(.secondary)
        }.padding(18).frame(width: 354).fixedSize(horizontal: false, vertical: true)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    let state = PulseState()
    let monitor: Monitor
    let popover = NSPopover()
    var badge: ComposerBadge?
    var guide: GuideWindow?
    var item: NSStatusItem!
    var timer: Timer?
    var busy = false
    var hasRead = false
    var recent = [String: Date]()
    init(root: URL) { monitor = Monitor(root: root); super.init() }
    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self; item.button?.action = #selector(toggle)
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
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }
    func tick() {
        state.refreshPermission()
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
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Codex Pulse")
        image?.isTemplate = true
        item.button?.image = image
        item.button?.contentTintColor = NSColor(state.color)
        item.button?.toolTip = "Codex Pulse · " + state.hint
    }
    func notify(_ r: Report) {
        recent = recent.filter { Date().timeIntervalSince($0.value) < 300 }
        let key = r.id + r.note
        guard recent[key] == nil else { return }
        recent[key] = Date()
        let content = UNMutableNotificationContent()
        content.title = "Codex Pulse · 建议复核"
        content.body = r.note
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler handler: @escaping (UNNotificationPresentationOptions) -> Void) {
        handler([.banner])
    }
}
