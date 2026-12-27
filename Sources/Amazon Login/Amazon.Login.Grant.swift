public import Amazon
public import IETF_RFC_3986
public import IETF_RFC_6749
public import OAuth

extension Amazon.Login {
    // UNFROZEN: a list of grants that may grow
    public enum Grant: Hashable, Sendable {
        case refresh(OAuth.Hidden<IETF.RFC.`6749`.Token.Refresh>)
        case client(IETF.RFC.`6749`.Scope)
        case code(OAuth.Hidden<IETF.RFC.`6749`.Authorization.Code>, redirect: IETF.RFC.`3986`.URI?)
    }
}
