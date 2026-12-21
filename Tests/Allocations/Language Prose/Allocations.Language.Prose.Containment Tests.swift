#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Language_Prose
    import Testing

    extension Allocations {
        @Test func containment() {
            Self.record("Language.Prose.Containment.init(whole:part:)", expected: 14) {
                Benchmark.consume(
                    Language.Prose.Containment(
                        whole: "The bicycle stands in the shed.",
                        part: "The bicycle is in the garden."
                    )
                )
            }
        }
    }
#endif
