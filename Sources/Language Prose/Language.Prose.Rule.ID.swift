extension Language.Prose.Rule {
    public struct ID: Sendable, Hashable {
        public let rawValue: Swift.String

        public init(_ rawValue: Swift.String) {
            self.rawValue = rawValue
        }
    }
}
