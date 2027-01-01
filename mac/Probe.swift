import Foundation
import JavaScriptCore

enum ProbeError: String, Error {
    var messageKey: String { self == .invalid ? "retry" : rawValue }
    var message: String { t(messageKey) }
    case missing
    case failed
    case timeout
    case invalid
    case unknown
    case bank
    case cancelled
    case fpShape, fpReplay
}

struct SingleResult: Codable {
    let model, label, outcome, decision: String
    let dubias: String?
    let weight: Double
    let replay: Bool
    var showWeight: Bool { ["fpMatch", "fpDiff"].contains(label) }
    var showModel: Bool { showWeight || label == "singleWeak" }
}

struct FingerprintVerdict: Codable {
    let model, label, trace: String
    let weight: Double
    let support: Int
}

struct Fingerprint {
    let resources: URL
    var models: [String] {
        guard let data = try? Data(contentsOf: resources.appendingPathComponent("unified_bank.json")),
              let bank = try? JSONSerialization.jsonObject(with: data) as? Object,
              let entries = bank["models"] as? [Object] else { return [] }
        return entries.compactMap { $0["id"] as? String }
    }
    static func validate(_ text: String, expected: Int) throws -> String {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard value.utf8.count < 5000, value.matches(#"^\[\s*\d+(?:\s*,\s*\d+)*\s*\]$"#),
              let numbers = try? JSONDecoder().decode([Int].self, from: Data(value.utf8)),
              numbers.count >= max(80, Int(ceil(Double(expected) * 0.55))),
              numbers.count <= Int(ceil(Double(expected) * 1.25)),
              numbers.allSatisfy({ (1...355).contains($0) }) else { throw ProbeError.invalid }
        return value
    }
    func score(_ samples: [String]) throws -> String? {
        guard samples.count == 3 else { throw ProbeError.invalid }
        return try analyze(samples).candidate
    }
    private func context() throws -> JSContext {
        guard let js = JSContext(),
              let bank = try? String(contentsOf: resources.appendingPathComponent("unified_bank.json"), encoding: .utf8),
              let src = try? String(contentsOf: resources.appendingPathComponent("fingerprint-core.mjs"), encoding: .utf8)
        else { throw ProbeError.bank }
        // JSCore does not expose a browser's atob. Map each decoded byte to one code point.
        let decode: @convention(block) (String) -> String = { encoded in
            guard let bytes = Data(base64Encoded: encoded) else { return "" }
            return String(decoding: bytes.map(UInt16.init), as: UTF16.self)
        }
        js.setObject(decode, forKeyedSubscript: "atob" as NSString)
        js.evaluateScript(src.replacingOccurrences(of: "(?m)^export ", with: "", options: .regularExpression))
        guard js.exception == nil else { throw ProbeError.bank }
        js.setObject(bank, forKeyedSubscript: "bankText" as NSString)
        return js
    }

    func single(_ answer: String, count: Int, model: String) throws -> SingleResult {
        return try evaluate(["text":answer,"count":count,"model":model], function:"checkFingerprint")
    }

    func triple(_ samples: [Object], model: String) throws -> FingerprintVerdict {
        return try evaluate(["samples":samples,"model":model], function:"checkTriple")
    }

    private func evaluate<T: Decodable>(_ input: Object, function: String) throws -> T {
        let js = try context()
        for name in ["guard.js", "detector.js", "single.js"] {
            guard let source = try? String(contentsOf: resources.appendingPathComponent(name), encoding: .utf8)
                else { throw ProbeError.bank }
            js.evaluateScript(source)
            guard js.exception == nil else { throw ProbeError.bank }
        }
        // JSCore lacks the browser's UTF-8 TextDecoder. Only the detector header uses it.
        let utf8: @convention(block) (JSValue) -> String = { value in
            guard let ctx = value.context?.jsGlobalContextRef,
                  let obj = JSValueToObject(ctx, value.jsValueRef, nil) else { return "" }
            let size = JSObjectGetTypedArrayByteLength(ctx, obj, nil)
            let offset = JSObjectGetTypedArrayByteOffset(ctx, obj, nil)
            guard let ptr = JSObjectGetTypedArrayBytesPtr(ctx, obj, nil) else { return "" }
            return String(decoding: UnsafeRawBufferPointer(start: ptr.advanced(by: offset), count: size), as: UTF8.self)
        }
        js.setObject(utf8, forKeyedSubscript: "decodeUTF8" as NSString)
        js.evaluateScript("globalThis.TextDecoder = class { decode(bytes) { return decodeUTF8(bytes) } }")
        guard let bytes = try? Data(contentsOf: resources.appendingPathComponent("shared_detector.bin"), options: .mappedIfSafe),
              let buffer = JSObjectMakeTypedArray(js.jsGlobalContextRef, kJSTypedArrayTypeUint8Array, bytes.count, nil),
              let destination = JSObjectGetTypedArrayBytesPtr(js.jsGlobalContextRef, buffer, nil) else { throw ProbeError.bank }
        bytes.copyBytes(to: destination.assumingMemoryBound(to: UInt8.self), count: bytes.count)
        js.setObject(JSValue(jsValueRef:buffer, in:js), forKeyedSubscript:"detectorBytes" as NSString)
        js.setObject(input, forKeyedSubscript:"challenge" as NSString)
        guard let value = js.evaluateScript("\(function)(challenge, analyzeGlobalOutputs, JSON.parse(bankText), detectorBytes)"),
              js.exception == nil, let result = value.toDictionary() as? Object else { throw ProbeError.bank }
        if let error = result["error"] as? String { throw ProbeError(rawValue:error) ?? .invalid }
        guard let data = try? JSONSerialization.data(withJSONObject:result),
              let record = try? JSONDecoder().decode(T.self, from:data) else { throw ProbeError.bank }
        return record
    }

    func analyze(_ samples: [String]) throws -> (candidate: String?, ranking: [Match]) {
        guard (1...3).contains(samples.count) else { throw ProbeError.invalid }
        let js = try context()
        js.setObject(samples, forKeyedSubscript: "samples" as NSString)
        let value = js.evaluateScript("analyzeGlobalOutputs(samples.map(text => ({text})), JSON.parse(bankText))")
        guard js.exception == nil, let result = value, result.forProperty("used_outputs")?.toInt32() == Int32(samples.count),
              let candidate = result.forProperty("accepted_model") else { throw ProbeError.bank }
        guard let rows = result.forProperty("results")?.toArray() as? [Object] else { throw ProbeError.bank }
        let ranking = rows.prefix(1).compactMap { row -> Match? in
            guard let name = row["model"] as? String,
                  let weight = row["in_library_probability"] as? Double, (0...1).contains(weight) else { return nil }
            return Match(model:name, in_library_probability:weight)
        }
        guard !ranking.isEmpty else { throw ProbeError.bank }
        return (candidate.isString ? candidate.toString() : nil, ranking)
    }
}

final class Probe {
    private let lock = NSLock()
    private var stopped = false
    private var active: Process?
    func cancel() {
        lock.lock(); defer { lock.unlock() }
        stopped = true
        if let task = active, task.isRunning { task.terminate() }
    }
    static var executable: URL? {
        let paths = ["/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex",
                     "/Applications/Codex.app/Contents/Resources/codex",
                     "/opt/homebrew/bin/codex", "/usr/local/bin/codex"]
        return paths.first(where: { FileManager.default.isExecutableFile(atPath: $0) }).map { URL(fileURLWithPath: $0) }
    }

    func run(_ report: Report, library: Fingerprint, kind: TestKind = .fingerprint, cli: URL? = Probe.executable, progress: (Int) -> Void) throws -> TestRecord {
        guard let executable = cli else { throw ProbeError.missing }
        guard report.provider == "openai", report.model.matches(#"^gpt-[a-z0-9_.-]+$"#),
              kind == .quick || library.models.contains(report.model) else {
            throw ProbeError.unknown
        }
        if kind == .quick {
            progress(1)
            let test = QuickCheck()
            let text = try request(executable, report, test.prompt)
            return TestRecord(report, kind: .quick, misses: test.grade(text))
        }
        var replies = [Object]()
        var samples = [String]()
        for (i,n) in Array(292...332).shuffled().prefix(kind.cost).enumerated() {
            progress(i+1)
            guard let prompt = Shortcuts.shared?.prompt(n) else { throw ProbeError.bank }
            let answer = try request(executable, report, prompt)
            if kind == .full {
                replies.append(["text":answer, "count":n])
                continue
            }
            if kind == .single {
                let result = try library.single(answer, count:n, model:report.model)
                return TestRecord(report, kind:kind, single:result)
            }
            samples.append(try Fingerprint.validate(answer, expected: n))
        }
        if kind == .full {
            let verdict = try library.triple(replies, model:report.model)
            lock.lock(); let cancelled = stopped; lock.unlock()
            if cancelled { throw ProbeError.cancelled }
            return TestRecord(report,kind:kind,verdict:verdict)
        }
        let result = try library.analyze(samples)
        return TestRecord(report, kind: kind, candidate:result.candidate, top:result.ranking.first)
    }

    func request(_ cli: URL, _ report: Report, _ prompt: String) throws -> String {
        let fm = FileManager.default
        let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: directory, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? fm.removeItem(at: directory) }
        let output = directory.appendingPathComponent("result.txt")
        let task = Process()
        task.executableURL = cli
        task.currentDirectoryURL = directory
        var args = ["exec", "--ephemeral", "--skip-git-repo-check", "--ignore-user-config", "--no-read-memories",
                    "--no-subagents", "--sandbox", "read-only", "--web-search", "disabled",
                    "--disable", "plugins", "-m", report.model, "-o", output.path]
        if ["none","minimal","low","medium","high","xhigh"].contains(report.effort) {
            args += ["--effort", report.effort]
        }
        args.append(prompt)
        task.arguments = args
        task.standardInput = FileHandle.nullDevice; task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        let done = DispatchSemaphore(value: 0)
        task.terminationHandler = { _ in done.signal() }
        lock.lock()
        if stopped { lock.unlock(); throw ProbeError.cancelled }
        do { try task.run(); active = task; lock.unlock() }
        catch { lock.unlock(); throw ProbeError.failed }
        let timedOut = done.wait(timeout: .now() + 180) == .timedOut
        if timedOut && task.isRunning { task.terminate() }
        lock.lock(); active = nil; let cancelled = stopped; lock.unlock()
        if cancelled { throw ProbeError.cancelled }
        if timedOut { throw ProbeError.timeout }
        guard task.terminationStatus == 0, let result = try? String(contentsOf: output, encoding: .utf8) else {
            throw ProbeError.failed
        }
        return result
    }
}
