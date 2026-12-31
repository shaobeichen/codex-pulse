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
    var resetPlacement: (() -> Void)?
    var probe: Probe?
    var color: Color {
        if paused || report.id.isEmpty { return .secondary }
        if report.qualityIssue != nil { return .red }
        if !report.issues.isEmpty { return .orange }
        if !report.checked && !report.running { return .secondary }
        return report.checked ? Color(red: 0.08, green: 0.64, blue: 0.44) : .blue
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
        let job = Probe()
        probe = job; working = true; asking = false
        let library = Fingerprint(resources: Bundle.main.resourceURL!)
        DispatchQueue.global(qos: .userInitiated).async {
            let result: String
            do {
                result = try job.run(captured, library: library) { i in
                    DispatchQueue.main.async { self.progress = "正在检测 \(captured.model) · \(i) / 3" }
                }
            } catch { result = (error as? ProbeError)?.rawValue ?? "无法完成检测。" }
            DispatchQueue.main.async {
                self.working = false; self.probe = nil
                self.progress = "独立抽测 · \(captured.model)\n" + result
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
    var headline: String { state.paused ? "已暂停观察" : r.headline }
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
        VStack(alignment: .leading, spacing: 14) {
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
                Text(state.paused ? "显示暂停前的状态。" : (r.issues.isEmpty ? r.note : r.issues.prefix(3).joined(separator: "\n")))
                    .font(.system(size: 12)).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
            }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(state.color.opacity(0.11)))
            VStack(spacing: 11) {
                line("cpu", "模型标识", r.model.isEmpty ? "未知" : r.model)
                line("slider.horizontal.3", "推理设置", r.effort.isEmpty ? "未知" : r.effort)
                line("bolt", "本轮推理 Token", r.reasoning.map { String($0) } ?? "未记录")
                line("arrow.down.right.and.arrow.up.left", "观察到的压缩", r.id.isEmpty ? "—" : "\(r.compactions) 次")
                line("checkmark.circle", "近期要求通过", r.checks.isEmpty ? "暂无样本" : "\(r.checks.filter { $0 }.count) / \(r.checks.count)")
            }.padding(.horizontal, 3)
            if !r.checks.isEmpty {
                HStack(spacing: 4) {
                    ForEach(0..<10, id: \.self) { i in
                        Capsule().fill(i >= r.checks.count ? Color.secondary.opacity(0.14) : (r.checks[i] ? .green : .orange)).frame(height: 5)
                    }
                }.help("最近十次可核验的回答，从左到右。绿色通过，橙色建议复核。")
            }
            Divider()
            if state.asking {
                Text("用本机 Codex CLI 对 \(captured.model) 发起 3 次独立请求，会消耗额度。使用默认 OpenAI 登录，不附带原聊天。仅作指纹参考。")
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
                HStack {
                    Button("取消") { state.asking = false }.buttonStyle(.plain).padding(.horizontal, 8)
                    Spacer()
                    Button("开始 3 次抽测") { state.start(captured) }.buttonStyle(PrimaryAction())
                }
            } else {
                if !state.progress.isEmpty {
                    Text(state.progress).font(.callout).fixedSize(horizontal: false, vertical: true)
                }
                Button(action: {
                    if state.working { state.probe?.cancel() }
                    else { state.captured = r; state.asking = true }
                }) {
                    HStack {
                        Image(systemName: state.working ? "stop.circle" : "waveform.path.ecg")
                        Text(state.working ? "停止检测" : "深度检测").fontWeight(.medium)
                    }.frame(maxWidth: .infinity).padding(.vertical, 4)
                }.buttonStyle(PrimaryAction()).disabled(!state.working && (r.model.isEmpty || state.paused))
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
                Button("退出") { NSApp.terminate(nil) }.buttonStyle(.plain)
            }.font(.caption).foregroundColor(.secondary)
        }.padding(18).frame(width: 354).fixedSize(horizontal: false, vertical: true)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    let state = PulseState()
    let monitor: Monitor
    let popover = NSPopover()
    var badge: ComposerBadge?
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
        guard !busy else { return }
        if state.paused { paint(); return }
        busy = true
        DispatchQueue.global(qos: .utility).async {
            let next = self.monitor.poll()
            DispatchQueue.main.async {
                self.busy = false
                guard !self.state.paused else { return }
                let old = self.state.report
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
        let r = state.report
        let symbol = state.badgeSymbol
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Codex Pulse")
        image?.isTemplate = true
        item.button?.image = image
        item.button?.contentTintColor = NSColor(state.color)
        item.button?.toolTip = state.paused ? "Codex Pulse · 已暂停" : "Codex Pulse · \(r.headline) · \(r.model)"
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
