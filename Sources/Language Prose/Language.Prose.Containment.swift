internal import Slug

extension Language.Prose {
    public struct Containment: Sendable, Hashable {
        public let missing: Swift.String?
        public let share: Swift.Double?
        public let contained: Swift.Bool

        public init(whole: some Swift.StringProtocol, part: some Swift.StringProtocol) {
            let whole = Self.words(of: whole)
            let part = Self.words(of: part)
            guard !part.isEmpty else {
                self.missing = nil
                self.share = nil
                self.contained = false
                return
            }
            let held = Swift.Set(whole)
            let found = part.count { held.contains($0) }
            self.contained = found == part.count
            self.share = Swift.Double(found) / Swift.Double(part.count)
            self.missing =
                contained
                ? nil
                : part.drop { held.contains($0) }.prefix { !held.contains($0) }.joined(separator: " ")
        }
    }
}

extension Language.Prose.Containment {
    static func words(of text: some Swift.StringProtocol) -> [Swift.String] {
        Slug.Fold(text).description
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map(Swift.String.init)
    }
}
