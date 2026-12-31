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
    public var service: IETF.RFC.`3986`.URI {
        switch self {
        case .america: IETF.RFC.`3986`.URI(unchecked: "https://api.amazon.com/auth/o2/token")
        case .europe: IETF.RFC.`3986`.URI(unchecked: "https://api.amazon.co.uk/auth/o2/token")
        case .east: IETF.RFC.`3986`.URI(unchecked: "https://api.amazon.co.jp/auth/o2/token")
        }
    }

    public var advertising: IETF.RFC.`3986`.URI {
        switch self {
        case .america: IETF.RFC.`3986`.URI(unchecked: "https://advertising-api.amazon.com")
        case .europe: IETF.RFC.`3986`.URI(unchecked: "https://advertising-api-eu.amazon.com")
        case .east: IETF.RFC.`3986`.URI(unchecked: "https://advertising-api-fe.amazon.com")
        }
    }
}
