internal import Diagnostic
internal import ISO_8601_1

extension Language.Prose.Rule {
    public static let passed = Self(id: Language.Prose.Rule.ID("passed date"), severity: .warning) { document, context in
        var findings: [Diagnostic.Record] = []
        var previous: Language.Prose.Word?
        var current: Language.Prose.Word?
        for next in Language.Prose.Word.words(in: document.content) {
            defer { (previous, current) = (current, next) }
            guard let word = current,
                let month = Language.Prose.Month.number(of: word.text.lowercased()),
                let year = Swift.Int(next.text), next.text.count == 4
            else { continue }
            let day = previous.flatMap { Language.Prose.Month.lastDay(of: $0.text) }
            guard Language.Prose.Month.passed(year: year, month: month, day: day, today: context.today) else { continue }
            let start = (day == nil ? nil : previous)?.start ?? word.start
            let end = next.text.endIndex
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
