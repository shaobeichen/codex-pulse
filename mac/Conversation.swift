import Foundation

struct Shortcuts: Decodable {
    let pelican: String
    let numbers: String
    let counts: [Int]
    static let shared: Shortcuts? = {
        guard let path = Bundle.main.url(forResource: "prompts", withExtension: "json"),
              let data = try? Data(contentsOf: path) else { return nil }
        return try? JSONDecoder().decode(Shortcuts.self, from: data)
    }()
    func prompt(_ n: Int) -> String { numbers.replacingOccurrences(of: "{n}", with: String(n)) }
    func match(_ text: String) -> Int? {
        let tail = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return counts.first { tail.hasSuffix(prompt($0)) }
    }
}

struct Match: Codable {
    let model: String
    let in_library_probability: Double
}

struct ConversationSamples {
    private var samples: [String] = []
    private var sizes: [Int] = []
    private var scope = [String]()
    private var started = Date.distantPast
    private(set) var ranking: [Match] = []
    private(set) var warning = ""
    var count: Int { samples.count }
    func next(_ prompts: Shortcuts) -> Int {
        prompts.counts.first { !sizes.contains($0) } ?? prompts.counts[0]
    }
    mutating func align(model: String, effort: String, provider: String, now: Date) {
        let settings = [model, effort, provider]
        if scope != settings || now.timeIntervalSince(started) >= 1800 || now < started {
            self = ConversationSamples()
            scope = settings
            started = now
        }
    }
    mutating func add(_ answer: String, expected: Int, library: Fingerprint) {
        do {
            let value = try Fingerprint.validate(answer, expected: expected)
            let digits = value.filter { !$0.isWhitespace }
            guard !samples.contains(digits) else { warning = "回复重复，未计入。请换一组数字。"; return }
            if count == 3 { samples = []; sizes = []; ranking = [] }
            guard !sizes.contains(expected) else { warning = "本组题已采样，请点下一题。"; return }
            let result = try library.analyze(samples + [digits])
            samples.append(digits); sizes.append(expected)
            ranking = result.ranking
            warning = result.candidate == nil && count == 3 ? "未达到识别阈值，仅供参考。" : ""
        } catch { warning = (error as? ProbeError)?.rawValue ?? "数字解析失败" }
    }
}
