extension Language.Prose {
    struct Word: Sendable, Hashable {
        let text: Swift.Substring
        let start: Swift.String.Index
    }
}

extension Language.Prose.Word {
    static func words(in content: Swift.String) -> [Self] {
        var words: [Self] = []
        var start: Swift.String.Index?
        var index = content.startIndex
        while index < content.endIndex {
            let character = content[index]
            let joins = character.isLetter || character.isNumber || character == "-" || character == "–"
            if joins, start == nil { start = index }
            if !joins, let begin = start {
                words.append(Self(text: trimmed(content[begin..<index]), start: begin))
                start = nil
            }
            index = content.index(after: index)
        }
        if let begin = start { words.append(Self(text: trimmed(content[begin...]), start: begin)) }
        return words.filter { !$0.text.isEmpty }
    }

    private static func trimmed(_ text: Swift.Substring) -> Swift.Substring {
        var text = text
        while let last = text.last, last == "-" || last == "–" { text = text.dropLast() }
        while let first = text.first, first == "-" || first == "–" { text = text.dropFirst() }
        return text
    }
}
