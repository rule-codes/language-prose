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
            var found = 0
            var first: Swift.Range<Swift.Int>?
            var index = 0
            while index < part.count {
                if held.contains(part[index]) {
                    found += 1
                    index += 1
                    continue
                }
                var end = index + 1
                while end < part.count, !held.contains(part[end]) { end += 1 }
                if first == nil { first = index..<end }
                index = end
            }
            self.missing = first.map { part[$0].joined(separator: " ") }
            self.share = Swift.Double(found) / Swift.Double(part.count)
            self.contained = first == nil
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
