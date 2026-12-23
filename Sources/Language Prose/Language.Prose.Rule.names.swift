extension Language.Prose.Rule {
    public static let names: [Swift.String] = ["address-informal", "address-formal", "passed", "links"]

    public init?(named name: Swift.String) {
        switch name {
        case "address-informal": self = .address(.informal)
        case "address-formal": self = .address(.formal)
        case "passed": self = .passed
        case "links": self = .links
        default: return nil
        }
    }
}
