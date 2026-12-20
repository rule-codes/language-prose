extension Language.Prose.Address {
    static let words: [Swift.String: (formal: Swift.Set<Swift.String>, informal: Swift.Set<Swift.String>)] = [
        "nl": (formal: ["u", "uw"], informal: ["je", "jij", "jou", "jouw"]),
        "de": (formal: ["sie", "ihnen"], informal: ["du", "dich", "dir", "dein", "deine"]),
    ]

    static let idioms: [Swift.String: [[Swift.String]]] = [
        "nl": [["tegen", "zegt"], ["tegen", "zeggen"], ["tegen", "zei"]]
    ]
}
