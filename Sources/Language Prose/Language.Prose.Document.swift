internal import Cardinal
public import ISO_639
public import Source
internal import Text

extension Language.Prose {
    public struct Document: Sendable, Hashable {
        public let name: Swift.String
        public let content: Swift.String
        public let language: ISO.`639`.Alpha2
        public let links: [Language.Prose.Link]

        public init(
            name: Swift.String,
            content: Swift.String,
            language: ISO.`639`.Alpha2,
            links: [Language.Prose.Link] = []
        ) {
            self.name = name
            self.content = content
            self.language = language
            self.links = links
        }
    }
}

extension Language.Prose.Document {
    public func location(of index: Swift.String.Index) -> Source.Location {
        var line: Swift.UInt = 1
        var column: Swift.UInt = 1
        var cursor = content.startIndex
        while cursor < index, cursor < content.endIndex {
            let character = content[cursor]
            if character == "\n" || character == "\r\n" {
                line += 1
                column = 1
            } else {
                column += 1
            }
            cursor = content.index(after: cursor)
        }
        return Source.Location(
            fileID: name,
            line: Text.Line.Number(line),
            column: Text.Line.Column(_unchecked: Cardinal(column))
        )
    }
}
