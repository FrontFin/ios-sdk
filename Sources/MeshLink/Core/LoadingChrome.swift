import Foundation

/// Decides when the native loader and close button show around Link. Pure
/// state, so the timing rules are unit-tested without a WebView; the view
/// controller feeds it events and mirrors the two flags onto its views.
///
/// - Loader: appears after ``Constants/loaderDelay`` unless Link's own page has
///   committed (it then draws its own loading state) or Link reported `loaded`.
/// - Close button: appears after ``Constants/closeButtonDelay`` until the page
///   on screen reports `loaded` (Link draws its own close). Each new page gets
///   the same delay. After the first `loaded` it also shows on a foreign page
///   or a failed navigation, so the user always has a way out. It also shows
///   while Link has stopped responding, because Link's own close cannot run then.
struct LoadingChrome: Equatable {
    private(set) var isLoaderVisible = false
    private(set) var isCloseButtonVisible = false
    /// Link reported `loaded` over the bridge at least once this session.
    private(set) var isLoaded = false
    /// The loaded page answers the liveness check. A new page resets it.
    private(set) var isLinkResponding = true
    /// The page on screen reported `loaded`. A new page clears it.
    private var isPageLoaded = false

    private var isLinkPageCommitted = false
    private var isNavigationFailed = false
    private var isEnded = false

    mutating func loaderDelayElapsed() {
        if !isEnded, !isLoaded, !isLinkPageCommitted {
            isLoaderVisible = true
        }
    }

    mutating func closeButtonDelayElapsed() {
        if !isEnded, !isPageLoaded {
            isCloseButtonVisible = true
        }
    }

    /// A new top-frame navigation started; it replaces any failed document.
    mutating func navigationStarted() {
        isNavigationFailed = false
    }

    /// A top-frame page committed. `onLinkOrigin` is false for a foreign page,
    /// an error page or no URL.
    mutating func pageCommitted(onLinkOrigin: Bool) {
        isPageLoaded = false
        isLinkResponding = true
        if onLinkOrigin {
            isLinkPageCommitted = true
            isLoaderVisible = false
        }
        updateCloseButtonAfterLoad(onLinkOrigin: onLinkOrigin)
    }

    mutating func pageFinished(onLinkOrigin: Bool) {
        // A page that has not reported `loaded` keeps what the close-button delay set.
        if isPageLoaded {
            updateCloseButtonAfterLoad(onLinkOrigin: onLinkOrigin)
        }
    }

    mutating func linkLoaded() {
        isLoaded = true
        isPageLoaded = true
        isLinkResponding = true
        isNavigationFailed = false
        isLoaderVisible = false
        isCloseButtonVisible = false
    }

    /// A navigation failed after Link loaded: keep the session, offer a way out.
    mutating func navigationFailedAfterLoad() {
        isNavigationFailed = true
        isCloseButtonVisible = true
    }

    /// Link stopped answering. Its own close cannot run, so show the native one.
    mutating func linkStopped() {
        guard !isEnded, isPageLoaded else {
            return
        }
        isLinkResponding = false
        isCloseButtonVisible = true
    }

    /// Link answers again. An answer between a new page commit and its `loaded`
    /// is ignored. After `loaded`, any answer counts, also one from the old page.
    /// The close button then follows the failed-navigation rule only.
    mutating func linkResponds() {
        guard !isEnded, isPageLoaded else {
            return
        }
        isLinkResponding = true
        isCloseButtonVisible = isNavigationFailed
    }

    /// The session delivered its outcome; nothing appears from now on.
    mutating func ended() {
        isEnded = true
        isLoaderVisible = false
    }

    private mutating func updateCloseButtonAfterLoad(onLinkOrigin: Bool) {
        if isLoaded {
            isCloseButtonVisible = isNavigationFailed || !onLinkOrigin || !isLinkResponding
        }
    }
}
