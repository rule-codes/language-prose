extension Language.Prose.Rule {
    public struct ID: Sendable, Hashable, Comparable, CustomStringConvertible {
        public let rawValue: Swift.String

        public init(_ rawValue: Swift.String) {
            self.rawValue = rawValue
        }
    }
}

extension Language.Prose.Rule.ID {
    public var description: Swift.String { rawValue }

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
}
