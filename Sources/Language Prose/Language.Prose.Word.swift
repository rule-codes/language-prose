extension Language.Prose {
    struct Word: Sendable, Hashable {
        let text: Swift.Substring
    }
}

extension Language.Prose.Word {
    var start: Swift.String.Index { text.startIndex }

    static func words(in content: Swift.String) -> [Self] {
        content.split { !joins($0) }.compactMap { part in
            let text = trimmed(part)
            return text.isEmpty ? nil : Self(text: text)
        }
    }

    private static func joins(_ character: Swift.Character) -> Swift.Bool {
        character.isLetter || character.isNumber || character == "-" || character == "–"
    }

    private static func trimmed(_ text: Swift.Substring) -> Swift.Substring {
        var text = text
        while let last = text.last, last == "-" || last == "–" { text = text.dropLast() }
        while let first = text.first, first == "-" || first == "–" { text = text.dropFirst() }
        return text
    }
}
