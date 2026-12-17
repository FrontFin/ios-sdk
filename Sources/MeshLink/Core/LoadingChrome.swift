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
///   while the page on screen does not respond, because Link's own close
///   cannot run then.
struct LoadingChrome: Equatable {
    private(set) var isLoaderVisible = false
    private(set) var isCloseButtonVisible = false
    /// Link reported `loaded` over the bridge at least once this session.
    private(set) var isLoaded = false
    /// The loaded page answers the heartbeat. A new page resets it.
    private(set) var isPageResponsive = true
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
        isPageResponsive = true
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
        isPageResponsive = true
        isNavigationFailed = false
        isLoaderVisible = false
        isCloseButtonVisible = false
    }

    /// A navigation failed after Link loaded: keep the session, offer a way out.
    mutating func navigationFailedAfterLoad() {
        isNavigationFailed = true
        isCloseButtonVisible = true
    }

    /// The loaded page stopped answering the heartbeat. Link's own close cannot
    /// run, so show the native one.
    mutating func pageUnresponsive() {
        guard !isEnded, isPageLoaded else {
            return
        }
        isPageResponsive = false
        isCloseButtonVisible = true
    }

    /// The page answers again. `isPageLoaded` means the page on screen is
    /// Link's own: only Link's main frame can report `loaded`, and a new commit
    /// clears it. So the close button follows the failed-navigation rule only.
    mutating func pageResponsive() {
        guard !isEnded else {
            return
        }
        isPageResponsive = true
        if isLoaded, isPageLoaded {
            isCloseButtonVisible = isNavigationFailed
        }
    }

    /// The session delivered its outcome; nothing appears from now on.
    mutating func ended() {
        isEnded = true
        isLoaderVisible = false
    }

    private mutating func updateCloseButtonAfterLoad(onLinkOrigin: Bool) {
        if isLoaded {
            isCloseButtonVisible = isNavigationFailed || !onLinkOrigin || !isPageResponsive
        }
    }
}
