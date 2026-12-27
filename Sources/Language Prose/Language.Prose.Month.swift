internal import IETF_BCP_47
internal import ISO_8601_1
internal import Unicode_CLDR

extension Language.Prose {
    enum Month {}
}

extension Language.Prose.Month {
    static let names: [Swift.String: Swift.Int] = {
        var names: [Swift.String: Swift.Int] = [:]
        for language in [IETF.BCP.`47`.Tag.nl, .en] {
            let months = Unicode.CLDR.months(.wide, in: language)
            for (number, month) in zip(1...12, Unicode.CLDR.Month.allCases) {
                names[months[month].lowercased()] = number
            }
        }
        return names
    }()

    static func number(of name: Swift.String) -> Swift.Int? { names[name] }

    static func lastDay(of text: Swift.Substring) -> Swift.Int? {
        let parts = text.split(whereSeparator: { $0 == "-" || $0 == "–" })
        guard let last = parts.last, let day = Swift.Int(last), (1...31).contains(day) else { return nil }
        return day
    }

    static func passed(year: Swift.Int, month: Swift.Int, day: Swift.Int?, today: ISO.`8601`.`1`.CalendarDate) -> Swift.Bool {
        guard let day else { return (year, month) < (today.year, today.month) }
        return (year, month, day) < (today.year, today.month, today.day)
    }
}
