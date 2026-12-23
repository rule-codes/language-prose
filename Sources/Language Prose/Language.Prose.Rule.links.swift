internal import Diagnostic

extension Language.Prose.Rule {
    public static let links = Self(id: Language.Prose.Rule.ID("dead link"), severity: .error) { document, context in
        document.links.filter { context.unanswered.contains($0.target) }.map { link in
            let place = document.content.firstRange(of: link.said)?.lowerBound ?? document.content.startIndex
            return Diagnostic.Record(
                location: document.location(of: place),
                severity: .error,
                identifier: "dead link",
                message: "the link “\(link.said)” goes to \(link.target), which answers no page"
            )
        }
    }
}
