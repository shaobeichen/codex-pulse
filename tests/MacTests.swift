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
                for height in [180, 201, 420, 525, 790] {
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
        let library = Fingerprint(resources: Bundle.main.resourceURL!)
        try SingleTests.run(library)
        precondition(!Rules("JSON 配列だけを返してください。").failures("{}").isEmpty)
        precondition(!Rules("JSON の例を見せてください。").active)
        let prompts = Shortcuts.shared!
        var conversation = Session()
        conversation.report.id = "sample"
        for (i,n) in prompts.counts.enumerated() {
            conversation.begin(String(i))
            conversation.model("gpt-demo")
            conversation.report.effort = "high"
            conversation.prompt("draft " + prompts.prompt(n))
            let values = (0..<n).map { ($0 * 37 + i) % 355 + 1 }
            conversation.finish(String(describing:values))
            precondition(conversation.report.conversation.count == i+1, conversation.report.conversation.warning)
            let indicator = Assessment(conversation.report,records:[])
            precondition(!conversation.report.checked && indicator.signal == .stable && (indicator.identity.weight != nil) == (i == 2))
        }
        var batch = conversation.report.conversation
        precondition(batch.ranking.count == 1 && batch.ranking.first?.model == "gpt-6.2-sol")
        precondition(abs(batch.ranking[0].in_library_probability - 0.988914) < 0.00001)
        precondition(batch.warning == t("weak"))
        batch.align(model:"gpt-demo", effort:"low",provider:"",now:Date())
        precondition(batch.count == 0)
        batch.add(array,expected:307,library:library)
        batch.add(array,expected:319,library:library)
        precondition(batch.count == 1 && batch.warning.contains("重复"))
        batch.align(model:"gpt-demo",effort:"low",provider:"",now:Date().addingTimeInterval(1801))
        precondition(batch.count == 0)
        print("Passed shared in-chat prompts, replay rejection, 3-sample ranking and scope.")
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
        var clicks = [Int]()
        do {
            _ = try Probe().run(model,library:library,kind:.full,cli:fake) { clicks.append($0) }
            fatalError("Constant samples should be rejected")
        } catch ProbeError.fpShape {}
        precondition(clicks == [1,2,3])
        var once = [Int]()
        let one = try Probe().run(model,library:library,kind:.single,cli:fake) { once.append($0) }
        precondition(once == [1] && one.kind.cost == 1 && one.single?.label == "fpShape")
        model.thread = "current"
        let measured = TestRecord(model,kind:.single,single:one.single)
        let id = Assessment(model,records:[measured]).identity
        precondition(id.label == t("fpShape") && id.weight == nil && id.model == nil)
        model.thread = "other"
        precondition(Assessment(model,records:[measured]).identity.model == nil)
        model.provider = "custom"
        do {
            _ = try Probe().run(model, library: library, cli: fake) { _ in fatalError() }
            fatalError()
        } catch ProbeError.unknown {}
        let big = root.appendingPathComponent("oversized.jsonl")
        let prefix = #"{"timestamp":"2026-12-31T08:52:08.401Z","ordinal":100,"type":"compacted","payload":{"history":""#
        let huge = prefix + String(repeating:"x", count: 3 * 1024 * 1024) + "\"}}\n"
        try huge.write(to:big, atomically:true, encoding:.utf8)
        let reader = Reader()
        try reader.update(big,size:UInt64(huge.utf8.count),node:1)
        precondition(reader.session.report.compactions == 1)
        var history = Session()
        history.report.id = "abcdef"; history.report.thread = "full-thread"
        history.report.provider = "openai"
        for i in 1...12 {
            history.begin(String(i))
            history.prompt("给出不同的回答 " + String(i))
            history.model("gpt-6.3-astra"); history.report.effort = "high"
            history.finish("回答 " + String(i))
        }
        var report = history.report
        precondition(report.stable == 10 && report.checks.isEmpty)
        precondition(Assessment(report, records: []).signal == .stable)
        report.contextLimit = 1000; report.inputTokens = 830
        precondition(report.loadPercent == 83 && Assessment(report, records: []).signal == .stable)
        let now = Date()
        let fp = TestRecord(report, kind: .fingerprint, candidate: report.model, date: now)
        precondition(Assessment(report, records:[fp],now:now).identity.model == report.model)
        var compact = report
        compact.warn("上下文已压缩，请核对早期要求")
        precondition(Assessment(compact, records:[]).signal == .stable)
        let combined = Assessment(compact,records:[fp],now:now)
        precondition(combined.title == t("clear") && combined.reason.contains("压缩"))
        let wrong = TestRecord(report, kind:.fingerprint, candidate:"gpt-5.4",date:now)
        precondition(Assessment(report, records:[wrong], now:now).identity.label == t("different"))
        let missed = TestRecord(report, kind:.quick, misses:[0,2], date:now)
        let good = TestRecord(report, kind:.quick, misses:[],date:now.addingTimeInterval(1))
        let later = now.addingTimeInterval(2)
        precondition(Assessment(report, records:[missed,fp], now:later).signal == .risk)
        precondition(Assessment(report, records:[good,missed], now:later).reason == t("quickScore",4))
        precondition(Assessment(report, records:[fp],now:now.addingTimeInterval(1801)).samples.isEmpty)
        var other = report
        other.thread = "different"; precondition(!good.applies(to:other,now:later))
        other = report; other.effort = "low"; precondition(!good.applies(to:other,now:later))
        other = report; other.model = "gpt-other"; precondition(!good.applies(to:other,now:later))
        report.warn("格式不符",quality:true)
        precondition(Assessment(report, records:[good],now:later).signal == .caution)
        report.warn("近期多次漏掉明确要求",quality:true)
        precondition(Assessment(report, records:[good],now:later).signal == .risk)
        let rejected = TestRecord(report,kind:.fingerprint,top:Match(model:"test",in_library_probability:0.98),date:now)
        let estimate = Assessment(report,records:[rejected],now:later).identity
        precondition(estimate.model == "test" && estimate.weight == 0.98 && estimate.label == t("weak"))
        precondition(UIStrings.language("zh-Hant") == "zh" && UIStrings.language("ja_JP") == "ja" && UIStrings.language("fr") == "en")
        for _ in 1...50 {
            let quick = QuickCheck()
            precondition(quick.grade(String(describing: quick.expected)) == [])
            var bad = quick.expected; bad[1] += 1
            precondition(quick.grade(String(describing:bad)) == [1])
            precondition(quick.grade("[1,2,3]") == nil && quick.grade("no") == nil)
        }
        for i in 13...14 {
            history.begin(String(i)); history.prompt("不同问题 " + String(i))
            history.finish(String(repeating:"test", count:30))
        }
        precondition(history.report.issues.first?.contains("完全相同") == true)
        history.begin("15"); history.finish(" ")
        precondition(history.report.issues.first?.contains("为空") == true)
        let quickCLI = root.appendingPathComponent("quick-cli")
        try program.replacingOccurrences(of: array, with:"[9999,9999,9999,9999]").write(to:quickCLI,atomically:true,encoding:.utf8)
        try fm.setAttributes([.posixPermissions: 0o700], ofItemAtPath:quickCLI.path)
        var calls = 0
        let scored = try Probe().run(report, library:library, kind:.quick, cli:quickCLI) { _ in calls += 1 }
        precondition(calls == 1 && scored.misses == [0,1,2,3])
        print("Passed history, evidence priority, expiry, scope, quick grading and simulated CLI checks.")
        print("Passed native monitoring, log rotation, output validation and probe checks.")
    }
}
