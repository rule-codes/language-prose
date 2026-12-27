import ISO_639
import Language_Prose
import Source
import Testing
import Text

@Suite struct `Language.Prose.Document Tests` {
    func places(_ content: Swift.String) -> [Swift.String] {
        let document = Language.Prose.Document(name: "a", content: content, language: .en)
        return (content.indices + [content.endIndex]).map { document.location(of: $0).description }
    }

    @Test func `a line ends after its line feed`() {
        #expect(places("a\n\nbc") == ["a:1:1", "a:1:2", "a:2:1", "a:3:1", "a:3:2", "a:3:3"])
    }

    @Test func `a carriage return with a line feed ends one line`() {
        #expect(places("a\r\nb") == ["a:1:1", "a:1:2", "a:2:1", "a:2:2"])
    }

    @Test func `an index past the end stands at the end`() {
        let document = Language.Prose.Document(name: "a", content: "a\nb", language: .en)
        #expect(document.location(of: "a longer text".endIndex).description == "a:2:2")
    }
}
