#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Language_Prose
    import Testing

    extension Allocations {
        @Test func spelling() {
            let corrections = ["colour": "color"]
            Self.record("Language.Prose.Rule.spelling(_:)", expected: 2) {
                Benchmark.consume(Language.Prose.Rule.spelling(corrections))
            }
        }
    }
#endif
