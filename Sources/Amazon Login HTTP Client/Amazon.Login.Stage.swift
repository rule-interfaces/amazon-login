#if HTTPClient
    public import Amazon_Login

    extension Amazon.Login {
        @frozen public enum Stage: Hashable, Sendable, CaseIterable {
            case production
            case sandbox
        }
    }
#endif
