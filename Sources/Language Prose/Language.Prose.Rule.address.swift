internal import Diagnostic
internal import ISO_639

extension Language.Prose.Rule {
    public static func address(_ form: Language.Prose.Address) -> Self {
        switch form {
        case .informal: informal
        case .formal: formal
        }
    }

    private static let informal = made(.informal)
    private static let formal = made(.formal)

    private static func made(_ form: Language.Prose.Address) -> Self {
        Self(id: Language.Prose.Rule.ID("address"), severity: .warning) { document, _ in
            guard let words = Language.Prose.Address.words[document.language.description] else { return [] }
            let avoided = form == .informal ? words.formal : words.informal
            let kept = form == .informal ? words.informal : words.formal
            let idioms = Language.Prose.Address.idioms[document.language.description] ?? []
            let all = Language.Prose.Word.words(in: document.content)
            return all.indices.compactMap { index in
                let word = all[index]
                guard avoided.contains(word.text.lowercased()) else { return nil }
                let next = all[(index + 1)...].prefix(2).map { $0.text.lowercased() }
                if idioms.contains(next) { return nil }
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
