public import ISO_8601_1

extension Language.Prose {
    public struct Context: Sendable, Hashable {
        public let today: ISO.`8601`.`1`.CalendarDate
        public let unanswered: Swift.Set<Swift.String>

        public init(today: ISO.`8601`.`1`.CalendarDate, unanswered: Swift.Set<Swift.String> = []) {
            self.today = today
            self.unanswered = unanswered
        }
    }
}
