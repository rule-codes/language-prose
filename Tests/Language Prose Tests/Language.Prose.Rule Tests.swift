import Diagnostic
import ISO_639
import ISO_8601_1
import Language_Prose
import Source
import Testing
import Text

@Suite struct `Language.Prose.Rule Tests` {
    let context: Language.Prose.Context

    init() throws {
        context = Language.Prose.Context(
            today: try ISO.`8601`.`1`.CalendarDate(year: 2026, month: 12, day: 20),
            unanswered: ["https://example.org/gone"]
        )
    }

    func document(_ content: Swift.String, links: [Language.Prose.Link] = []) -> Language.Prose.Document {
        Language.Prose.Document(name: "https://example.org/trip", content: content, language: .nl, links: links)
    }

    @Test func `an informal house finds the formal u and uw, at their line and column`() {
        let findings = Language.Prose.Rule.address(.informal)
            .findings(in: document("Fiets je mee?\nDan boekt u uw plek. Een U-bocht telt niet."), given: context)
        #expect(findings.map(\.message.first) == ["“", "“"])
        #expect(findings.map(\.location.line.underlying) == [2, 2])
        #expect(findings.map(\.location.column.underlying) == [11, 13])
        #expect(findings.allSatisfy { $0.identifier == "address" })
    }

    @Test func `a u after a slash is a unit, as in km/u, not the reader`() {
        let findings = Language.Prose.Rule.address(.informal).findings(in: document("We fietsen 25 km/u."), given: context)
        #expect(findings.isEmpty)
    }

    @Test func `a u in the idiom "waar je u tegen zegt" addresses nobody`() {
        let findings = Language.Prose.Rule.address(.informal)
            .findings(in: document("Een klim waar je u tegen zegt; daarna boekt u."), given: context)
        #expect(findings.map(\.location.column.underlying) == [45])
    }

    @Test func `a formal house finds je and jij`() {
        let findings = Language.Prose.Rule.address(.formal).findings(in: document("Jij fietst, u kijkt."), given: context)
        #expect(findings.count == 1)
    }

    @Test func `a language without a table has no address findings`() {
        let english = Language.Prose.Document(name: "a", content: "you and u", language: .en)
        #expect(Language.Prose.Rule.address(.informal).findings(in: english, given: context).isEmpty)
    }

    @Test func `a date behind today is found, one ahead is not`() {
        let findings = Language.Prose.Rule.passed.findings(
            in: document("Vertrek 12–19 juni 2026 of 12–19 juni 2027, en ook maart 2026 en 20 december 2026."),
            given: context
        )
        #expect(findings.map(\.message) == ["“12–19 juni 2026” is behind today", "“maart 2026” is behind today"])
    }

    @Test func `a known misspelling is found with its correction`() {
        let findings = Language.Prose.Rule.spelling(["infomatie": "informatie"])
            .findings(in: document("Meer Infomatie volgt."), given: context)
        #expect(findings.map(\.message) == ["“Infomatie” is written “informatie”"])
    }

    @Test func `a link that answers no page is found where its text stands`() {
        let links = [
            Language.Prose.Link(target: "https://example.org/gone", said: "de route"),
            Language.Prose.Link(target: "https://example.org/here", said: "het hotel"),
        ]
        let findings = Language.Prose.Rule.links.findings(in: document("Zie de route en het hotel.", links: links), given: context)
        #expect(findings.map(\.location.column.underlying) == [5])
        #expect(findings.map(\.severity) == [.error])
    }
}

@Suite struct `Language.Prose.Containment Tests` {
    let source = "De fiets staat in de schuur. Wij fietsen morgen naar Utrecht, over de dijk."

    @Test func `equal texts are contained`() {
        let result = Language.Prose.Containment(whole: source, part: source)
        #expect(result.contained)
        #expect(result.share == 1)
        #expect(result.missing == nil)
    }

    @Test func `other punctuation and case are contained`() {
        let result = Language.Prose.Containment(
            whole: source,
            part: "de FIETS staat in de schuur!\n— Wij fietsen morgen naar “Utrecht”: over de dijk"
        )
        #expect(result.contained)
    }

    @Test func `a missing sentence is named by its first run`() {
        let result = Language.Prose.Containment(
            whole: "De fiets staat in de schuur.",
            part: "De fiets staat in de schuur. Wij fietsen morgen naar Utrecht."
        )
        #expect(!result.contained)
        #expect(result.missing == "wij fietsen morgen naar utrecht")
        #expect(result.share == 6.0 / 11.0)
    }

    @Test func `an empty text is never contained and has no share`() {
        #expect(Language.Prose.Containment(whole: source, part: " … !").share == nil)
        #expect(!Language.Prose.Containment(whole: source, part: "").contained)
        #expect(!Language.Prose.Containment(whole: "", part: "").contained)
        #expect(!Language.Prose.Containment(whole: source, part: " … !").contained)
    }
}

extension `Language.Prose.Rule Tests` {
    @Test func `each name reads as its rule, and a name of no rule reads as none`() {
        #expect(Language.Prose.Rule.names.compactMap { Language.Prose.Rule(named: $0)?.id.rawValue } == ["address", "address", "passed date", "dead link"])
        #expect(Language.Prose.Rule(named: "address-formal")?.findings(in: document("Fiets je mee?"), given: context).count == 1)
        #expect(Language.Prose.Rule(named: "spelling") == nil)
    }
}

extension `Language.Prose.Rule Tests` {
    @Test func `an informal house finds the formal Sie in a language with no idioms`() {
        let german = Language.Prose.Document(name: "a", content: "Buchen Sie jetzt.", language: .de)
        let findings = Language.Prose.Rule.address(.informal).findings(in: german, given: context)
        #expect(findings.map(\.location.column.underlying) == [8])
    }

    @Test func `a dead link whose text is not in the content is reported at its start`() {
        let links = [Language.Prose.Link(target: "https://example.org/gone", said: "de kaart")]
        let findings = Language.Prose.Rule.links.findings(in: document("Zie de route.", links: links), given: context)
        #expect(findings.map(\.location.line.underlying) == [1])
        #expect(findings.map(\.location.column.underlying) == [1])
    }
}

extension `Language.Prose.Rule Tests` {
    func passed(_ content: Swift.String) -> [Swift.String] {
        Language.Prose.Rule.passed.findings(in: document(content), given: context).map(\.message)
    }

    func columns(_ rule: Language.Prose.Rule, _ content: Swift.String) -> [Text.Line.Column] {
        rule.findings(in: document(content), given: context).map(\.location.column)
    }

    @Test func `each form of address says what the house writes instead`() {
        #expect(
            Language.Prose.Rule.address(.informal).findings(in: document("Boekt Uw groep?"), given: context).map(\.message)
                == ["“Uw” addresses the reader formally; this house writes je, jij, jou, jouw"]
        )
        #expect(
            Language.Prose.Rule.address(.formal).findings(in: document("Neem jouw fiets."), given: context).map(\.message)
                == ["“jouw” addresses the reader informally; this house writes u, uw"]
        )
    }

    @Test func `the reader is found as the first and as the last word`() {
        #expect(columns(.address(.informal), "u") == [1])
        #expect(columns(.address(.informal), "u boekt u") == [1, 9])
        #expect(columns(.address(.informal), "/u") == [])
    }

    @Test func `each form of the idiom "u tegen zeggen" addresses nobody`() {
        #expect(columns(.address(.informal), "u tegen zeggen") == [])
        #expect(columns(.address(.informal), "u tegen zei") == [])
        #expect(columns(.address(.informal), "u tegen iemand") == [1])
        #expect(columns(.address(.informal), "u tegen") == [1])
    }

    @Test func `dashes around a word are no part of it`() {
        #expect(columns(.address(.informal), "--u–, - en –") == [3])
        #expect(columns(.address(.informal), "u-bocht") == [])
    }

    @Test func `a date is behind today from the day after its last day`() {
        #expect(passed("19 december 2026") == ["“19 december 2026” is behind today"])
        #expect(passed("20 december 2026") == [])
        #expect(passed("12–19 december 2026") == ["“12–19 december 2026” is behind today"])
        #expect(passed("12-20 december 2026") == [])
        #expect(passed("19 januari 2027") == [])
        #expect(passed("21 december 2025") == ["“21 december 2025” is behind today"])
    }

    @Test func `a month is behind today from its last day on`() {
        #expect(passed("november 2026") == ["“november 2026” is behind today"])
        #expect(passed("december 2026") == [])
        #expect(passed("januari 2027") == [])
    }

    @Test func `the months are read in Dutch and in English`() {
        let dutch = [
            "januari", "februari", "maart", "april", "mei", "juni",
            "juli", "augustus", "september", "oktober", "november", "december",
        ]
        let english = [
            "January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December",
        ]
        for names in [dutch, english] {
            for (index, name) in names.enumerated() {
                let isBehind = index < 11
                #expect(passed("\(name) 2026") == (isBehind ? ["“\(name) 2026” is behind today"] : []))
            }
        }
    }

    @Test func `a number that is no day of a month is no part of the date`() {
        #expect(passed("1 juni 2026") == ["“1 juni 2026” is behind today"])
        #expect(passed("31 mei 2026") == ["“31 mei 2026” is behind today"])
        #expect(passed("0 juni 2026") == ["“juni 2026” is behind today"])
        #expect(passed("32 mei 2026") == ["“mei 2026” is behind today"])
        #expect(passed("In juni 2026") == ["“juni 2026” is behind today"])
    }

    @Test func `a month without a year of four digits is no date`() {
        #expect(passed("juni") == [])
        #expect(passed("juni 26") == [])
        #expect(passed("juni 02025") == [])
        #expect(passed("juni volgend jaar") == [])
        #expect(passed("dag 12 2025") == [])
    }

    @Test func `a passed date stands where its first word stands`() {
        let findings = Language.Prose.Rule.passed.findings(in: document("Weg:\nop –12 juni 2026."), given: context)
        #expect(findings.map(\.message) == ["“12 juni 2026” is behind today"])
        #expect(findings.map(\.location.line.underlying) == [2])
        #expect(findings.map(\.location.column.underlying) == [5])
        #expect(findings.map(\.severity) == [.warning])
        #expect(findings.map(\.identifier) == ["passed date"])
    }

    @Test func `a misspelling is found in any case, at its place`() {
        let rule = Language.Prose.Rule.spelling(["Infomatie": "informatie"])
        let findings = rule.findings(in: document("Alle INFOMATIE"), given: context)
        #expect(findings.map(\.message) == ["“INFOMATIE” is written “informatie”"])
        #expect(findings.map(\.location.column.underlying) == [6])
        #expect(findings.map(\.severity) == [.warning])
        #expect(findings.map(\.identifier) == ["spelling"])
        #expect(rule.id.rawValue == "spelling")
    }

    @Test func `a dead link says its text and its target`() {
        let links = [Language.Prose.Link(target: "https://example.org/gone", said: "de route")]
        let findings = Language.Prose.Rule.links.findings(in: document("Zie de route.", links: links), given: context)
        #expect(
            findings.map(\.message)
                == ["the link “de route” goes to https://example.org/gone, which answers no page"]
        )
        #expect(findings.map(\.identifier) == ["dead link"])
    }
}

extension `Language.Prose.Containment Tests` {
    @Test func `only the first of two missing runs is named, and both count in the share`() {
        let result = Language.Prose.Containment(whole: "een twee drie", part: "een vier vijf twee zes")
        #expect(result.missing == "vier vijf")
        #expect(result.share == 2.0 / 5.0)
        #expect(!result.contained)
    }

    @Test func `a missing first and a missing last word are named`() {
        #expect(Language.Prose.Containment(whole: "een", part: "nul een").missing == "nul")
        #expect(Language.Prose.Containment(whole: "een", part: "een 2").missing == "2")
    }
}
