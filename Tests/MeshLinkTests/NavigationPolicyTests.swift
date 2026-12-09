import Foundation
import Testing

@testable import MeshLink

struct NavVectorFile: Decodable {
    let linkOrigin: String
    let token: String
    let clientId: String
    let vectors: [NavVector]
}

struct NavVector: Decodable {
    let id: String
    let url: String
    let isTopFrame: Bool?
    let newWindow: Bool?
    let source: String?
    let expected: ExpectedDecision
}

struct ExpectedDecision: Decodable {
    let action: String
    let url: String?
    let fallbackUrl: String?

    func decision() -> NavigationDecision {
        switch action {
        case "load": return .load
        case "block": return .block
        case "open-external": return .openExternal(url: url ?? "", fallbackURL: fallbackUrl)
        default: return .block
        }
    }
}

extension NavVector {
    /// "link" (default) | "sdk" | "subframe".
    func navigationSource() -> NavigationSource {
        switch source {
        case "sdk": return .none
        case "subframe": return .untrusted
        default: return .link
        }
    }
}

@Suite("Navigation policy: shared vectors, N1 to N9")
struct NavigationVectorTests {
    static let file: NavVectorFile = {
        let data = try! Vectors.data("navigation.json")
        return try! JSONDecoder().decode(NavVectorFile.self, from: data)
    }()

    @Test(arguments: file.vectors)
    func matchesVector(_ vector: NavVector) {
        let file = NavigationVectorTests.file
        let session = LinkURLBuilder.Built(
            href: file.linkOrigin, origin: file.linkOrigin, token: file.token, clientId: file.clientId
        )
        let decision: NavigationDecision
        if vector.newWindow == true {
            decision = NavigationPolicy.decideNewWindow(url: vector.url, source: vector.navigationSource())
        } else {
            decision = NavigationPolicy.decideNavigation(
                url: vector.url,
                isMainFrame: vector.isTopFrame ?? true,
                source: vector.navigationSource(),
                link: session
            )
        }
        #expect(decision == vector.expected.decision(), "vector \(vector.id)")
    }
}

private let link = LinkURLBuilder.Built(
    href: "https://link.meshpay.com/?token=tok&clientId=cid",
    origin: "https://link.meshpay.com",
    token: "tok",
    clientId: "cid"
)

/// Main-frame navigation from Link's own page, the common case.
private func decide(_ url: String, main: Bool = true, from source: NavigationSource = .link) -> NavigationDecision {
    NavigationPolicy.decideNavigation(url: url, isMainFrame: main, source: source, link: link)
}

@Suite("Navigation policy: extra cases")
struct NavigationPolicyExtraTests {
    @Test func blocksURLsWithoutSchemeOrWithWhitespace() {
        #expect(decide("") == .block)
        #expect(decide("link.meshpay.com") == .block)
        #expect(decide("metamask://wc ?uri=1") == .block)
    }

    @Test func treatsADifferentLinkEnvironmentAsExternal() {
        #expect(decide("https://link.sbx.meshpay.com/") == .openExternal(url: "https://link.sbx.meshpay.com/"))
    }

    @Test func doesNotTrustALookalikeHostWithCredentials() {
        #expect(
            decide("https://link.meshpay.com@evil.com/") == .openExternal(url: "https://link.meshpay.com@evil.com/")
        )
    }

    @Test func blocksCustomSchemesTargetingSubframes() {
        // A 302 inside a third-party iframe Link created keeps Link as the source.
        #expect(decide("trust://open", main: false) == .block)
        #expect(decide("trust://open", main: false, from: .untrusted) == .block)
        #expect(decide("trust://open", main: false, from: .none) == .block)
    }

    @Test func allowsAboutSrcdocFrames() {
        #expect(decide("about:srcdoc", main: false, from: .untrusted) == .load)
    }

    @Test func blocksAboutBlankInTheMainFrame() {
        #expect(decide("about:blank") == .block)
        #expect(decide("about:blank", from: .none) == .block)
        #expect(decide("about:blank", main: false, from: .untrusted) == .load)
    }

    @Test func loadsLinkOriginInTheMainFrameOnlyWithTheSessionToken() {
        let good = "https://link.meshpay.com/?token=tok&clientId=cid"
        #expect(decide(good, from: .link) == .load)
        #expect(decide(good, from: .none) == .load)
        #expect(decide(good, from: .untrusted) == .block)
        #expect(decide("https://link.meshpay.com/?token=tok&clientId=other") == .block)
        #expect(decide("https://link.meshpay.com/") == .block)
    }

    @Test func readsTheFirstOccurrenceOfTokenAndClientId() {
        #expect(decide("https://link.meshpay.com/?token=tok&token=evil&clientId=cid") == .load)
        #expect(decide("https://link.meshpay.com/?token=evil&token=tok&clientId=cid") == .block)
        #expect(decide("https://link.meshpay.com/?th=dark&clientId=cid&token=tok#token=x") == .load)
    }

    @Test func decodesQueryValuesLikeURLSearchParams() {
        let spaced = LinkURLBuilder.Built(
            href: "", origin: "https://link.meshpay.com", token: "a b+c", clientId: "cid"
        )
        let url = "https://link.meshpay.com/?token=a+b%2Bc&clientId=cid"
        #expect(
            NavigationPolicy.decideNavigation(url: url, isMainFrame: true, source: .link, link: spaced) == .load
        )
        let literalPlus = LinkURLBuilder.Built(
            href: "", origin: "https://link.meshpay.com", token: "a+b+c", clientId: "cid"
        )
        #expect(
            NavigationPolicy.decideNavigation(url: url, isMainFrame: true, source: .link, link: literalPlus) == .block
        )
    }

    @Test func ignoresAQueryInsideTheFragment() {
        #expect(decide("https://link.meshpay.com/#?token=tok&clientId=cid") == .block)
    }

    @Test func opensForeignMainFrameLoadsOnlyFromLink() {
        let url = "https://www.coinbase.com/oauth/authorize"
        #expect(decide(url, from: .link) == .openExternal(url: url))
        #expect(decide(url, from: .none) == .block)
        #expect(decide(url, from: .untrusted) == .block)
        #expect(decide("trust://open", from: .none) == .block)
        #expect(decide("trust://open", from: .untrusted) == .block)
    }

    @Test func blocksMalformedIntentWithoutAuthority() {
        // Regression: a non-hierarchical `intent:` URL whose fragment precedes
        // the assumed `intent://` prefix length must be blocked, not crash.
        #expect(decide("intent:#Intent;scheme=metamask;end") == .block)
        #expect(decide("intent:#Intent;end") == .block)
        // A well-formed intent:// with an empty target still resolves safely.
        #expect(decide("intent://#Intent;scheme=metamask;end") == .openExternal(url: "metamask://"))
    }

    @Test func blocksNonASCIISchemes() {
        // A Cyrillic look-alike of `metamask:` is not a scheme, so it is blocked
        // rather than handed to the OS.
        let lookalike = "m\u{435}tamask://wc?uri=1"
        #expect(decide(lookalike) == .block)
        #expect(NavigationPolicy.decideNewWindow(url: lookalike, source: .link) == .block)
        // The same through an Android intent's `scheme=` field: not launchable.
        #expect(decide("intent://wc#Intent;scheme=m\u{E9}tamask;end") == .block)
    }

    @Test func decideNewWindowOpensWalletSchemesAndBlocksUnsafeOnes() {
        #expect(NavigationPolicy.decideNewWindow(url: "metamask://wc", source: .link) == .openExternal(url: "metamask://wc"))
        #expect(NavigationPolicy.decideNewWindow(url: "javascript:alert(1)", source: .link) == .block)
        #expect(NavigationPolicy.decideNewWindow(url: "about:blank", source: .link) == .block)
        #expect(NavigationPolicy.decideNewWindow(url: "", source: .link) == .block)
    }

    @Test func decideNewWindowBlocksEverySourceButLink() {
        let url = "https://www.coinbase.com/onramp"
        #expect(NavigationPolicy.decideNewWindow(url: url, source: .link) == .openExternal(url: url))
        #expect(NavigationPolicy.decideNewWindow(url: url, source: .untrusted) == .block)
        #expect(NavigationPolicy.decideNewWindow(url: url, source: .none) == .block)
    }
}

extension NavVector: CustomTestStringConvertible {
    var testDescription: String { id }
}
