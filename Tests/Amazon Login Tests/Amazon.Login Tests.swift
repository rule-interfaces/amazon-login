import Amazon_Login
import Byte
import Clock_Concurrency
import HTTP
import HTTP_Client
import IETF_RFC_3986
import IETF_RFC_6749
import IETF_RFC_6750
import IETF_RFC_9110
import OAuth
import Standard_Library_Extensions_Test_Support
import Testing
import Time

@Suite(.hang) struct `Amazon.Login Tests` {
    static let proof = "client_id=client-invented&client_secret=secret%2Finvented"

    static func refresh(_ text: String) throws -> OAuth.Hidden<IETF.RFC.`6749`.Token.Refresh> { OAuth.Hidden(try .init(text)) }

    @Test func `a refresh is one form sent to the region, and nothing else`() async throws {
        let service = Service { _ in Service.granted("first|one", refresh: "again|kept") }
        let token = try await service.login().token(by: .refresh(Self.refresh("again|kept")))
        let request = try #require(await service.requests.first)
        #expect(await service.requests.count == 1)
        #expect(request.method == .post)
        #expect(request.target.reference == "https://api.amazon.co.uk/auth/o2/token")
        #expect(request.headers.map(\.name) == [.accept, .contentType])
        #expect(request.headers.map(\.value.text) == ["application/json", "application/x-www-form-urlencoded"])
        #expect(await service.bodies == ["grant_type=refresh_token&refresh_token=again%7Ckept&" + Self.proof])
        #expect(token.access.value.token == "first|one")
        #expect(token.refresh?.value.rawValue == "again|kept")
        #expect(token.expires == token.issued + .seconds(3600))
    }

    @Test(arguments: [
        (Amazon.Login.Region.america, "https://api.amazon.com/auth/o2/token"),
        (.europe, "https://api.amazon.co.uk/auth/o2/token"),
        (.east, "https://api.amazon.co.jp/auth/o2/token"),
    ])
    func `each region has its own address`(_ region: Amazon.Login.Region, _ address: String) async throws {
        let service = Service { _ in Service.granted("one") }
        let login = try service.login(in: region)
        _ = try await login.token(by: .client(.init("creatorsapi::default")))
        #expect(login.region == region)
        #expect(await service.requests.map(\.target.reference) == [address])
    }

    @Test(arguments: ["sellingpartnerapi::notifications", "sellingpartnerapi::client_credential:rotation", "creatorsapi::default"])
    func `the client's own token is asked for with a scope`(_ scope: String) async throws {
        let service = Service { _ in Service.granted("one") }
        let token = try await service.login().token(by: .client(.init(scope)))
        let coded = scope.split(separator: ":", omittingEmptySubsequences: false).joined(separator: "%3A")
        #expect(await service.bodies == ["grant_type=client_credentials&scope=\(coded)&" + Self.proof])
        #expect(token.refresh == nil)
        #expect(token.scope?.rawValue == scope)
    }

    @Test func `a code is exchanged for a token and a refresh token`() async throws {
        let service = Service { _ in Service.granted("one", refresh: "again") }
        let login = try service.login(in: .america)
        let code = OAuth.Hidden(try IETF.RFC.`6749`.Authorization.Code("given"))
        let token = try await login.token(by: .code(code, redirect: .init("https://app.example.com/back")))
        _ = try await login.token(by: .code(code, redirect: nil))
        #expect(token.refresh?.value.rawValue == "again")
        #expect(
            await service.bodies == [
                "grant_type=authorization_code&code=given&redirect_uri=https%3A%2F%2Fapp.example.com%2Fback&" + Self.proof,
                "grant_type=authorization_code&code=given&" + Self.proof,
            ]
        )
    }

    @Test func `a refusal is a value with the service's code and words`() async throws {
        let service = Service { _ in
            Service.answer(#"{"error_description":"invented words","error":"invalid_grant"}"#, status: .badRequest)
        }
        await #expect(throws: OAuth.Error.refused(try .init(code: .invalidGrant, description: "invented words"))) {
            try await service.login().token(by: .refresh(Self.refresh("old")))
        }
    }

    @Test func `an answer that is no token and no refusal is a failure`() async throws {
        let broken = Service { _ in Service.answer("<html>", status: .serviceUnavailable) }
        await #expect(throws: OAuth.Error.status(.serviceUnavailable)) { try await broken.login().token(by: .client(.init("a"))) }
        let away = Amazon.Login(
            in: .europe,
            as: try .init("client-invented"),
            secret: OAuth.Hidden(try .init("secret-invented")),
            over: HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable },
            wall: Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 0))
        )
        await #expect(throws: OAuth.Error.client(.unreachable)) { try await away.token(by: .client(.init("a"))) }
    }

    @Test func `twenty calls that wait for the first token share one request`() async throws {
        let service = Service { count in Service.granted("t\(count)") }
        let credential = try service.login().credential(refreshing: Self.refresh("kept"))
        let tokens = try await withThrowingTaskGroup(of: String.self) { group in
            for _ in 0..<20 { group.addTask { try await credential.token().access.value.token } }
            return try await group.reduce(into: Set<String>()) { $0.insert($1) }
        }
        #expect(tokens == ["t1"])
        #expect(await service.requests.count == 1)
    }

    @Test func `a kept token is asked again a minute before its hour ends`() async throws {
        let clock = Clock.Test()
        let service = Service { count in Service.granted("t\(count)") }
        let login = try service.login(clock: clock)
        let refreshed = login.credential(refreshing: try Self.refresh("kept"))
        let granted = login.credential(for: try .init("creatorsapi::default"))
        #expect(try await refreshed.token().access.value.token == "t1")
        #expect(try await granted.token().access.value.token == "t2")
        await clock.advance(by: .seconds(3539))
        #expect(try await refreshed.token().access.value.token == "t1")
        #expect(try await granted.token().access.value.token == "t2")
        await clock.advance(by: .seconds(1))
        #expect(try await refreshed.token().access.value.token == "t3")
        #expect(try await granted.token().access.value.token == "t4")
        #expect(await service.requests.count == 4)
    }

    @Test func `the token of a code is kept in a store and refreshed from it`() async throws {
        let clock = Clock.Test()
        let service = Service { count in Service.granted("t\(count)", refresh: "r\(count)") }
        let login = try service.login(clock: clock)
        let store = OAuth.Store.Memory(try await login.token(by: .code(OAuth.Hidden(.init("given")), redirect: nil)))
        let credential = login.credential(in: store)
        #expect(try await credential.token().access.value.token == "t1")
        await clock.advance(by: .seconds(3600))
        #expect(try await credential.token().access.value.token == "t2")
        #expect(await service.bodies.last == "grant_type=refresh_token&refresh_token=r1&" + Self.proof)
        #expect(await store.token()?.refresh?.value.rawValue == "r2")
    }

    @Test func `no secret is in what is printed, reflected or dumped`() throws {
        let login = try Service { _ in Service.granted("one") }.login()
        let grants: [Amazon.Login.Grant] = [
            .refresh(try Self.refresh("secret/invented")),
            .code(OAuth.Hidden(try .init("secret/invented")), redirect: nil),
        ]
        var dumped = ""
        dump(login, to: &dumped)
        dump(grants, to: &dumped)
        #expect(!(dumped + "\(login) \(grants)" + String(reflecting: login) + String(reflecting: grants)).contains("secret/invented"))
    }
}
