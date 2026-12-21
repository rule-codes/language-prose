internal import Diagnostic

extension Language.Prose.Rule {
    public static func spelling(_ corrections: [Swift.String: Swift.String]) -> Self {
        var built: [Swift.String: Swift.String] = [:]
        built.reserveCapacity(corrections.count)
        for (key, value) in corrections where built[key.lowercased()] == nil {
            built[key.lowercased()] = value
        }
        let lowered = built
        return Self(id: Language.Prose.Rule.ID("spelling"), severity: .warning) { document, _ in
            Language.Prose.Word.words(in: document.content).compactMap { word in
                guard let correct = lowered[word.text.lowercased()] else { return nil }
                return Diagnostic.Record(
                    location: document.location(of: word.start),
                    severity: .warning,
                    identifier: "spelling",
                    message: "“\(word.text)” is written “\(correct)”"
                )
            }
        }
    }
}
