import Foundation

enum SingleTests {
    static func run(_ library: Fingerprint) throws {
        let data = try Data(contentsOf: URL(fileURLWithPath:"tests/fingerprint.json"))
        let cases = try JSONSerialization.jsonObject(with:data) as! [Object]
        for item in cases {
            let text = item["text"] as! String, model = item["model"] as! String
            let count = item["count"] as! Int, label = item["label"] as! String
            if label == "retry" {
                do { _ = try library.single(text,count:count,model:model); fatalError("Accepted invalid reply") }
                catch ProbeError.invalid { continue }
            }
            let expected = try JSONDecoder().decode(SingleResult.self,
                from:JSONSerialization.data(withJSONObject:item["result"]!))
            let value = try library.single(text,count:count,model:model)
            precondition(value.model == expected.model && value.outcome == expected.outcome)
            precondition(value.dubias == expected.dubias && value.decision == expected.decision)
            precondition(value.replay == expected.replay && value.label == label)
            precondition(abs(value.weight - expected.weight) < 1e-9)
            precondition(value.showWeight == ["fpMatch", "fpDiff"].contains(label))
            precondition(value.showModel == ["fpMatch", "fpDiff","singleWeak"].contains(label))
        }
        print("Passed",cases.count,"offline ModelTrace Guard + Dubias cases in JavaScriptCore.")
        let fixtures = try Data(contentsOf: URL(fileURLWithPath:"tests/triples.json"))
        let triples = try JSONSerialization.jsonObject(with:fixtures) as! [Object]
        for test in triples {
            let input = test["input"] as! Object
            let expected = test["result"] as! Object
            let samples = input["samples"] as! [Object]
            let model = input["model"] as! String
            if let reason = expected["error"] as? String {
                do { _ = try library.triple(samples,model:model); fatalError("Unsafe attribution") }
                catch let err as ProbeError { precondition(err.rawValue == reason) }
            } else {
                let verdict = try library.triple(samples,model:model)
                let fixture = try JSONDecoder().decode(FingerprintVerdict.self,
                    from:JSONSerialization.data(withJSONObject:expected))
                precondition(verdict.model == fixture.model && verdict.label == fixture.label)
                precondition(verdict.support == fixture.support && verdict.trace == fixture.trace)
                precondition(abs(verdict.weight - fixture.weight) < 1e-9)
            }
        }
        print("Passed",triples.count,"complete Dubias + ModelTrace triple checks.")
    }
}
