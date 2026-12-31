import Foundation

@main
enum Tests {
    static func main() throws {
        let window = CGRect(x: 50, y: 90, width: 1280, height: 700)
        let selector = CGRect(x: 988, y: 134, width: 125, height: 24)
        let icon = Placement.icon(in: window, model: selector, offset: nil, collapsed: false)!
        precondition(icon.maxX + Placement.gap == selector.minX && icon.midY == selector.midY)
        let saved = Placement.offset(for: CGPoint(x: icon.midX, y: icon.midY), in: window)
        let next = CGRect(x: -1500, y: -150, width: 1100, height: 650)
        let moved = Placement.icon(in: next, model: nil, offset: saved, collapsed: false)!
        precondition(next.maxX - moved.midX == saved.x && moved.midY - next.minY == saved.y)
        precondition(Placement.icon(in: next, model: selector, offset: nil, collapsed: false) == nil)
        precondition(Placement.icon(in: .zero, model: nil, offset: nil, collapsed: false) == nil)
        precondition(Placement.cocoa(CGRect(x: -100, y: 30, width: 120, height: 760), mainTop: 900).minY == 110)
        let estimated = Placement.icon(in: window, model: nil, offset: nil, collapsed: false)!
        precondition(estimated.midY == window.minY + 37)
        let displays = [
            (CGRect(x: 0, y: 0, width: 1470, height: 956), CGRect(x: 0, y: 66, width: 1470, height: 857)),
            (CGRect(x: -1366, y: -90, width: 1366, height: 768), CGRect(x: -1298, y: -90, width: 1298, height: 741)),
            (CGRect(x: 0, y: 0, width: 1024, height: 600), CGRect(x: 0, y: 90, width: 1024, height: 480))
        ]
        for (screen, visible) in displays {
            for x in [visible.minX + 8, visible.midX, visible.maxX - 32] {
                let anchor = CGRect(x: x, y: visible.minY + 24, width: 26, height: 26)
                for height in [420, 525, 790] {
                    let size = CGSize(width: 354, height: height)
                    let rect = Placement.details(anchor: anchor, size: size, screen: screen, visible: visible)
                    precondition(visible.insetBy(dx: 16, dy: 16).contains(rect))
                    precondition(rect.minY >= anchor.maxY + 36 && rect.minY >= screen.minY + 96)
                    precondition(rect.width == size.width && rect.height > 0 && rect.height <= size.height)
                }
            }
        }
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }
        let file = root.appendingPathComponent("rollout-test-abc123.jsonl")
        let feed = Monitor(root: root)
        try Data().write(to: file)
        let handle = try FileHandle(forWritingTo: file)
        defer { try? handle.close() }
        func send(_ type: String, _ payload: Object) throws {
            let data = try JSONSerialization.data(withJSONObject: ["type":type,"payload":payload])
            try handle.write(contentsOf: data + Data([10]))
        }
        try send("session_meta", ["model_provider":"openai"])
        try send("event_msg", ["type":"task_started","turn_id":"1"])
        try send("turn_context", ["turn_id":"1","model":"gpt-demo","effort":"high"])
        try send("response_item", ["type":"message","role":"user","content":[["text":"只输出 JSON 数组"]]])
        try send("token_usage_record", ["turn_id":"1","turn_token_usage":["reasoning_output_tokens":42]])
        let first = feed.poll()
        precondition(first.running && first.model == "gpt-demo" && first.reasoning == 42 && first.provider == "openai")
        try send("event_msg", ["type":"task_complete","turn_id":"1","last_agent_message":"[1]"])
        precondition(feed.poll().checks == [true])
        try send("event_msg", ["type":"task_started","turn_id":"2"])
        try send("turn_context", ["turn_id":"2","model":"gpt-foo","effort":"low"])
        precondition(feed.poll().issues.count == 2 && feed.poll().qualityIssue == nil)
        try send("event_msg", ["type":"user_message","message":"回答不超过 3 字。"])
        try send("event_msg", ["type":"task_complete","turn_id":"2","last_agent_message":"一二三四"])
        precondition(feed.poll().checks == [true,false])
        precondition(feed.poll().qualityIssue != nil && feed.poll().headline.contains("疑似降智"))
        try handle.write(contentsOf: Data(#"{"type":"compacted","payload":"#.utf8))
        precondition(feed.poll().compactions == 0)
        try handle.write(contentsOf: Data("{}}\n".utf8))
        precondition(feed.poll().compactions == 1 && feed.poll().compactions == 1)
        try send("event_msg", ["type":"task_started","turn_id":"3"])
        for _ in 1...3 {
            try send("event_msg", ["type":"item_completed","item":["type":"CommandExecution","command":["npm","test"],"exit_code":1]])
        }
        precondition(feed.poll().issues.count == 1 && feed.poll().qualityIssue == nil)
        try send("event_msg", ["type":"task_complete","turn_id":"3","last_agent_message":"测试全部通过"])
        precondition(feed.poll().issues.count == 2 && feed.poll().qualityIssue != nil)
        try send("event_msg", ["type":"model_rerouted","to_model":"gpt-another"])
        precondition(feed.poll().model == "gpt-another")
        try Data("bad\n".utf8).write(to: file, options: .atomic)
        precondition(feed.poll().id.isEmpty)
        precondition(Rules("只输出 JSON 数组").failures("{}").count == 1)
        precondition(!Rules("只输出 JSON 或 YAML").active)
        precondition(Rules("不要用代码块").failures("~~~txt\nhi\n~~~").count == 1)
        precondition((try? Fingerprint.validate("[0,1]", expected: 325)) == nil)
        let array = "[" + Array(repeating:"100", count:325).joined(separator:",") + "]"
        precondition((try? Fingerprint.validate(array, expected: 325)) == array)
        precondition((try? Fingerprint.validate("hello" + array, expected: 325)) == nil)
        let library = Fingerprint(resources: URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("vendor/ModelTrace"))
        let fake = root.appendingPathComponent("test-cli")
        let program = """
        #!/bin/sh
        set -eu
        test "$1" = exec
        while [ "$1" != -o ]; do shift; done
        printf '%s' '\(array)' > "$2"
        """
        try program.write(to: fake, atomically: true, encoding: .utf8)
        try fm.setAttributes([.posixPermissions: 0o700], ofItemAtPath: fake.path)
        var steps = [Int]()
        var model = Report()
        model.provider = "openai"; model.model = "gpt-6.3-astra"; model.effort = "high"
        let _ = try Probe().run(model, library: library, cli: fake) { steps.append($0) }
        precondition(steps == [1,2,3])
        model.provider = "custom"
        do {
            _ = try Probe().run(model, library: library, cli: fake) { _ in fatalError() }
            fatalError()
        } catch ProbeError.unknown {}
        print("Passed native monitoring, log rotation, output validation and probe checks.")
    }
}
