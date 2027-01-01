import Foundation

struct Shortcuts: Decodable {
    struct Pair: Decodable { let pelican: String; let numbers: String }
    private let original: String
    private let numbers: String
    let en: Pair, ja: Pair
    private enum CodingKeys:String,CodingKey { case original = "pelican", numbers, en, ja, counts }
    private var pair: Pair {
        switch UIStrings.current {
        case "ja": return ja
        case "zh": return Pair(pelican:original,numbers:numbers)
        default: return en
        }
    }
    var pelican: String { pair.pelican }
    let counts: [Int]
    static let shared: Shortcuts? = {
        guard let path = Bundle.main.url(forResource: "prompts", withExtension: "json"),
              let data = try? Data(contentsOf: path) else { return nil }
        return try? JSONDecoder().decode(Shortcuts.self, from: data)
    }()
    func prompt(_ n: Int) -> String { pair.numbers.replacingOccurrences(of: "{n}", with: String(n)) }
    func match(_ text: String) -> Int? {
        let tail = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return counts.first { n in
            [numbers,en.numbers,ja.numbers].contains { tail.hasSuffix($0.replacingOccurrences(of:"{n}",with:String(n))) }
        }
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
    private(set) var sampled = Date.distantPast
    private(set) var accepted = false
    private var warningKey = ""
    var warning: String { warningKey.isEmpty ? "" : t(warningKey) }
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
    mutating func add(_ answer: String, expected: Int, library: Fingerprint, date: Date = Date()) {
        sampled = date
        do {
            let value = try Fingerprint.validate(answer, expected: expected)
            let digits = value.filter { !$0.isWhitespace }
            guard !samples.contains(digits) else { warningKey = "duplicate"; return }
            if count == 3 { samples = []; sizes = []; ranking = [] }
            guard !sizes.contains(expected) else { warningKey = "duplicate"; return }
            let result = try library.analyze(samples + [digits])
            samples.append(digits); sizes.append(expected)
            ranking = result.ranking
            accepted = result.candidate != nil
            warningKey = result.candidate == nil && count == 3 ? "weak" : ""
        } catch { warningKey = (error as? ProbeError)?.messageKey ?? "retry" }
    }
}
