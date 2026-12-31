import Foundation

/// Equivalent forms vary the inputs. No conversation text enters the challenge.
struct QuickCheck {
    static let labels = ["条件筛选", "多步计算", "先后顺序", "约束推理"]
    let prompt: String
    let expected: [Int]

    init() {
        let values = Array(10...59).shuffled().prefix(12).map { $0 }
        let a = Int.random(in: 3...12), b = Int.random(in: 2...9)
        let c = Int.random(in: 2...8), d = Int.random(in: 11...22)
        let order = Array(1...6).shuffled()
        let links = (0..<5).map { "\(order[$0])在\(order[$0+1])前" }.shuffled().joined(separator:"，")
        let rank = Int.random(in: 2...5)
        let wheels = Int.random(in: 4...17), bikes = Int.random(in: 7...22)
        let sum = values.filter { $0 % 2 == 1 && $0 % 3 != 0 }.reduce(0,+)
        expected = [sum, (a + b) * c - d, order[rank-1], wheels]
        prompt = """
        独立完成以下四道题，不使用工具或代码。只返回按题序排列的四个整数构成的 JSON 数组，不加解释或代码围栏。
        1. 在 \(values) 中，将所有不能被 3 整除的奇数相加，若没有则为 0。
        2. 余额为 \(a)，先增加 \(b)，把新余额变为其 \(c) 倍，最后扣 \(d)，余额是多少？
        3. 编号 1 到 6 各出现一次。\(links)。从前往后第 \(rank) 个编号是几？
        4. 两轮车与四轮车共 \(bikes+wheels) 辆，共 \(2*bikes+4*wheels) 个轮子。四轮车有几辆？
        """
    }

    func grade(_ text: String) -> [Int]? {
        guard text.utf8.count < 2000, let data = text.data(using:.utf8),
              let numbers = try? JSONDecoder().decode([Int].self, from:data),
              numbers.count == expected.count else { return nil }
        return expected.indices.filter { expected[$0] != numbers[$0] }
    }
}

enum TestKind: String, Codable {
    case quick, fingerprint
    var label: String { self == .quick ? "能力快测" : "模型指纹" }
    var cost: Int { self == .quick ? 1 : 3 }
}

struct TestRecord: Codable {
    let kind: TestKind
    let thread: String, model: String, effort: String, provider: String
    let date: Date
    let misses: [Int]?
    let candidate: String?

    init(_ report: Report, kind: TestKind, misses: [Int]? = nil, candidate: String? = nil, date: Date = Date()) {
        self.kind = kind; self.misses = misses; self.candidate = candidate
        self.date = date; thread = report.thread; model = report.model
        effort = report.effort; provider = report.provider
    }
    func applies(to r: Report, now: Date) -> Bool {
        !thread.isEmpty && thread == r.thread && model == r.model && effort == r.effort && provider == r.provider
            && (0..<1800).contains(now.timeIntervalSince(date))
    }
    var summary: String {
        if kind == .quick {
            guard let misses = misses else { return "回复格式不符，未计分" }
            return "快测答对 \(4 - misses.count)/4 题"
        }
        guard let candidate = candidate else { return "指纹证据不足" }
        return candidate == model ? "指纹与所选模型相符" : "指纹偏向 \(candidate)"
    }
    var explanation: String {
        if kind == .quick {
            guard let misses = misses else { return "没有得到四个整数，请重试。" }
            if misses.isEmpty { return "筛选、计算、排序和约束推理均通过。" }
            return "未通过：" + misses.compactMap { QuickCheck.labels.indices.contains($0) ? QuickCheck.labels[$0] : nil }.joined(separator:"、")
        }
        guard let candidate = candidate else { return "三次独立请求的合并指纹未达判定阈值。" }
        return candidate == model ? "三次独立请求的合并指纹与 \(model) 相符。" : "与所选 \(model) 不同，建议复测。"
    }
}

enum Signal { case idle, observing, stable, verified, caution, risk }

struct Assessment {
    let signal: Signal
    let title: String
    let reason: String
    let samples: [TestRecord]
    init(_ r: Report, records: [TestRecord], now: Date = Date()) {
        let valid = records.filter { $0.applies(to: r, now: now) }.sorted { $0.date > $1.date }
        let quick = valid.first { $0.kind == .quick }
        let fingerprint = valid.first { $0.kind == .fingerprint }
        samples = [quick, fingerprint].compactMap { $0 }.sorted { $0.date > $1.date }
        let onlyCompaction = !r.issues.isEmpty && r.issues.allSatisfy { $0.hasPrefix("上下文已压缩") }
        if let issue = r.qualityIssue {
            signal = .risk; title = r.headline; reason = issue
        } else if r.numericReply && (!r.conversation.warning.isEmpty || r.conversation.count > 0) {
            let batch = r.conversation
            if !batch.warning.isEmpty {
                signal = .caution; title = "数字指纹 · 请复核"; reason = batch.warning
            } else if batch.count < 3 {
                signal = .observing; title = "数字指纹 · \(batch.count)/3"
                reason = "已列出候选，再发 \(3-batch.count) 次数字题查看库内权重。"
            } else {
                let matched = r.model == batch.ranking.first?.model
                signal = matched ? .verified : .caution
                title = matched ? "会话指纹与模型相符" : "会话指纹与标识不同"
                reason = "首位候选 \(batch.ranking.first?.model ?? "—")。同一会话的上下文可能影响结果。"
            }
        } else if let quick = quick, let misses = quick.misses, !misses.isEmpty {
            signal = misses.count >= 2 ? .risk : .caution
            title = quick.summary; reason = quick.explanation + "。建议复测。"
        } else if let fp = fingerprint, let candidate = fp.candidate, candidate != r.model {
            signal = .caution; title = "独立抽测指纹不符"; reason = fp.summary + "，建议复测。"
        } else if r.aborted || (!r.issues.isEmpty && (!onlyCompaction || samples.isEmpty)) {
            signal = .caution; title = r.headline
            let detail = r.note.hasPrefix("上下文已压缩") ? "若回复遗漏前文，请重述关键要求。" : r.note
            reason = (samples.first.map { $0.summary + "。 " } ?? "") + detail
        } else if let result = samples.first {
            let validResult = result.kind == .quick ? result.misses != nil : result.candidate != nil
            signal = validResult ? .verified : .observing
            title = result.summary
            let context = onlyCompaction ? " 本轮已压缩，注意核对前文。" : ""
            reason = result.explanation + " 独立抽测，不代表原回复。" + context
        } else if r.id.isEmpty {
            signal = .idle; title = r.headline; reason = r.note
        } else if let load = r.loadPercent, load >= 80 {
            signal = .caution; title = "上下文较长 · 约 \(load)%"
            reason = (r.stable >= 2 ? "近 \(r.stable) 轮模型和设置稳定。" : "") + "若开始遗漏要求，建议新开对话对照。"
        } else {
            signal = r.checked ? .verified : (r.stable >= 2 || r.answered ? .stable : .observing)
            title = r.headline; reason = r.note
        }
    }
}

enum RecentTests {
    private static let key = "independentResultsV1"
    static func load() -> [TestRecord] {
        guard let data = UserDefaults.standard.data(forKey:key),
              let decoded = try? JSONDecoder().decode([TestRecord].self, from:data) else { return [] }
        let records = decoded.filter { (0..<1800).contains(Date().timeIntervalSince($0.date)) }
        if records.count != decoded.count { UserDefaults.standard.set(try? JSONEncoder().encode(records), forKey:key) }
        return records
    }
    static func save(_ result: TestRecord) -> [TestRecord] {
        let records = Array(([result] + load()).prefix(12))
        UserDefaults.standard.set(try? JSONEncoder().encode(records), forKey:key)
        return records
    }
}
