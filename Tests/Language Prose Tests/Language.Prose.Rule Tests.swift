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
