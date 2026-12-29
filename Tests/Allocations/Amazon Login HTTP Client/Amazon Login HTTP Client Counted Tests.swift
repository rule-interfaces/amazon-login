#if (os(macOS) || os(Linux)) && !DEBUG
    import Amazon_Login
    import Amazon_Login_HTTP_Client
    import Benchmark
    import Clock_Concurrency
    import HTTP
    import HTTP_Client
    import IETF_RFC_6749
    import IETF_RFC_9110
    import OAuth
    import Testing
    import Time

    extension Allocations {
        @Test
        func `The address of a region`() {
            Self.record("Amazon.Login.origin(in:for:)", expected: 2) {
                Benchmark.consume(Amazon.Login.origin(in: .europe, for: .sandbox))
            }
        }

        @Test
        func `A client with a kept token or a restricted one`() throws {
            let wall = Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 1_798_000_000))
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in
                IETF.RFC.`9110`.Message.Response(status: .ok, headers: [], content: [])
            }
            let login = Amazon.Login(
                in: .europe,
                as: try .init("client-invented"),
                secret: OAuth.Hidden(try .init("secret-invented")),
                over: network,
                wall: wall
            )
            let credential = login.credential(refreshing: OAuth.Hidden(try .init("refresh-invented")))
            let agent = IETF.RFC.`9110`.Field.Value(unchecked: "Shop/1.0")
            let token = OAuth.Hidden("restricted-invented")
            Self.record("Amazon.Login.client(in:for:by:as:over:wall:)", expected: 19) {
                Benchmark.consume(Amazon.Login.client(in: .europe, by: credential, as: agent, over: network, wall: wall))
            }
            Self.record("Amazon.Login.client(in:for:restricted:as:over:wall:)", expected: 20) {
                do throws(IETF.RFC.`9110`.Field.Error) {
                    Benchmark.consume(try Amazon.Login.client(in: .europe, restricted: token, as: agent, over: network, wall: wall))
                } catch {}
            }
        }
    }
#endif
