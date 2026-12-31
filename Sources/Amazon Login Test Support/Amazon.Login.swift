public import Amazon_Login
import OAuth_Test_Support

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
        try invented(in: region, over: .granting(response), wall: wall)
    }

    public static func invented(
        in region: Region = .europe,
        refusing error: IETF.RFC.`6749`.Token.Error,
        wall: Clock.Wall
    ) throws(IETF.RFC.`6749`.Error) -> Self {
        try invented(in: region, over: .refusing(error), wall: wall)
    }
}
