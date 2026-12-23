internal import Diagnostic
internal import ISO_8601_1

extension Language.Prose.Rule {
    public static let passed = Self(id: Language.Prose.Rule.ID("passed date"), severity: .warning) { document, context in
        let words = Language.Prose.Word.words(in: document.content)
        var findings: [Diagnostic.Record] = []
        for (index, word) in words.enumerated() where index + 1 < words.count {
            guard let month = Language.Prose.Month.number(of: word.text.lowercased()),
                let year = Swift.Int(words[index + 1].text), words[index + 1].text.count == 4
            else { continue }
            let day = index > 0 ? Language.Prose.Month.lastDay(of: words[index - 1].text) : nil
            let start = day == nil ? word.start : words[index - 1].start
            guard Language.Prose.Month.passed(year: year, month: month, day: day, today: context.today) else { continue }
            let end = words[index + 1].text.endIndex
            findings.append(
                Diagnostic.Record(
                    location: document.location(of: start),
                    severity: .warning,
                    identifier: "passed date",
                    message: "“\(document.content[start..<end])” is behind today"
                )
            )
        }
        return findings
    }
}
