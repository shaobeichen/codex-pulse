import AppKit
import ServiceManagement
import SwiftUI

final class LoginItem: ObservableObject {
    typealias Status = SMAppService.Status
    @Published private(set) var status: Status
    @Published private(set) var failed = false
    private let read: () -> Status
    private let change: (Bool) throws -> Void
    private let defaults: UserDefaults
    private let initializedKey = "loginItemConfigured"
    init(defaults: UserDefaults = .standard,
         read: @escaping () -> Status = { SMAppService.mainApp.status },
         change: @escaping (Bool) throws -> Void = { enabled in
             if enabled { try SMAppService.mainApp.register() }
             else { try SMAppService.mainApp.unregister() }
         }) {
        self.defaults = defaults
        self.read = read
        self.change = change
        status = read()
    }
    func firstLaunch() {
        // Never undo a choice made later in System Settings or the Pulse menu.
        guard !defaults.bool(forKey: initializedKey) else { return }
        if status == .notRegistered || status == .notFound { set(true) }
        else if status == .enabled || status == .requiresApproval {
            defaults.set(true, forKey: initializedKey)
        }
    }
    func refresh() {
        let actual = read()
        if actual != status { failed = false; status = actual }
    }
    func set(_ enabled: Bool) {
        defaults.set(true, forKey: initializedKey)
        do {
            try change(enabled)
            failed = false
        } catch { failed = true }
        status = read()
    }
    var enabled: Bool { status == .enabled }
    var message: String? {
        if status == .requiresApproval { return t("loginApproval") }
        return failed || status == .notFound ? t("loginError") : nil
    }
}

struct Preferences: View {
    @ObservedObject var state: PulseState
    @ObservedObject var login: LoginItem

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                if let url = Bundle.main.url(forResource:"pulse", withExtension:"png"),
                   let icon = NSImage(contentsOf:url) {
                    Image(nsImage:icon).resizable().frame(width:32, height:32)
                }
                Text("Codex Pulse").font(.title2.bold())
                Spacer()
                Text(t("aboutVersion", Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""))
                    .foregroundColor(.secondary).font(.callout)
            }
            Divider()
            Group {
                Picker(selection: $state.language) {
                    Text(t("automatic")).tag("auto")
                    Text("English").tag("en")
                    Text("简体中文").tag("zh")
                    Text("日本語").tag("ja")
                } label: { Label(t("language"),systemImage:"globe") }
                .pickerStyle(.menu)
                Toggle(isOn:Binding(get:{ login.enabled }, set:login.set)) {
                    HStack { Label(t("launchLogin"), systemImage:"power"); Spacer() }
                }
                if let message = login.message {
                    Text(message).foregroundColor(.secondary).font(.callout)
                    Button(t("loginManage")) { SMAppService.openSystemSettingsLoginItems() }.buttonStyle(GuideAction())
                }
                Toggle(isOn:$state.showBadge) {
                    HStack { Label(t("badge"),systemImage:"waveform.path.ecg"); Spacer() }
                }
                if state.showBadge && state.manualPlacement {
                    Button(t("reposition")) { state.resetPlacement?() }.buttonStyle(GuideAction())
                }
            }
            Divider()
            HStack {
                Label(t("autofill"),systemImage:"keyboard")
                Spacer()
                if state.canInsert {
                    Image(systemName:"checkmark.circle.fill").foregroundColor(.green)
                        .accessibilityLabel(t("accessEnabled"))
                }
                Button(t(state.canInsert ? "accessManage" : "guide")) { state.showGuide?() }.buttonStyle(GuideAction())
            }
            Text(t(state.canInsert ? "accessHelp" : "accessCopy"))
                .foregroundColor(.secondary).font(.callout).fixedSize(horizontal:false,vertical:true)
            Divider()
            Link(destination:pulseHome) {
                HStack {
                    Label(t("about"),systemImage:"info.circle")
                    Spacer()
                    Image(systemName:"arrow.up.right")
                }.contentShape(Rectangle())
            }.foregroundColor(.blue)
        }
        .toggleStyle(.switch).controlSize(.regular)
        .padding(22).frame(width:406).fixedSize(horizontal:false,vertical:true)
    }
}

final class PreferencesWindow: NSWindow {
    init(state: PulseState, login: LoginItem) {
        super.init(contentRect:.zero, styleMask:[.titled,.closable], backing:.buffered, defer:false)
        title = "Codex Pulse · " + t("settings")
        isReleasedWhenClosed = false
        let view = NSHostingView(rootView: Preferences(state:state, login:login))
        contentView = view
        setContentSize(view.fittingSize)
        center()
    }
}
