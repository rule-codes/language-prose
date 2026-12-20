internal import ISO_8601

extension Language.Prose {
    enum Month {}
}

extension Language.Prose.Month {
    static let names: [Swift.String: Swift.Int] = [
        "januari": 1, "februari": 2, "maart": 3, "april": 4, "mei": 5, "juni": 6,
        "juli": 7, "augustus": 8, "september": 9, "oktober": 10, "november": 11, "december": 12,
        "january": 1, "february": 2, "march": 3, "may": 5, "june": 6,
        "july": 7, "august": 8, "october": 10,
    ]

    static func number(of name: Swift.String) -> Swift.Int? { names[name] }

    static func lastDay(of text: Swift.Substring) -> Swift.Int? {
        let parts = text.split(whereSeparator: { $0 == "-" || $0 == "–" })
        guard let last = parts.last, let day = Swift.Int(last), (1...31).contains(day) else { return nil }
        return day
    }

    static func passed(year: Swift.Int, month: Swift.Int, day: Swift.Int?, today: ISO.`8601`.CalendarDate) -> Swift.Bool {
        guard let day else { return (year, month) < (today.year, today.month) }
        return (year, month, day) < (today.year, today.month, today.day)
    }
}
