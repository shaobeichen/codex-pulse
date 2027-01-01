import AppKit
import ServiceManagement
import SwiftUI

@main
enum PreferencesTests {
    static func main() throws {
        let suite = "pulse-test-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName:suite) }
        var actual: LoginItem.Status = .notRegistered
        var changes = [Bool]()
        let login = LoginItem(defaults:defaults,read:{ actual }) { enabled in
            changes.append(enabled)
            actual = enabled ? .enabled : .notRegistered
        }
        login.firstLaunch()
        login.firstLaunch()
        precondition(login.enabled && changes == [true])
        login.set(false)
        login.firstLaunch()
        precondition(!login.enabled && changes == [true,false])
        login.set(true)
        actual = .requiresApproval
        login.refresh()
        precondition(!login.enabled && login.message == t("loginApproval"))
        actual = .notRegistered
        login.refresh()
        login.firstLaunch()
        precondition(!login.enabled && changes == [true,false,true])
        let denied = LoginItem(defaults:defaults,read:{ .notRegistered }) { _ in throw CocoaError(.fileWriteNoPermission) }
        denied.set(true)
        precondition(!denied.enabled && denied.failed)
        print("Login item default, opt-out, system changes and failure handling passed.")

        var access = AccessStatus()
        let time = Date()
        access.update(trusted:false, disabled:true)
        precondition(access.mode == .denied)
        access.update(trusted:true, disabled:false)
        precondition(access.mode == .ready)
        access.update(trusted:false, disabled:false)
        precondition(access.mode == .denied)
        access.update(trusted:true, disabled:true, now:time)
        precondition(access.mode == .checking)
        access.update(trusted:true, disabled:false, now:time.addingTimeInterval(1))
        precondition(access.mode == .ready)
        access.update(trusted:true, disabled:true, now:time.addingTimeInterval(2))
        access.update(trusted:true, disabled:true, now:time.addingTimeInterval(4))
        precondition(access.mode == .restart)
        print("Accessibility grant, revoke, temporary delay and persistent API failure passed.")

        _ = NSApplication.shared
        let state = PulseState()
        let old = state.language
        defer { state.language = old }
        let app = AppDelegate(root:FileManager.default.temporaryDirectory)
        let expected = ["zh":"设置","en":"Settings","ja":"設定"]
        let guide = ["zh":"让浮标跟随模型按钮","en":"Keep the badge beside the model picker","ja":"モデル選択欄の横にアイコンを表示"]
        let prompts = Shortcuts.shared!
        var drafts = Set<String>()
        for code in ["zh","en","ja"] {
            state.language = code
            precondition(UIStrings.current == code && t("guideTitle") == guide[code])
            let menu = app.statusMenu()
            let commands = menu.items.map { $0.title }
            precondition(commands.first == t("launchLogin") && commands.contains(expected[code]!) && commands.last == t("quit"))
            drafts.insert(prompts.prompt(307))
            if CommandLine.arguments.contains("--render") {
                try render(Preferences(state:state,login:login), "settings-"+code)
                try render(AccessGuide(state:state,close:{}), "guide-"+code)
            }
        }
        precondition(drafts.count == 3)
        print("Live language selection, status menus, guides and test prompts passed.")
    }

    static func render<V: View>(_ view: V, _ name: String) throws {
        let hosted = NSHostingView(rootView:view.background(Color(NSColor.windowBackgroundColor)))
        hosted.frame.size = hosted.fittingSize
        hosted.layoutSubtreeIfNeeded()
        let bitmap = hosted.bitmapImageRepForCachingDisplay(in:hosted.bounds)!
        hosted.cacheDisplay(in:hosted.bounds,to:bitmap)
        try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/"+name+".png"))
    }
}
