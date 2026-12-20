internal import Diagnostic

extension Language.Prose.Rule {
    public static func spelling(_ corrections: [Swift.String: Swift.String]) -> Self {
        let lowered = Swift.Dictionary(
            corrections.map { ($0.key.lowercased(), $0.value) },
            uniquingKeysWith: { first, _ in first }
        )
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
