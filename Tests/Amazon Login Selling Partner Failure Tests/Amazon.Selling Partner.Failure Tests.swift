#if SellingPartner
    import Amazon_Login_Selling_Partner_Failure
    import Byte
    import Testing

    @Suite struct `Amazon.Selling Partner.Failure Tests` {}

    extension `Amazon.Selling Partner.Failure Tests` {
        static let many = IETF.RFC.`9110`.Status(429)

        static func answer(_ body: String) -> HTTP.Router.Response {
            var response = HTTP.Router.Response(status: Self.many, headers: [], content: body.utf8.map(Byte.init(bitPattern:)))
            response.headers.append(.init(name: .init(unchecked: "x-amzn-ratelimit-limit"), value: .init(unchecked: "0.0167")))
            response.headers.append(.init(name: .init(unchecked: "x-amzn-RequestId"), value: .init(unchecked: "f1a2")))
            return response
        }

        @Test
        func `a refusal gives Amazon's reasons, the limit of the call and the number of the request`() throws {
            var response = Self.answer(#"{"errors":[{"code":"QuotaExceeded","message":"You exceeded your quota.","details":""}]}"#)
            let failure = try Amazon.`Selling Partner`.Failure.refusal.parse(&response)
            guard case .refused(let status, let reasons, let limit, let request) = failure else {
                Issue.record("not refused")
                return
            }

            #expect(status == Self.many)
            #expect(reasons == [.init(code: "QuotaExceeded", message: "You exceeded your quota.", details: "")])
            #expect(limit?.text == "0.0167")
            #expect(limit?.value != nil)
            #expect(request == "f1a2")
        }

        @Test
        func `a refusal without the header or without JSON is still a refusal`() throws {
            var response = HTTP.Router.Response(status: .badGateway, headers: [], content: "Bad Gateway".utf8.map(Byte.init(bitPattern:)))

            #expect(try Amazon.`Selling Partner`.Failure.refusal.parse(&response) == .refused(.badGateway, reasons: [], limit: nil, request: nil))
        }

        @Test
        func `a refusal is written as it is read`() throws {
            var response = Self.answer(#"{"errors":[{"code":"InvalidInput","message":"No order"}]}"#)
            let failure = try Amazon.`Selling Partner`.Failure.refusal.parse(&response)
            var written = HTTP.Router.Response(status: .ok)
            try Amazon.`Selling Partner`.Failure.refusal.serialize(failure, into: &written)

            #expect(try Amazon.`Selling Partner`.Failure.refusal.parse(&written) == failure)
        }
    }
#endif
