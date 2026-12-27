public import Amazon_Login
import Byte_Test_Support
import IETF_RFC_9110

extension Amazon.Login {
    public static func invented(in region: Region = .europe, over client: HTTP.Client, wall: Clock.Wall) throws(IETF.RFC.`6749`.Error) -> Self {
        Self(
            in: region,
            as: try IETF.RFC.`6749`.Client.Identifier("client-invented"),
            secret: OAuth.Hidden(try IETF.RFC.`6749`.Client.Secret("secret-invented")),
            over: client,
            wall: wall
        )
    }

    public static func invented(
        in region: Region = .europe,
        granting response: IETF.RFC.`6749`.Token.Response,
        wall: Clock.Wall
    ) throws(IETF.RFC.`6749`.Error) -> Self {
        let content = response.encoded().map(Byte.init(bitPattern:))
        return try invented(in: region, over: .answered { _ in IETF.RFC.`9110`.Message.Response(status: .ok, content: content) }, wall: wall)
    }

    public static func invented(
        in region: Region = .europe,
        refusing error: IETF.RFC.`6749`.Token.Error,
        wall: Clock.Wall
    ) throws(IETF.RFC.`6749`.Error) -> Self {
        let content = error.encoded().map(Byte.init(bitPattern:))
        return try invented(in: region, over: .answered { _ in IETF.RFC.`9110`.Message.Response(status: error.status(), content: content) }, wall: wall)
    }
}
