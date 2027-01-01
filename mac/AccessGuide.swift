import AppKit
import SwiftUI

struct GuideAction: ButtonStyle {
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
        state.awaitingSettings = !state.canInsert
        let url = URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        openFailed = !NSWorkspace.shared.open(url)
        if openFailed, let settings = NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.systempreferences") {
            NSWorkspace.shared.open(settings)
        }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:15) {
            if state.canInsert {
                Text(t("enabled")).font(.title2).fontWeight(.semibold)
                Text(t("enabledNote"))
                    .fixedSize(horizontal:false,vertical:true)
                Button(t("openSettings"),action:openSettings).buttonStyle(GuideAction())
            } else {
                Text(t("guideTitle")).font(.title2).fontWeight(.semibold)
                Text(t("guideIntro"))
                    .foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                step("1",t("openSettings"),t("path"))
                step("2",t("enable"),t("addApp"))
                step("3",t("auth"),t("authNote"))
                if openFailed { Text(t("manual")).foregroundColor(.orange) }
                HStack {
                    Button(t("openSettings"),action:openSettings).buttonStyle(GuideAction(primary:true))
                    Button(t("finder")) {
                        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
                    }.buttonStyle(GuideAction())
                }
            }
            if state.restartFailed && !state.canInsert {
                Text(t("restartFailed")).foregroundColor(.orange)
            } else if state.restartPending {
                Text(t(state.working ? "restartWaiting" : "restartPending")).foregroundColor(.secondary)
            }
            if !state.canInsert && (!state.restartPending || state.restartFailed) {
                HStack {
                    Text(t("notApplied")).font(.callout).foregroundColor(.secondary)
                    Spacer()
                    Button(t("restart")) { state.restart?() }.buttonStyle(.plain).foregroundColor(.blue)
                        .disabled(state.working || state.asking)
                }
            }
            Divider()
            HStack {
                if !state.canInsert { Text(t("instead")).font(.callout).foregroundColor(.secondary) }
                Spacer()
                Button(state.canInsert ? t("done") : t("skip"),action:close).buttonStyle(GuideAction()).keyboardShortcut(.cancelAction)
            }
        }.padding(20).frame(width:412,alignment:.leading).fixedSize(horizontal:false,vertical:true)
            .background(Color(NSColor.windowBackgroundColor))
    }
}

final class GuideWindow: NSWindow {
    init(state: PulseState) {
        super.init(contentRect:.zero,styleMask:[.titled,.closable],backing:.buffered,defer:false)
        title = "Codex Pulse · " + t("guide")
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
