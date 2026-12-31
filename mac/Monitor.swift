import Foundation

typealias Object = [String: Any]
extension String {
    func matches(_ pattern: String) -> Bool {
        range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }
    func match(_ pattern: String) -> String? {
        guard let range = range(of: pattern, options: [.regularExpression, .caseInsensitive]) else { return nil }
        return String(self[range])
    }
}

struct Rules {
    var json = false, fences = false
    var shape = ""
    var limit: Int?
    var active: Bool { json || fences || limit != nil }
    init(_ prompt: String = "") {
        let p = String(prompt.suffix(32000))
            .replacingOccurrences(of: #"(?ms)(\x60{3}|~~~).*?(?:\1|\z)|\x60[^\x60\n]*\x60|^>[^\n]*"#, with: "", options: .regularExpression)
        let start = #"(?:^|[。！？；，、：,;:\n])[ \t]*"#
        let req = p.match(start + #"(?:(?:请)?[只仅](?:能)?(?:输出|返回|回复)[ ]*(?:有效的?|合法的?|纯)?[ ]*JSON|(?:please )?(?:output|return) (?:only json|json only))(?![a-z0-9_]| *(?:或|or\b|schema\b|lines\b)) *(?:数组|对象|array\b|object\b)?"#)
        json = req != nil
        if let req = req {
            if req.matches("数组|array") { shape = "数组" }
            if req.matches("对象|object") { shape = "对象" }
        }
        fences = p.matches(start + #"(?:(?:请)?(?:不要|禁止|不得)(?:用|使用|输出|包含)?(?: *Markdown *)?代码块|no code (?:blocks|fences)\b)"#)
        if let cap = p.match(start + #"(?:请)?(?:全文|回复|回答|输出|总字数)?(?:不要超过|不超过|最多|控制在) *[1-9]\d{0,4} *(?:个字符|字)(?:以内|之内)?(?=[。！？；，,;.\s]|$)"#) {
            limit = Int(cap.filter { $0.isNumber })
        }
    }
    func failures(_ text: String) -> [String] {
        var reasons = [String]()
        if json {
            if let obj = try? JSONSerialization.jsonObject(with: Data(text.utf8), options: .fragmentsAllowed) {
                if (shape == "数组" && !(obj is [Any])) || (shape == "对象" && !(obj is Object)) {
                    reasons.append("要求 JSON \(shape)，实际类型不符")
                }
            } else { reasons.append("回复无法直接解析为 JSON") }
        }
        if fences && text.matches(#"(?m)^ {0,3}(?:\x60{3}|~~~)"#) { reasons.append("回复中出现了禁止的代码块") }
        if let n = limit, text.filter({ !$0.isWhitespace }).count > n { reasons.append("回复超过 \(n) 字（含标点）") }
        return reasons
    }
}

struct Report {
    var id = "", model = "", effort = "", provider = ""
    var date = Date.distantPast
    var compactions = 0, attempts = 0
    var reasoning: Int?
    var checks = [Bool]()
    var issues = [String]()
    var running = false, checked = false
    var qualityIssue: String?
    var headline: String {
        if id.isEmpty { return "等待 Codex 对话" }
        if qualityIssue != nil { return "疑似降智 · 建议复核" }
        if !issues.isEmpty { return "状态有变化" }
        if running { return "正在观察本轮" }
        return checked ? "本轮要求通过" : "本轮质量未知"
    }
    var note: String {
        if let issue = qualityIssue { return issue }
        if let first = issues.first { return first }
        if id.isEmpty { return "在本机发送一条 Codex 消息后再查看。" }
        if running { return "跟踪可见的配置变化与执行异常。" }
        return checked ? "仅核验可识别的输出要求，未验证事实。" : "未找到可自动核验的明确要求。"
    }
    mutating func warn(_ reason: String, quality: Bool = false) {
        if quality { qualityIssue = reason }
        guard !issues.contains(reason) else { return }
        issues.insert(reason, at: 0)
        issues = Array(issues.prefix(5))
    }
}

struct Session {
    var report = Report()
    var turn = "", rules = Rules(), finished = false, child = false
    var prior = "", priorEffort = "", lastFailed = "", repeats = 0
    var failedTest = false, compactNotice = false
    mutating func begin(_ id: String) {
        if id == turn && !id.isEmpty { return }
        prior = report.model
        priorEffort = report.effort
        turn = id
        rules = Rules()
        report.issues.removeAll(); report.qualityIssue = nil
        report.model = ""; report.effort = ""; report.reasoning = nil
        report.checked = false; report.running = true; report.attempts = 0
        lastFailed = ""; repeats = 0; failedTest = false; compactNotice = false; finished = false
    }
    mutating func model(_ value: Any?) {
        guard let name = value as? String, name.matches(#"^[a-z0-9][a-z0-9_.:/+-]{0,95}$"#) else { return }
        let old = report.model.isEmpty ? prior : report.model
        if !old.isEmpty && old != name { report.warn("模型标识变化  \(old) → \(name)") }
        report.model = name
    }
    mutating func finish(_ answer: String?) {
        guard !finished else { return }
        report.running = false; finished = true
        guard let answer = answer, !answer.isEmpty else { return }
        if failedTest && answer.matches(#"测试(?:已)?全部通过|所有测试(?:均|已)?通过|all tests (?:passed|pass)\b"#) {
            report.warn("曾有测试命令失败，请核对通过依据", quality: true)
        }
        if rules.active {
            let failures = rules.failures(answer)
            report.checked = true
            report.checks = Array((report.checks + [failures.isEmpty]).suffix(10))
            for item in failures { report.warn(item, quality: true) }
            if !failures.isEmpty && report.checks.suffix(5).filter({ !$0 }).count >= 2 {
                report.warn("近期多次漏掉明确要求，建议新对话复测", quality: true)
            }
        }
    }
    mutating func command(_ item: Object) {
        guard let cmd = item["command"] as? [String], let code = item["exit_code"] as? Int else { return }
        let text = cmd.joined(separator: " ")
        if text.matches(#"\b(pytest|unittest|cargo test|swift test|npm test|pnpm test|go test|xcodebuild test)\b"#) { failedTest = code != 0 }
        if code == 0 { lastFailed = ""; repeats = 0; return }
        // Only keep a short-lived process-specific hash of the command.
        let hash = String(text.hashValue)
        repeats = lastFailed == hash ? repeats + 1 : 1
        lastFailed = hash
        if repeats >= 3 { report.warn("同一命令连续失败至少 3 次") }
    }
    mutating func ingest(_ row: Object) {
        guard !child, let type = (row["type"] ?? row["method"]) as? String else { return }
        let p = row["payload"] as? Object ?? row["params"] as? Object ?? [:]
        let event = p["type"] as? String ?? ""
        let id = p["turn_id"] as? String ?? ""
        switch type {
        case "session_meta":
            child = (p["source"] as? Object)?["subagent"] != nil || p["source"] as? String == "subagent"
            report.provider = p["model_provider"] as? String ?? ""
        case "turn_context":
            if !id.isEmpty { begin(id) }
            model(p["model"])
            if let effort = p["effort"] as? String, effort.matches("^[a-z0-9_-]{1,20}$") {
                let previous = report.effort.isEmpty ? priorEffort : report.effort
                if !previous.isEmpty && previous != effort { report.warn("推理设置变化  \(previous) → \(effort)") }
                report.effort = effort
            }
        case "token_usage_record":
            if !id.isEmpty && !turn.isEmpty && id != turn { return }
            model(p["model"]); report.attempts += 1
            if let usage = p["turn_token_usage"] as? Object { report.reasoning = usage["reasoning_output_tokens"] as? Int }
        case "compacted":
            if !compactNotice { report.compactions += 1 }
            compactNotice = false; report.warn("上下文已压缩，请核对早期要求")
        case "model/rerouted":
            report.warn("记录显示本轮发生模型重路由"); model(p["toModel"])
        case "response_item":
            if event == "message", p["role"] as? String == "user", let parts = p["content"] as? [Object] {
                if finished { begin("") }
                rules = Rules(parts.compactMap { $0["text"] as? String }.joined(separator: "\n"))
            }
        case "event_msg":
            switch event {
            case "task_started": begin(id)
            case "task_complete":
                if id == turn || turn.isEmpty || id.isEmpty { finish(p["last_agent_message"] as? String) }
            case "turn_aborted": report.running = false; finished = true
            case "user_message": rules = Rules(p["message"] as? String ?? "")
            case "model_rerouted":
                report.warn("记录显示本轮发生模型重路由"); model(p["to_model"] ?? p["toModel"])
            case "context_compacted":
                if !report.issues.contains("上下文已压缩，请核对早期要求") {
                    report.compactions += 1; compactNotice = true
                }
                report.warn("上下文已压缩，请核对早期要求")
            case "error": report.warn("本轮出现请求或执行错误")
            case "item_completed":
                if let item = p["item"] as? Object, item["type"] as? String == "CommandExecution" { command(item) }
            default: break
            }
        default: break
        }
    }
}

// Keep incomplete JSONL records across polls. Ignore oversized individual lines.
final class Reader {
    var session = Session()
    var offset: UInt64 = 0
    var partial = Data()
    var discard = false
    var inode: UInt64 = 0
    func update(_ file: URL, size: UInt64, node: UInt64) throws {
        if node != inode || size < offset {
            session = Session(); offset = 0; partial = Data(); discard = false; inode = node
        }
        guard size > offset else { return }
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        if offset == 0 && size > 16 * 1024 * 1024 {
            // Preserve session metadata (provider and subagent marker) for long logs.
            if let prefix = try handle.read(upToCount: 512 * 1024), let end = prefix.firstIndex(of: 10) {
                parse(Data(prefix[..<end]))
            }
            offset = size - 16 * 1024 * 1024; discard = true
        }
        try handle.seek(toOffset: offset)
        while offset < size, let data = try handle.read(upToCount: Int(min(256 * 1024, size - offset))), !data.isEmpty {
            offset += UInt64(data.count)
            var start = data.startIndex
            for end in data.indices where data[end] == 10 {
                if !discard {
                    partial.append(data[start..<end])
                    parse(partial)
                }
                discard = false; partial.removeAll(keepingCapacity: false)
                start = end + 1
            }
            if !discard { partial.append(data[start...]) }
            if partial.count > 2 * 1024 * 1024 { discard = true; partial.removeAll() }
        }
    }
    func parse(_ line: Data) {
        guard let row = try? JSONSerialization.jsonObject(with: line) as? Object else { return }
        session.ingest(row)
    }
}

final class Monitor {
    let root: URL
    init(root: URL) { self.root = root }
    var readers = [URL: Reader]()
    var files = [URL]()
    var lastScan = Date.distantPast
    func poll() -> Report {
        let fm = FileManager.default
        if Date().timeIntervalSince(lastScan) > 8 {
            lastScan = Date()
            files = []
            let keys: [URLResourceKey] = [.isRegularFileKey, .isSymbolicLinkKey, .contentModificationDateKey]
            if let all = fm.enumerator(at: root, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]) {
                for case let url as URL in all where url.pathExtension == "jsonl" && url.lastPathComponent.hasPrefix("rollout-") {
                    guard let attr = try? url.resourceValues(forKeys: Set(keys)), attr.isRegularFile == true,
                          attr.isSymbolicLink == false, let date = attr.contentModificationDate,
                          Date().timeIntervalSince(date) < 86400 * 7 else { continue }
                    files.append(url)
                }
            }
            readers = readers.filter { files.contains($0.key) }
        }
        let recent = files.compactMap { file -> (URL, Date, UInt64, UInt64)? in
            guard let a = try? fm.attributesOfItem(atPath: file.path), (a[.type] as? FileAttributeType) == .typeRegular,
                  let date = a[.modificationDate] as? Date, let size = a[.size] as? UInt64,
                  let node = a[.systemFileNumber] as? UInt64 else { return nil }
            return (file, date, size, node)
        }.sorted { $0.1 > $1.1 }
        for (file, date, size, node) in recent.prefix(10) {
            let reader = readers[file] ?? Reader()
            readers[file] = reader
            do { try reader.update(file, size: size, node: node) } catch { continue }
            if reader.session.child || reader.session.turn.isEmpty { continue }
            var result = reader.session.report
            result.date = date
            result.id = String(file.deletingPathExtension().lastPathComponent.suffix(6))
            return result
        }
        return Report()
    }
}
