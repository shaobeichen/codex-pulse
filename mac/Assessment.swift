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
    case quick, fingerprint, single, full
    var label: String { t(self == .quick ? "quick" : "fp") }
    var cost: Int { self == .fingerprint || self == .full ? 3 : 1 }
}

struct TestRecord: Codable {
    let kind: TestKind
    let thread: String, model: String, effort: String, provider: String
    let date: Date
    let misses: [Int]?
    let candidate: String?
    let top: Match?
    let single: SingleResult?
    let verdict: FingerprintVerdict?

    init(_ report: Report, kind: TestKind, misses: [Int]? = nil, candidate: String? = nil, top: Match? = nil, single: SingleResult? = nil, verdict: FingerprintVerdict? = nil, date: Date = Date()) {
        self.verdict = verdict
        self.single = single; self.top = top; self.kind = kind; self.misses = misses; self.candidate = candidate
        self.date = date; thread = report.thread; model = report.model
        effort = report.effort; provider = report.provider
    }
    func applies(to r: Report, now: Date) -> Bool {
        !thread.isEmpty && thread == r.thread && model == r.model && effort == r.effort && provider == r.provider
            && (0..<1800).contains(now.timeIntervalSince(date))
    }
    var summary: String {
        if kind == .quick { return misses.map { t("quickScore",4-$0.count) } ?? t("invalidQuick") }
        if let sample = single { return t(sample.label) }
        return candidate ?? t("weak")
    }
}

/// Identity is independent of answer quality. Never infer a Dubias probability from one sample.
struct Identity {
    let model: String?
    let weight: Double?
    let label: String
    let source: String
    init(_ r: Report, _ record: TestRecord?) {
        let batch = r.conversation
        if let fp = record, fp.date > batch.sampled {
            if let full = fp.verdict {
                model = full.model
                weight = full.weight
                label = t(full.label)
                source = t("fullInfo")
                return
            }
            if let sample = fp.single {
                model = sample.showModel ? sample.model : nil
                weight = sample.showWeight ? sample.weight : nil
                label = t(sample.label)
                source = t("singleInfo")
                return
            }
            model = fp.top?.model ?? fp.candidate
            weight = fp.top?.in_library_probability
            source = t("external")
            label = t(fp.candidate == nil ? "weak" : (fp.candidate == r.model ? "top" : "different"))
        } else {
            model = batch.ranking.first?.model
            weight = batch.count == 3 ? batch.ranking.first?.in_library_probability : nil
            source = t("chat")
            if !batch.warning.isEmpty { label = batch.warning }
            else if batch.count == 0 { label = t("notTested") }
            else if batch.count < 3 { label = t("partial",batch.count) }
            else { label = t(!batch.accepted ? "weak" : (model == r.model ? "top" : "different")) }
        }
    }
}

enum Signal { case idle, observing, stable, verified, caution, risk }

struct Assessment {
    let signal: Signal
    var title: String {
        switch signal {
        case .idle: return t("idle")
        case .observing: return t("observe")
        case .stable,.verified: return t("clear")
        case .caution: return t("caution")
        case .risk: return t("risk")
        }
    }
    let reason: String
    let samples: [TestRecord]
    let identity: Identity

    init(_ r: Report, records: [TestRecord], now: Date = Date()) {
        let valid = records.filter { $0.applies(to:r,now:now) }.sorted { $0.date > $1.date }
        let quick = valid.first { $0.kind == .quick }
        let fp = valid.first { $0.verdict != nil || $0.kind == .fingerprint || $0.single != nil }
        samples = [quick,fp].compactMap { $0 }
        identity = Identity(r,fp)
        let issue = r.qualityIssue ?? ""
        let alerts = r.issues.joined(separator:" ")
        if let test = quick, (test.misses?.count ?? 0) >= 2 {
            signal = .risk; reason = test.summary
        } else if issue.contains("多次漏掉") {
            signal = .risk; reason = t("repeatFail")
        } else if !issue.isEmpty {
            signal = .caution
            if issue.contains("JSON") { reason = t("format") }
            else if issue.contains("代码块") { reason = t("fence") }
            else if issue.contains("字") { reason = t("limit") }
            else if issue.contains("测试") { reason = t("testFail") }
            else { reason = t("miss") }
        } else if let test = quick, test.misses?.count == 1 {
            signal = .caution; reason = test.summary
        } else if alerts.contains("完全相同") || alerts.contains("为空") {
            signal = .caution; reason = t(alerts.contains("为空") ? "empty" : "repeat")
        } else if r.aborted || alerts.contains("执行错误") {
            signal = .idle; reason = t("error")
        } else if let test = quick, test.misses != nil {
            signal = .verified; reason = test.summary
        } else if r.id.isEmpty {
            signal = .idle; reason = t("noSession")
        } else if !r.answered && r.completed.isEmpty {
            signal = r.running ? .observing : .idle
            reason = r.running ? r.model : t("unavailable")
        } else {
            signal = r.checked ? .verified : .stable
            if let test = quick { reason = test.summary }
            else if r.checked { reason = t("passed") }
            else if alerts.contains("连续失败") { reason = t("command") }
            else if alerts.contains("压缩") { reason = t("compact") }
            else if !r.issues.isEmpty { reason = t("changed") }
            else if let load = r.loadPercent, load >= 80 { reason = t("long",load) }
            else if r.stable > 1 && !r.completed.suffix(r.stable).contains(where: { $0.alerts }) { reason = t("stable",r.stable) }
            else { reason = t("normal") }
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
