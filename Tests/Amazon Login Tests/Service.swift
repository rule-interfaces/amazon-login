import Amazon_Login
import Byte
import Clock_Concurrency
import HTTP
import HTTP_Client
import IETF_RFC_6749
import IETF_RFC_9110
import OAuth

actor Service {
    typealias Request = IETF.RFC.`9110`.Message.Request<[Byte]>
    typealias Response = IETF.RFC.`9110`.Message.Response<[Byte]>

    private(set) var requests: [Request] = []
    private let reply: @Sendable (Int) -> Response

    init(_ reply: @escaping @Sendable (Int) -> Response) {
        self.reply = reply
    }

    func answer(_ request: Request) -> Response {
        requests.append(request)
        return reply(requests.count)
    }

    var bodies: [String] { requests.map { String(decoding: ($0.content ?? []).map(\.bitPattern), as: UTF8.self) } }

    nonisolated var client: HTTP.Client { HTTP.Client.answered { request in await self.answer(request) } }
}

extension Service {
    static func answer(_ text: String, status: IETF.RFC.`9110`.Status = .ok) -> Response {
        Response(status: status, content: text.utf8.map(Byte.init(bitPattern:)))
    }

    static func granted(_ access: String, refresh: String? = nil) -> Response {
        let refresh = refresh.map { #","refresh_token":"\#($0)""# } ?? ""
        return answer(#"{"access_token":"\#(access)","token_type":"bearer","expires_in":3600\#(refresh)}"#)
    }

    nonisolated func login(in region: Amazon.Login.Region = .europe, clock: Clock.Test = Clock.Test()) throws -> Amazon.Login {
        Amazon.Login(
            in: region,
            as: try .init("client-invented"),
            secret: OAuth.Hidden(try .init("secret/invented")),
            over: client,
            wall: Clock.Wall { clock.now.underlying }
        )
    }
}
