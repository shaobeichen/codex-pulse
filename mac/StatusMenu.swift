import AppKit
import ServiceManagement

extension AppDelegate {
    func applicationDidBecomeActive(_ notification: Notification) {
        loginItem.refresh()
        state.refreshPermission()
    }

    @objc func statusClick() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            guard let button = item.button else { return }
            popover.performClose(nil)
            badge?.dismissDetails()
            loginItem.refresh()
            statusMenu().popUp(positioning:nil, at:NSPoint(x:0,y:button.bounds.maxY), in:button)
        } else {
            toggle()
        }
    }

    func statusMenu() -> NSMenu {
        let menu = NSMenu()
        menu.appearance = NSAppearance(named:.aqua)
        func add(_ title:String, _ action:Selector, _ key:String = "") -> NSMenuItem {
            let command = menu.addItem(withTitle:t(title), action:action, keyEquivalent:key)
            command.target = self
            return command
        }
        let launch = add("launchLogin",#selector(toggleLogin))
        launch.state = loginItem.enabled ? .on : .off
        if loginItem.status == .requiresApproval {
            _ = add("loginManage", #selector(manageLogin))
        }
        _ = add("settings", #selector(showPreferences), ",")
        menu.addItem(.separator())
        _ = add("quit", #selector(quitPulse), "q")
        return menu
    }
    @objc private func manageLogin() { SMAppService.openSystemSettingsLoginItems() }
    @objc private func toggleLogin() {
        loginItem.refresh()
        if loginItem.status == .requiresApproval {
            manageLogin()
            return
        }
        loginItem.set(!loginItem.enabled)
        if loginItem.message != nil { showPreferences() }
    }
    @objc private func showPreferences() {
        loginItem.refresh()
        state.refreshPermission()
        if preferencesWindow == nil { preferencesWindow = PreferencesWindow(state:state, login:loginItem) }
        NSApp.activate(ignoringOtherApps:true)
        preferencesWindow?.makeKeyAndOrderFront(nil)
    }
    @objc private func quitPulse() { NSApp.terminate(nil) }

    // Only after the user opens the guide's System Settings link, check once
    // for the case where this process has cached the old permission state.
    func checkAfterSettings() {
        guard state.awaitingSettings, !state.canInsert else { return }
        if NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.systempreferences" {
            state.sawSettings = true
            return
        }
        guard state.sawSettings, let executable = Bundle.main.executableURL else { return }
        state.awaitingSettings = false
        state.sawSettings = false
        let check = Process()
        check.executableURL = executable
        check.arguments = ["--check-access"]
        check.terminationHandler = { [weak self] process in
            guard process.terminationReason == .exit, process.terminationStatus == 0 else { return }
            DispatchQueue.main.async {
                guard let owner = self, !owner.state.canInsert else { return }
                owner.state.freshGrant = true
                owner.state.refreshPermission()
            }
        }
        try? check.run()
    }

    func restartForAccess() {
        guard !restarting, !state.working else { return }
        restarting = true
        autoRestarted = true
        state.restartFailed = false
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        config.activates = false
        config.arguments = ["--after-access-restart", String(ProcessInfo.processInfo.processIdentifier)]
            + (guide?.isVisible == true ? ["--show-guide"] : [])
            + (state.paused ? ["--paused"] : [])
        UserDefaults.standard.synchronize()
        NSWorkspace.shared.openApplication(at:Bundle.main.bundleURL, configuration:config) { app, error in
            DispatchQueue.main.async {
                guard error == nil, let child = app, child.processIdentifier != ProcessInfo.processInfo.processIdentifier else {
                    self.restarting = false
                    self.state.restartFailed = true
                    return
                }
                NSApp.terminate(nil)
            }
        }
    }
}
