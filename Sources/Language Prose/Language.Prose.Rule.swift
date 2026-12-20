public import Diagnostic

extension Language.Prose {
    public struct Rule: Sendable {
        public let id: Language.Prose.Rule.ID
        public let severity: Diagnostic.Severity
        public let observe: @Sendable (Language.Prose.Document, Language.Prose.Context) -> [Diagnostic.Record]

        public init(
            id: Language.Prose.Rule.ID,
            severity: Diagnostic.Severity,
            observe: @escaping @Sendable (Language.Prose.Document, Language.Prose.Context) -> [Diagnostic.Record]
        ) {
            self.id = id
            self.severity = severity
            self.observe = observe
        }
    }
}

extension Language.Prose.Rule {
    public func findings(
        in document: Language.Prose.Document,
        given context: Language.Prose.Context
    ) -> [Diagnostic.Record] {
        observe(document, context)
    }
}
