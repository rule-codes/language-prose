#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Diagnostic
    import ISO_639
    import ISO_8601_1
    import Language_Prose
    import Testing

    extension Allocations {
        @Test func context() throws {
            let today = try ISO.`8601`.`1`.CalendarDate(year: 2026, month: 12, day: 20)
            Self.record("Language.Prose.Context.init(today:unanswered:)", expected: 0) {
                Benchmark.consume(Language.Prose.Context(today: today))
            }
        }

        @Test func location() {
            let document = Language.Prose.Document(name: "a", content: "one\ntwo", language: .en)
            let index = document.content.endIndex
            Self.record("Language.Prose.Document.location(of:)", expected: 0) {
                Benchmark.consume(document.location(of: index))
            }
        }

        @Test func rule() {
            Self.record("Language.Prose.Rule.init(id:severity:observe:)", expected: 0) {
                Benchmark.consume(
                    Language.Prose.Rule(id: Language.Prose.Rule.ID("x"), severity: .warning) { _, _ in [] }
                )
            }
        }

        @Test func findings() throws {
            let document = Language.Prose.Document(name: "a", content: "one", language: .en)
            let context = Language.Prose.Context(today: try ISO.`8601`.`1`.CalendarDate(year: 2026, month: 12, day: 20))
            let rule = Language.Prose.Rule(id: Language.Prose.Rule.ID("x"), severity: .warning) { _, _ in [] }
            Self.record("Language.Prose.Rule.findings(in:given:)", expected: 0) {
                Benchmark.consume(rule.findings(in: document, given: context))
            }
        }
    }
#endif
