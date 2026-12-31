#if (os(macOS) || os(Linux)) && !DEBUG
    import Amazon_Login
    import Amazon_Login_Test_Support
    import Benchmark
    import Testing

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `A login, its credentials and a token`() async throws {
            let wall = Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 1_798_000_000))
            let answer = try IETF.RFC.`6749`.Token.Response(accessToken: .init("access-invented"), tokenType: .bearer, expiresIn: .seconds(3_600))
            let login = try Amazon.Login.invented(granting: answer, wall: wall)
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable }
            let identifier = try IETF.RFC.`6749`.Client.Identifier("client-invented")
            let secret = OAuth.Hidden(try IETF.RFC.`6749`.Client.Secret("secret-invented"))
            let refresh = OAuth.Hidden(try IETF.RFC.`6749`.Token.Refresh("refresh-invented"))
            let scope = try IETF.RFC.`6749`.Scope("creatorsapi::default")
            let store = OAuth.Store.Memory()

            Self.record("Amazon.Login.Region.service", expected: 3) { Benchmark.consume(Amazon.Login.Region.europe.service) }
            // CEILING: the address, which is read from its text.
            Self.record("Amazon.Login.Region.advertising", expected: 2) { Benchmark.consume(Amazon.Login.Region.europe.advertising) }
            Self.record("Amazon.Login.init(in:as:secret:over:wall:)", expected: 6) {
                Benchmark.consume(Amazon.Login(in: .europe, as: identifier, secret: secret, over: network, wall: wall))
            }
            Self.record("Amazon.Login.credential(refreshing:in:)", expected: 2) {
                Benchmark.consume(login.credential(refreshing: refresh, in: store))
            }
            Self.record("Amazon.Login.credential(for:in:)", expected: 2) { Benchmark.consume(login.credential(for: scope, in: store)) }
            Self.record("Amazon.Login.credential(in:)", expected: 2) { Benchmark.consume(login.credential(in: store)) }
            await Self.record("Amazon.Login.token(by:)", expected: 22) {
                do throws(OAuth.Error) { Benchmark.consume(try await login.token(by: .refresh(refresh))) } catch {}
            }
        }
    }
#endif
