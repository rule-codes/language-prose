internal import Diagnostic
internal import ISO_639

extension Language.Prose.Rule {
    public static func address(_ form: Language.Prose.Address) -> Self {
        Self(id: Language.Prose.Rule.ID("address"), severity: .warning) { document, _ in
            guard let words = Language.Prose.Address.words[document.language.description] else { return [] }
            let avoided = form == .informal ? words.formal : words.informal
            let kept = form == .informal ? words.informal : words.formal
            return Language.Prose.Word.words(in: document.content).compactMap { word in
                guard avoided.contains(word.text.lowercased()) else { return nil }
                if word.start > document.content.startIndex, document.content[document.content.index(before: word.start)] == "/" {
                    return nil
                }
                return Diagnostic.Record(
                    location: document.location(of: word.start),
                    severity: .warning,
                    identifier: "address",
                    message: "“\(word.text)” addresses the reader \(form == .informal ? "formally" : "informally"); "
                        + "this house writes \(kept.sorted().joined(separator: ", "))"
                )
            }
        }
    }
}
