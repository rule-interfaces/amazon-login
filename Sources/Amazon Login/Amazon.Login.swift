public import Amazon
public import Clock_Concurrency
public import HTTP
public import HTTP_Client
import IETF_RFC_3986
public import IETF_RFC_6749
import IETF_RFC_9207
public import OAuth

extension Amazon {
    // UNFROZEN: a login may gain parts
    public struct Login: Sendable {
        public let region: Region
        public let client: OAuth.Client
        let server: OAuth.Server

        public init(
            in region: Region,
            as identifier: IETF.RFC.`6749`.Client.Identifier,
            secret: OAuth.Hidden<IETF.RFC.`6749`.Client.Secret>,
            over client: HTTP.Client,
            wall: Clock.Wall
        ) {
            self.region = region
            self.client = OAuth.Client(identifier, authentication: .post(secret))
            self.server = OAuth.Server(region.metadata, over: client, wall: wall)
        }
    }
}

extension Amazon.Login.Region {
    fileprivate var metadata: OAuth.Server.Metadata {
        do {
            return OAuth.Server.Metadata(issuer: try IETF.RFC.`9207`.Issuer(service), token: try OAuth.Endpoint(service))
        } catch {
            preconditionFailure("the address of a region is an https address with a host")
        }
    }
}

extension Amazon.Login {
    public func token(by grant: Grant) async throws(OAuth.Error) -> OAuth.Token {
        switch grant {
        case .refresh(let refresh): try await server.refresh(refresh, as: client)
        case .client(let scope): try await server.token(as: client, scope: scope)
        case .code(let code, let redirect): try await server.token(for: code, redirect: redirect, as: client)
        }
    }
}

extension Amazon.Login {
    public func credential<Store: OAuth.Store.`Protocol`>(
        refreshing refresh: OAuth.Hidden<IETF.RFC.`6749`.Token.Refresh>,
        in store: Store = OAuth.Store.Memory()
    ) -> OAuth.Credential<Store> {
        OAuth.Credential(refreshing: refresh, by: server, as: client, in: store)
    }

    public func credential<Store: OAuth.Store.`Protocol`>(
        for scope: IETF.RFC.`6749`.Scope,
        in store: Store = OAuth.Store.Memory()
    ) -> OAuth.Credential<Store> {
        OAuth.Credential(grantedBy: server, to: client, scope: scope, in: store)
    }

    public func credential<Store: OAuth.Store.`Protocol`>(in store: Store) -> OAuth.Credential<Store> {
        OAuth.Credential(refreshedBy: server, as: client, in: store)
    }
}
