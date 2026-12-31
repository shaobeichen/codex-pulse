import AppKit
import SwiftUI

private struct GuideAction: ButtonStyle {
    var primary = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size:13,weight:.medium))
            .foregroundColor(primary ? .white : .primary)
            .padding(.horizontal,12).padding(.vertical,7)
            .background(RoundedRectangle(cornerRadius:7).fill(primary ? Color.blue : Color.secondary.opacity(0.15)))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Keep instructions visible while System Settings is in front.
struct AccessGuide: View {
    @ObservedObject var state: PulseState
    let close: () -> Void
    @State private var openFailed = false

    private func step(_ n: String, _ title: String, _ note: String) -> some View {
        HStack(alignment:.top, spacing:10) {
            Text(n).font(.system(size:12, weight:.semibold)).foregroundColor(.blue)
                .frame(width:22,height:22).background(Circle().fill(Color.blue.opacity(0.1)))
            VStack(alignment:.leading,spacing:4) {
                Text(title).fontWeight(.medium)
                Text(note).font(.callout).foregroundColor(.secondary)
                    .fixedSize(horizontal:false,vertical:true)
            }
        }
    }
    private func openSettings() {
        let url = URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        openFailed = !NSWorkspace.shared.open(url)
        if openFailed, let settings = NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.systempreferences") {
            NSWorkspace.shared.open(settings)
        }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:15) {
            if state.canInsert {
                Text("已开启自动填入").font(.title2).fontWeight(.semibold)
                Text("回到 Codex，点浮标，选择「鹈鹕生图」或「数字指纹」。确认草稿后再发送。")
                    .fixedSize(horizontal:false,vertical:true)
            } else {
                Text("让 Pulse 直接填入提示词").font(.title2).fontWeight(.semibold)
                Text("辅助功能允许应用控制其他应用。Pulse 用它定位模型按钮和填写草稿，不会自动发送。")
                    .foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                step("1","打开辅助功能设置","系统设置 → 隐私与安全性 → 辅助功能")
                step("2","打开 Codex Pulse 旁的开关","找不到应用？点下方「在访达中显示」，将 Codex Pulse.app 拖进辅助功能列表，也可以点列表下的「＋」添加。")
                step("3","按系统提示确认","使用触控 ID 或输入 Mac 密码。授权后此窗口会自动更新。")
                if openFailed { Text("未能直达，请按第 1 步手动打开。").foregroundColor(.orange) }
                HStack {
                    Button("打开辅助功能设置",action:openSettings).buttonStyle(GuideAction(primary:true))
                    Button("在访达中显示") {
                        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
                    }.buttonStyle(GuideAction())
                }
            }
            Divider()
            HStack {
                if !state.canInsert { Text("也可以只复制，用 ⌘V 粘贴。").font(.callout).foregroundColor(.secondary) }
                Spacer()
                Button(state.canInsert ? "完成" : "暂不开启",action:close).buttonStyle(GuideAction()).keyboardShortcut(.cancelAction)
            }
        }.padding(20).frame(width:366,alignment:.leading).fixedSize(horizontal:false,vertical:true)
            .background(Color(NSColor.windowBackgroundColor))
    }
}

final class GuideWindow: NSWindow {
    init(state: PulseState) {
        super.init(contentRect:.zero,styleMask:[.titled,.closable],backing:.buffered,defer:false)
        title = "Codex Pulse · 自动填入"
        isReleasedWhenClosed = false
        level = .floating
        hidesOnDeactivate = false
        collectionBehavior = [.moveToActiveSpace,.fullScreenAuxiliary]
        let view = NSHostingView(rootView:AccessGuide(state:state) { [weak self] in self?.close() })
        contentView = view
        setContentSize(view.fittingSize)
        if let screen = NSScreen.main {
            let area = screen.visibleFrame
            setFrameTopLeftPoint(NSPoint(x:area.minX+20,y:area.midY+frame.height/2))
        }
    }
}
