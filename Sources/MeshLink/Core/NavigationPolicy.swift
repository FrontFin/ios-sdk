import Foundation

/// Where a WebView navigation request goes. Covered by the shared navigation
/// vectors N1 to N9 (solution design §2.6).
enum NavigationDecision: Equatable {
    /// Load in the WebView.
    case load
    /// Cancel; the navigation reaches neither the WebView nor the OS.
    case block
    /// Hand `url` to the OS (wallet app, exchange app or browser). When opening
    /// it fails and `fallbackURL` is set, open that instead.
    case openExternal(url: String, fallbackURL: String? = nil)
}

/// Who started a navigation request.
enum NavigationSource: Equatable {
    /// The main frame, on Link's origin.
    case link
    /// No source frame, or any source before the first main-frame commit: the
    /// SDK's own load and its redirects.
    case none
    /// Everything else (an embedded frame, or a page off Link's origin).
    case untrusted
}

enum NavigationPolicy {
    /// Schemes never loaded or handed to the OS from web content. `javascript:`
    /// and `data:` execute in whatever context receives them; `file:` and
    /// `content:` reach local storage; `android-app:` addresses an arbitrary
    /// component; `blob:` is meaningless outside the page; `http:` is cleartext.
    private static let blockedSchemes: Set<String> = [
        "javascript", "data", "file", "content", "android-app", "blob", "http"
    ]

    /// `about:` pages a subframe may legitimately load (e.g. captcha iframes).
    private static let allowedAboutPages: Set<String> = ["about:blank", "about:srcdoc"]

    /// Where a navigation request goes.
    ///
    /// - A subframe loads any `https` page (captcha, payment iframes) and
    ///   nothing else, whoever started it. It never opens another app.
    /// - `about:blank` and `about:srcdoc` load only in a subframe.
    /// - The main frame loads Link's origin only when the request comes from
    ///   Link or the SDK itself and carries this session's `token` and
    ///   `clientId`. Another Link session cannot replace the page.
    /// - Any other main-frame target (OAuth, on-ramp, exchange hand-off, wallet
    ///   scheme) leaves the app, and only when Link's own page started it.
    static func decideNavigation(
        url: String,
        isMainFrame: Bool,
        source: NavigationSource,
        link: LinkURLBuilder.Built
    ) -> NavigationDecision {
        guard let scheme = URLOrigin.scheme(of: url), !blockedSchemes.contains(scheme) else {
            return .block
        }
        if scheme == "about" {
            return !isMainFrame && allowedAboutPages.contains(url.lowercased()) ? .load : .block
        }
        if !isMainFrame {
            return scheme == "https" ? .load : .block
        }
        if scheme == "https", URLOrigin.origin(of: url) == link.origin {
            return source != .untrusted && carriesSession(url, link) ? .load : .block
        }
        return source == .link ? externalDecision(url: url, scheme: scheme) : .block
    }

    /// Where a `window.open()` / `target="_blank"` request goes. A new window
    /// never opens inside the SDK: `https` and wallet schemes leave the app,
    /// anything else is dropped. Only Link's own page may open one.
    static func decideNewWindow(url: String, source: NavigationSource) -> NavigationDecision {
        guard source == .link,
              let scheme = URLOrigin.scheme(of: url),
              !blockedSchemes.contains(scheme),
              scheme != "about"
        else {
            return .block
        }
        return externalDecision(url: url, scheme: scheme)
    }

    /// The URL's `token` and `clientId` are the session's.
    private static func carriesSession(_ url: String, _ link: LinkURLBuilder.Built) -> Bool {
        URLOrigin.queryValue(of: "token", in: url) == link.token
            && URLOrigin.queryValue(of: "clientId", in: url) == link.clientId
    }

    private static func externalDecision(url: String, scheme: String) -> NavigationDecision {
        scheme == "https" ? .openExternal(url: url) : externalAppDecision(url: url, scheme: scheme)
    }

    private static func externalAppDecision(url: String, scheme: String) -> NavigationDecision {
        if scheme == "intent" {
            return intentDecision(url: url)
        }
        // Deliberately not gated on `canOpenURL`: iOS caps
        // `LSApplicationQueriesSchemes` at 50, so it answers false for wallets
        // the integrator's Info.plist does not list.
        return .openExternal(url: url)
    }

    /// Android `intent://` URL → the plain deep link it describes, plus its
    /// `browser_fallback_url`. iOS does not receive `intent:` from WebKit, but
    /// the rule is kept so the shared vector set (N6) passes on every platform.
    private static func intentDecision(url: String) -> NavigationDecision {
        // Only a hierarchical `intent://…#Intent;…` URL is handled. A malformed
        // one like `intent:#Intent;…` (no `//` authority) puts its fragment
        // before the assumed `intent://` prefix length, which would slice an
        // invalid range below; reject it up front.
        let prefix = "intent://"
        guard url.count >= prefix.count,
              url.prefix(prefix.count).lowercased() == prefix,
              let fragmentRange = url.range(of: "#Intent;")
        else {
            return .block
        }
        let target = String(url[url.index(url.startIndex, offsetBy: "intent://".count)..<fragmentRange.lowerBound])
        var fields: [String: String] = [:]
        for part in url[fragmentRange.upperBound...].split(separator: ";", omittingEmptySubsequences: true) {
            if let separator = part.firstIndex(of: "="), separator > part.startIndex {
                fields[String(part[part.startIndex..<separator])] = String(part[part.index(after: separator)...])
            }
        }

        let fallbackURL = decodeFallback(fields["S.browser_fallback_url"])
        let scheme = fields["scheme"]?.lowercased()
        let launchable = scheme.map { isLaunchableScheme($0) } ?? false

        if let scheme, launchable {
            let deepLink = "\(scheme)://\(target)"
            return .openExternal(url: deepLink, fallbackURL: fallbackURL)
        }
        if let fallbackURL {
            return .openExternal(url: fallbackURL)
        }
        return .block
    }

    private static func isLaunchableScheme(_ scheme: String) -> Bool {
        URLOrigin.isValidScheme(scheme)
            && !blockedSchemes.contains(scheme) && scheme != "intent" && scheme != "about"
    }

    private static func decodeFallback(_ value: String?) -> String? {
        guard let value, let decoded = value.removingPercentEncoding else {
            return nil
        }
        guard URLOrigin.scheme(of: decoded) == "https", URLOrigin.origin(of: decoded) != nil else {
            return nil
        }
        return decoded
    }
}
