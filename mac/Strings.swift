import Foundation

enum UIStrings {
    static func language(_ locale: String) -> String {
        let code = locale.lowercased().prefix { $0 != "-" && $0 != "_" }
        return ["zh","ja"].contains(String(code)) ? String(code) : "en"
    }
    static let current = language(ProcessInfo.processInfo.environment["PULSE_LANGUAGE"] ?? Locale.preferredLanguages.first ?? "en")
    static let table: [String:[String:String]] = {
        guard let url = Bundle.main.url(forResource:"ui",withExtension:"json"),
              let data = try? Data(contentsOf:url),
              let decoded = try? JSONDecoder().decode([String:[String:String]].self,from:data) else { return [:] }
        return decoded
    }()
}
func t(_ id: String, _ args: Any...) -> String {
    let entry = UIStrings.table[id]
    return args.enumerated().reduce(entry?[UIStrings.current] ?? entry?["en"] ?? id) {
        $0.replacingOccurrences(of:"{\($1.offset)}",with:String(describing:$1.element))
    }
}
