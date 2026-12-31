import AppKit
import ApplicationServices
import SwiftUI

// Bind to the app that owned the badge before the click. Never synthesize
// Return or click an estimated coordinate. Only target an editable composer.
enum Composer {
    static func attribute(_ element: AXUIElement, _ key: String) -> CFTypeRef? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, key as CFString, &result) == .success else { return nil }
        return result
    }
    static func element(_ parent: AXUIElement, _ key: String) -> AXUIElement? {
        guard let child = attribute(parent,key), CFGetTypeID(child) == AXUIElementGetTypeID() else { return nil }
        return (child as! AXUIElement)
    }
    static func bounds(_ el: AXUIElement) -> CGRect? {
        guard let p = attribute(el,kAXPositionAttribute), let s = attribute(el,kAXSizeAttribute),
              CFGetTypeID(p) == AXValueGetTypeID(), CFGetTypeID(s) == AXValueGetTypeID() else { return nil }
        var origin = CGPoint.zero, size = CGSize.zero
        guard AXValueGetValue(p as! AXValue,.cgPoint,&origin),
              AXValueGetValue(s as! AXValue,.cgSize,&size) else { return nil }
        return CGRect(origin:origin,size:size)
    }
    static func find(_ app: AXUIElement) -> AXUIElement? {
        guard let window = element(app,kAXFocusedWindowAttribute), let frame = bounds(window) else { return nil }
        func composer(_ item: AXUIElement) -> Bool {
            guard let role = attribute(item,kAXRoleAttribute) as? String,
                  ["AXTextArea","AXTextField"].contains(role),
                  let rect = bounds(item), rect.width > 160, rect.height >= 12,
                  rect.maxY > frame.maxY - 190, rect.midX >= frame.midX - 10,
                  frame.contains(CGPoint(x:rect.midX,y:rect.midY)),
                  (attribute(item,kAXSubroleAttribute) as? String) != "AXSecureTextField" else { return false }
            let name = ["AXPlaceholderValue","AXIdentifier","AXDescription","AXTitle"].compactMap {
                attribute(item,$0) as? String
            }.joined(separator:" ")
            if name.matches("search|find|terminal|搜索|查找|终端|password|密码|検索|ターミナル|パスワード") { return false }
            return role == "AXTextArea" || name.matches("message|prompt|ask|codex|输入|消息|提问|質問|メッセージ|入力")
        }
        if let item = element(app,kAXFocusedUIElementAttribute), composer(item) { return item }
        for dy in [82,68,106,135] {
            var hit: AXUIElement?
            guard AXUIElementCopyElementAtPosition(app,Float(frame.midX+50),Float(frame.maxY)-Float(dy),&hit) == .success else { continue }
            for _ in 0..<6 {
                guard let node = hit else { break }
                if composer(node) { return node }
                hit = element(node,kAXParentAttribute)
            }
        }
        return nil
    }
    static func insert(_ prompt: String, pid: pid_t) -> Bool {
        guard AXIsProcessTrusted(), let host = NSWorkspace.shared.frontmostApplication,
              host.processIdentifier == pid, ["com.openai.codex","com.openai.chat"].contains(host.bundleIdentifier ?? "") else { return false }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app,0.12)
        guard let field = find(app) else { return false }
        AXUIElementSetAttributeValue(field,kAXFocusedAttribute as CFString,kCFBooleanTrue)
        guard let focus = element(app,kAXFocusedUIElementAttribute), CFEqual(field,focus),
              let old = attribute(field,kAXValueAttribute) as? String else { return false }
        var range = CFRange(location:old.utf16.count,length:0)
        if !old.isEmpty {
            guard let end = AXValueCreate(.cfRange,&range),
                  AXUIElementSetAttributeValue(field,kAXSelectedTextRangeAttribute as CFString,end) == .success else { return false }
        }
        let text = (old.isEmpty ? "" : " ") + prompt
        guard NSWorkspace.shared.frontmostApplication?.processIdentifier == pid else { return false }
        if AXUIElementSetAttributeValue(field,kAXSelectedTextAttribute as CFString,text as CFString) == .success {
            return true
        }
        // Some web-backed editors allow selecting a range but only accept paste.
        guard let focused = element(app,kAXFocusedUIElementAttribute), CFEqual(field,focused),
              attribute(field,kAXValueAttribute) as? String == old,
              let down = CGEvent(keyboardEventSource:nil,virtualKey:9,keyDown:true),
              let up = CGEvent(keyboardEventSource:nil,virtualKey:9,keyDown:false),
              NSWorkspace.shared.frontmostApplication?.processIdentifier == pid else { return false }
        NSPasteboard.general.clearContents()
        guard NSPasteboard.general.setString(text,forType:.string) else { return false }
        down.flags = .maskCommand
        up.flags = .maskCommand
        down.postToPid(pid)
        up.postToPid(pid)
        return true
    }
}

private struct PromptButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size:12,weight:.medium))
            .foregroundColor(Color(red:0.09,green:0.45,blue:0.90))
            .padding(.vertical,9)
            .background(RoundedRectangle(cornerRadius:8).fill(Color.blue.opacity(configuration.isPressed ? 0.23 : 0.11)))
            .contentShape(Rectangle())
    }
}

struct QuickPanel: View {
    @ObservedObject var state: PulseState
    let prompts: Shortcuts
    var batch: ConversationSamples { state.report.conversation }
    private func shortcut(_ title: String, icon: String, prompt: String) -> some View {
        Button { state.insertPrompt?(prompt) } label: {
            HStack(spacing:4) { Image(systemName:icon); Text(title) }.frame(maxWidth:.infinity)
        }.help(prompt)
         .onDrag { NSItemProvider(object:prompt as NSString) }
    }
    var body: some View {
        VStack(spacing:8) {
            HStack(spacing:7) {
                Button { state.ask(.quick) } label: {
                    HStack(spacing:4) { Image(systemName:"bolt.fill"); Text(t("quick")) }.frame(maxWidth:.infinity)
                }.disabled(state.paused || state.report.model.isEmpty)
                 .opacity(state.paused || state.report.model.isEmpty ? 0.45 : 1)
                shortcut(t("pelican"),icon:"bird",prompt:prompts.pelican)
                shortcut(t("numbers"),icon:"number",prompt:prompts.prompt(batch.next(prompts)))
            }.buttonStyle(PromptButton()).lineLimit(1).minimumScaleFactor(0.76)
            if !state.canInsert || !state.composerMessage.isEmpty {
                HStack {
                    Text(state.composerMessage.isEmpty ? t("copy") : state.composerMessage)
                        .foregroundColor(.secondary)
                    Spacer(minLength:3)
                    if !state.canInsert {
                        Button(t("guide")) { state.showGuide?() }.buttonStyle(.plain).foregroundColor(.blue)
                    }
                }.font(.caption)
            }
        }
    }
}
