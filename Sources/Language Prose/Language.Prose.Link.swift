extension Language.Prose {
    public struct Link: Sendable, Hashable {
        public let target: Swift.String
        public let said: Swift.String

        public init(target: Swift.String, said: Swift.String) {
            self.target = target
            self.said = said
        }
    }
}
