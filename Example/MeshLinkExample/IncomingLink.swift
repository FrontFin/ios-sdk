import Foundation
import MeshLink

/// What `mfs-ios://link?token=…` carries, decoded from the link token.
///
/// `mesh-token --app mfs-ios` (mesh-link-token-cli) sends this link. The link
/// token is the Link URL, base64-encoded:
/// `https://link.<env>.meshpay.com/?token=…&clientId=…`; a percent-encoded
/// plain URL also works. Never log it: it carries a session token.
struct IncomingLink: Equatable {
    /// The scheme registered in `project.yml` (`CFBundleURLTypes`).
    static let scheme = "mfs-ios"
    /// The host of `mfs-ios://link?token=…`.
    static let host = "link"

    let token: String
    let clientId: String
    let environment: LinkEnvironment

    /// Reads `mfs-ios://link?token=<link token>`. `nil` for any other URL, and
    /// for a token that is not a Mesh Link URL with a session token and a client ID.
    init?(url: URL) {
        guard url.scheme == Self.scheme, url.host == Self.host,
              let linkToken = Self.query(url, "token"),
              let linkUrl = Self.decodeLinkUrl(linkToken),
              linkUrl.scheme == "https",
              let environment = Self.environment(forHost: linkUrl.host),
              let token = Self.query(linkUrl, "token"),
              let clientId = Self.query(linkUrl, "clientId")
        else {
            return nil
        }
        self.token = token
        self.clientId = clientId
        self.environment = environment
    }

    /// A query parameter, trimmed; `nil` when missing or blank.
    private static func query(_ url: URL, _ name: String) -> String? {
        let value = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?.first { $0.name == name }?.value?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return value?.isEmpty == false ? value : nil
    }

    private static func decodeLinkUrl(_ linkToken: String) -> URL? {
        if linkToken.hasPrefix("https://") {
            return URL(string: linkToken)
        }
        var base64 = linkToken
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        base64 += String(repeating: "=", count: (4 - base64.count % 4) % 4)
        guard let data = Data(base64Encoded: base64),
              let string = String(data: data, encoding: .utf8)
        else {
            return nil
        }
        return URL(string: string)
    }

    /// Link hosts, as in the SDK and mesh-link-token-cli. Any other host is not a test link.
    private static func environment(forHost host: String?) -> LinkEnvironment? {
        switch host {
        case "link.meshpay.com": .prod
        case "link.sbx.meshpay.com": .sbx
        case "link.dev.meshpay.com": .dev
        default: nil
        }
    }
}
