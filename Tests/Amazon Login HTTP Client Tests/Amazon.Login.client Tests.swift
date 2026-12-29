#if HTTPClient
    import Amazon_Login
    import Amazon_Login_HTTP_Client
    import Byte
    import Clock_Concurrency
    import HTTP
    import HTTP_Client
    import IETF_RFC_3986
    import IETF_RFC_6749
    import IETF_RFC_9110
    import OAuth
    import Testing
    import Time

    @Suite struct `Amazon.Login.client Tests` {}

    extension `Amazon.Login.client Tests` {
        actor Service {
            private(set) var asked: [IETF.RFC.`9110`.Message.Request<[Byte]>] = []
            let refusing: Bool

            init(refusing: Bool = false) { self.refusing = refusing }

            func answer(_ request: IETF.RFC.`9110`.Message.Request<[Byte]>) -> IETF.RFC.`9110`.Message.Response<[Byte]> {
                asked.append(request)
                let isLogin = request.target.reference?.hasSuffix("/auth/o2/token") == true
                if isLogin && refusing {
                    let error = #"{"error":"invalid_grant"}"#
                    return IETF.RFC.`9110`.Message.Response(status: .badRequest, content: error.utf8.map(Byte.init(bitPattern:)))
                }
                let body = isLogin ? #"{"access_token":"access-invented","token_type":"bearer","expires_in":3600}"# : "{}"
                return IETF.RFC.`9110`.Message.Response(status: .ok, content: body.utf8.map(Byte.init(bitPattern:)))
            }

            nonisolated var client: HTTP.Client { .answered { request in await self.answer(request) } }
        }

        static let wall = Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 1_798_000_000))
        static let agent = IETF.RFC.`9110`.Field.Value(unchecked: "Shop/1.0 (Language=Swift)")

        static func call(to service: Service) async throws -> IETF.RFC.`9110`.Message.Request<[Byte]> {
            let login = Amazon.Login(
                in: .europe,
                as: try .init("client-invented"),
                secret: OAuth.Hidden(try .init("secret-invented")),
                over: service.client,
                wall: wall
            )
            let credential = login.credential(refreshing: OAuth.Hidden(try .init("refresh-invented")))
            let client = Amazon.Login.client(in: .europe, by: credential, as: agent, over: service.client, wall: wall)
            _ = try await client.send(IETF.RFC.`9110`.Message.Request(method: .get, target: .init(unchecked: "/things")))
            return try #require(await service.asked.last)
        }

        @Test
        func `a call goes to the region, with the access token, the date and the name of the application`() async throws {
            let request = try await Self.call(to: Service())

            #expect(request.target.reference == "https://sellingpartnerapi-eu.amazon.com/things")
            #expect(request.headers[.init(unchecked: "x-amz-access-token")].map(\.text) == ["access-invented"])
            #expect(request.headers[.init(unchecked: "x-amz-date")].map(\.text) == ["20261223T042640Z"])
            #expect(request.headers[.userAgent].map(\.text) == ["Shop/1.0 (Language=Swift)"])
        }

        @Test
        func `a call goes out without a token when the renewal is refused`() async throws {
            let request = try await Self.call(to: Service(refusing: true))

            #expect(request.target.reference == "https://sellingpartnerapi-eu.amazon.com/things")
            #expect(request.headers[.init(unchecked: "x-amz-access-token")].isEmpty)
        }

        @Test
        func `each region has its address, and its sandbox`() {
            let addresses = Amazon.Login.Region.allCases.flatMap { region in
                Amazon.Login.Stage.allCases.map { Amazon.Login.origin(in: region, for: $0).value }
            }
            #expect(
                addresses == [
                    "https://sellingpartnerapi-na.amazon.com", "https://sandbox.sellingpartnerapi-na.amazon.com",
                    "https://sellingpartnerapi-eu.amazon.com", "https://sandbox.sellingpartnerapi-eu.amazon.com",
                    "https://sellingpartnerapi-fe.amazon.com", "https://sandbox.sellingpartnerapi-fe.amazon.com",
                ]
            )
        }
    }
#endif
