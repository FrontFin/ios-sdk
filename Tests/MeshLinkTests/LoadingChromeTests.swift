import Testing

@testable import MeshLink

@Suite("Loader and close button timing")
struct LoadingChromeTests {
    @Test func startsWithNothingShown() {
        let chrome = LoadingChrome()
        #expect(!chrome.isLoaderVisible)
        #expect(!chrome.isCloseButtonVisible)
        #expect(!chrome.isLoaded)
    }

    @Test func slowLoadShowsLoaderThenCloseButton() {
        var chrome = LoadingChrome()
        chrome.loaderDelayElapsed()
        #expect(chrome.isLoaderVisible)
        #expect(!chrome.isCloseButtonVisible)
        chrome.closeButtonDelayElapsed()
        #expect(chrome.isLoaderVisible)
        #expect(chrome.isCloseButtonVisible)
    }

    @Test func linkLoadedHidesBothAndBlocksLateTimers() {
        var chrome = LoadingChrome()
        chrome.loaderDelayElapsed()
        chrome.closeButtonDelayElapsed()
        chrome.linkLoaded()
        #expect(!chrome.isLoaderVisible)
        #expect(!chrome.isCloseButtonVisible)

        var early = LoadingChrome()
        early.linkLoaded()
        early.loaderDelayElapsed()
        early.closeButtonDelayElapsed()
        #expect(!early.isLoaderVisible)
        #expect(!early.isCloseButtonVisible)
    }

    @Test func linkPageCommitHidesLoaderAndKeepsItHidden() {
        var chrome = LoadingChrome()
        chrome.loaderDelayElapsed()
        chrome.pageCommitted(onLinkOrigin: true)
        #expect(!chrome.isLoaderVisible)

        var early = LoadingChrome()
        early.pageCommitted(onLinkOrigin: true)
        early.loaderDelayElapsed()
        #expect(!early.isLoaderVisible)
        // The close button still waits for `loaded`, not for the commit.
        early.closeButtonDelayElapsed()
        #expect(early.isCloseButtonVisible)
    }

    @Test func foreignPageCommitBeforeLoadKeepsLoader() {
        var chrome = LoadingChrome()
        chrome.pageCommitted(onLinkOrigin: false)
        chrome.loaderDelayElapsed()
        #expect(chrome.isLoaderVisible)
        #expect(!chrome.isCloseButtonVisible)
    }

    @Test func afterLoadCloseButtonFollowsCurrentPage() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.pageCommitted(onLinkOrigin: false)
        #expect(chrome.isCloseButtonVisible)
        chrome.pageCommitted(onLinkOrigin: true)
        chrome.linkLoaded()
        chrome.pageFinished(onLinkOrigin: true)
        #expect(!chrome.isCloseButtonVisible)
        #expect(!chrome.isLoaderVisible)
    }

    @Test func newLinkPageThatNeverLoadsShowsCloseButtonAfterDelay() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        // Link reloads and the new page never boots.
        chrome.navigationStarted()
        chrome.pageCommitted(onLinkOrigin: true)
        chrome.pageFinished(onLinkOrigin: true)
        #expect(!chrome.isCloseButtonVisible)
        chrome.closeButtonDelayElapsed()
        #expect(chrome.isCloseButtonVisible)
        #expect(!chrome.isLoaderVisible)
        #expect(chrome.isLoaded)

        chrome.linkLoaded()
        #expect(!chrome.isCloseButtonVisible)
    }

    @Test func slowNewLinkPageAfterLoadShowsCloseButtonAfterDelay() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.navigationStarted()
        chrome.pageCommitted(onLinkOrigin: true)
        #expect(!chrome.isCloseButtonVisible)
        chrome.closeButtonDelayElapsed()
        #expect(chrome.isCloseButtonVisible)

        chrome.linkLoaded()
        chrome.pageFinished(onLinkOrigin: true)
        chrome.closeButtonDelayElapsed()
        #expect(!chrome.isCloseButtonVisible)
    }

    @Test func newLinkPageThatFinishesAfterDelayKeepsCloseButton() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.navigationStarted()
        chrome.pageCommitted(onLinkOrigin: true)
        chrome.closeButtonDelayElapsed()
        chrome.pageFinished(onLinkOrigin: true)
        #expect(chrome.isCloseButtonVisible)
    }

    @Test func reloadedLinkPageThatLoadsNeverShowsCloseButton() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.navigationStarted()
        chrome.pageCommitted(onLinkOrigin: true)
        #expect(!chrome.isCloseButtonVisible)
        chrome.linkLoaded()
        chrome.pageFinished(onLinkOrigin: true)
        #expect(!chrome.isCloseButtonVisible)

        // Link reports `loaded` after the page finished, within the delay.
        var late = LoadingChrome()
        late.linkLoaded()
        late.navigationStarted()
        late.pageCommitted(onLinkOrigin: true)
        late.pageFinished(onLinkOrigin: true)
        #expect(!late.isCloseButtonVisible)
        late.linkLoaded()
        #expect(!late.isCloseButtonVisible)
    }

    @Test func failedNavigationAfterLoadKeepsCloseButtonUntilNextNavigation() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.navigationFailedAfterLoad()
        #expect(chrome.isCloseButtonVisible)
        // Still on Link's origin, but the document failed.
        chrome.pageFinished(onLinkOrigin: true)
        #expect(chrome.isCloseButtonVisible)

        chrome.navigationStarted()
        chrome.pageCommitted(onLinkOrigin: true)
        #expect(!chrome.isCloseButtonVisible)
    }

    @Test func endedHidesLoaderAndBlocksLateTimers() {
        var chrome = LoadingChrome()
        chrome.loaderDelayElapsed()
        chrome.ended()
        #expect(!chrome.isLoaderVisible)
        chrome.loaderDelayElapsed()
        chrome.closeButtonDelayElapsed()
        #expect(!chrome.isLoaderVisible)
        #expect(!chrome.isCloseButtonVisible)
    }

    // MARK: - Unresponsive page

    @Test func unresponsivePageShowsCloseButtonAndRecoveryHidesIt() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.pageUnresponsive()
        #expect(chrome.isCloseButtonVisible)
        #expect(!chrome.isPageResponsive)
        chrome.pageResponsive()
        #expect(!chrome.isCloseButtonVisible)
        #expect(chrome.isPageResponsive)
    }

    @Test func unresponsiveBeforeLoadedHasNoEffect() {
        var chrome = LoadingChrome()
        chrome.pageUnresponsive()
        #expect(!chrome.isCloseButtonVisible)
        #expect(chrome.isPageResponsive)
    }

    @Test func newPageCommitClearsUnresponsiveState() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.pageUnresponsive()
        chrome.navigationStarted()
        chrome.pageCommitted(onLinkOrigin: true)
        #expect(chrome.isPageResponsive)
        #expect(!chrome.isCloseButtonVisible)
    }

    @Test func linkLoadedClearsUnresponsiveState() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.pageUnresponsive()
        chrome.linkLoaded()
        #expect(chrome.isPageResponsive)
        #expect(!chrome.isCloseButtonVisible)
    }

    @Test func endedBlocksUnresponsiveCloseButton() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.ended()
        chrome.pageUnresponsive()
        #expect(!chrome.isCloseButtonVisible)
        #expect(chrome.isPageResponsive)
    }

    @Test func respondingPageKeepsCloseButtonHidden() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.pageResponsive()
        chrome.pageResponsive()
        #expect(!chrome.isCloseButtonVisible)
    }

    @Test func pageFinishedWhileUnresponsiveKeepsCloseButton() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.pageUnresponsive()
        chrome.pageFinished(onLinkOrigin: true)
        #expect(chrome.isCloseButtonVisible)
    }

    @Test func recoveryAfterFailedNavigationKeepsCloseButton() {
        var chrome = LoadingChrome()
        chrome.linkLoaded()
        chrome.navigationFailedAfterLoad()
        chrome.pageUnresponsive()
        chrome.pageResponsive()
        #expect(chrome.isCloseButtonVisible)
    }
}
