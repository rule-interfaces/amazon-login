public import Amazon
public import IETF_RFC_3986

extension Amazon.Login {
    // UNFROZEN: a list of regions that may grow
    public enum Region: Hashable, Sendable, CaseIterable {
        case america
        case europe
        case east
    }
}

extension Amazon.Login.Region {
    public var origin: IETF.RFC.`3986`.URI {
        switch self {
        case .america: IETF.RFC.`3986`.URI(unchecked: "https://api.amazon.com")
        case .europe: IETF.RFC.`3986`.URI(unchecked: "https://api.amazon.co.uk")
        case .east: IETF.RFC.`3986`.URI(unchecked: "https://api.amazon.co.jp")
        }
    }

    public var service: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: origin.value + "/auth/o2/token") }
}
