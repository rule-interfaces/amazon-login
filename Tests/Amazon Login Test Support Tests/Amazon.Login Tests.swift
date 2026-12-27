import Amazon_Login
import Amazon_Login_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Amazon.Login Tests` {
    static let wall = Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 0))

    @Test func `a calling package gets the token it invented, without a network`() async throws {
        let answer = try IETF.RFC.`6749`.Token.Response(accessToken: .init("access-invented"), tokenType: .bearer, expiresIn: .seconds(3600))
        let login = try Amazon.Login.invented(granting: answer, wall: Self.wall)
        let grant = Amazon.Login.Grant.client(try .init("creatorsapi::default"))
        #expect(try await login.token(by: grant).access.value.token == "access-invented")
        #expect(login.region == .europe)
    }

    @Test func `a calling package gets the refusal it invented`() async throws {
        let refusal = try IETF.RFC.`6749`.Token.Error(code: .invalidClient)
        let login = try Amazon.Login.invented(in: .east, refusing: refusal, wall: Self.wall)
        await #expect(throws: OAuth.Error.refused(refusal)) {
            try await login.credential(refreshing: OAuth.Hidden(.init("refresh-invented"))).token()
        }
        #expect(login.region == .east)
    }
}
