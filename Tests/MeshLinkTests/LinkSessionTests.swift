#if canImport(UIKit)
import UIKit
import Testing
import WebKit

@testable import MeshLink

@Suite("LinkSession configuration")
@MainActor
struct LinkSessionTests {
    @Test func reportsBlankTokenThroughOnError() {
        var captured: LinkError?
        let session = LinkSession(token: "   ", clientId: "c", onExit: { _ in }, onError: { captured = $0 })
        session.present(from: UIViewController())
        #expect(captured?.code == .loadError)
        #expect(captured?.message == "token is required.")
    }

    @Test func reportsBlankClientIdThroughOnError() {
        var captured: LinkError?
        let session = LinkSession(token: "t", clientId: "   ", onExit: { _ in }, onError: { captured = $0 })
        session.present(from: UIViewController())
        #expect(captured?.code == .loadError)
        #expect(captured?.message == "clientId is required.")
    }

    @Test func keepsTheOneOutcomeInitializersSourceCompatible() {
        // `onLoad` was added last with a default, so existing call sites, labeled
        // or with trailing closures, still compile and fire no load.
        var errors = 0
        let trailing = LinkSession(token: " ", clientId: "c") { _ in } onError: { _ in errors += 1 }
        trailing.present(from: UIViewController())
        let withLoad = LinkSession(token: " ", clientId: "c", onExit: { _ in }, onError: { _ in errors += 1 }, onLoad: { _ in
            Issue.record("onLoad must not fire for a session that never opened")
        })
        withLoad.present(from: UIViewController())
        #expect(errors == 2)
        #expect(LinkExitSummary(status: .canceled).outcome == nil)
    }

    /// What a session reported, in order.
    private final class Recorder {
        var events: [String] = []
        var loads: [LinkLoadInfo] = []
        var exits: [LinkExitSummary] = []
    }

    /// A session and its controller, wired as `present` wires them, with Link's
    /// bridge messages fed straight to the controller.
    private func liveSession(_ recorder: Recorder) throws -> LinkViewController {
        let session = LinkSession(
            token: "t",
            clientId: "c",
            onExit: { recorder.exits.append($0); recorder.events.append("exit") },
            onError: { _ in recorder.events.append("error") },
            onLoad: { recorder.loads.append($0); recorder.events.append("load") }
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        return try #require(session.makeController(token: "t", clientId: "c", in: window))
    }

    @Test func reportsTheFirstLoadedOnceWithItsInfo() throws {
        let recorder = Recorder()
        let controller = try liveSession(recorder)
        controller.handle(.loaded(LinkLoadInfo(mode: LinkLoadMode.backup, tier: 2)))
        controller.handle(.loaded(LinkLoadInfo()))
        controller.handle(.loaded(LinkLoadInfo()))
        #expect(recorder.loads == [LinkLoadInfo(mode: LinkLoadMode.backup, tier: 2)])
        #expect(recorder.events == ["load"])
    }

    @Test func passesTheCloseSummaryToOnExitAfterOnLoad() throws {
        let recorder = Recorder()
        let controller = try liveSession(recorder)
        let summary = LinkExitSummary(status: .canceled, outcome: LinkExitOutcome.pending, flow: LinkFlow.deposit, transferId: "tr_1")
        controller.handle(.loaded(LinkLoadInfo()))
        controller.handle(.close(summary))
        #expect(recorder.exits == [summary])
        #expect(recorder.events == ["load", "exit"])
    }

    @Test func reportsNothingAfterExit() throws {
        let recorder = Recorder()
        let controller = try liveSession(recorder)
        controller.handle(.close(LinkExitSummary(status: .success, outcome: LinkExitOutcome.succeeded)))
        controller.handle(.loaded(LinkLoadInfo()))
        controller.handle(.close(LinkExitSummary(status: .canceled)))
        #expect(recorder.loads.isEmpty)
        #expect(recorder.exits == [LinkExitSummary(status: .success, outcome: LinkExitOutcome.succeeded)])
        #expect(recorder.events == ["exit"])
    }

    @Test func reportsNothingAfterError() throws {
        let recorder = Recorder()
        let controller = try liveSession(recorder)
        controller.webViewWebContentProcessDidTerminate(WKWebView())
        controller.handle(.loaded(LinkLoadInfo()))
        controller.handle(.close(LinkExitSummary(status: .success)))
        #expect(recorder.events == ["error"])
    }

    @Test func doesNotReportForValidValuesBeforePresenting() {
        // Creating the session performs no validation and fires no callback;
        // a blank value is only reported when the session is presented.
        var errored = false
        _ = LinkSession(token: " t ", clientId: " c ", onExit: { _ in }, onError: { _ in errored = true })
        #expect(!errored)
    }

    @Test func reportsLoadErrorWhenPresenterCannotPresent() {
        // A presenter that is not in a window can't present; the session must
        // still deliver exactly one outcome rather than silently doing nothing.
        var captured: LinkError?
        let session = LinkSession(token: "t", clientId: "c", onExit: { _ in }, onError: { captured = $0 })
        session.present(from: UIViewController())
        #expect(captured?.code == .loadError)
        #expect(captured?.message == "Link could not be presented.")
    }

    /// A window whose app-level appearance is forced to the opposite of the
    /// device's, like a host using `overrideUserInterfaceStyle`.
    private func overriddenWindow() -> (window: UIWindow, deviceIsDark: Bool) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        let deviceIsDark = window.screen.traitCollection.userInterfaceStyle == .dark
        window.overrideUserInterfaceStyle = deviceIsDark ? .light : .dark
        return (window, deviceIsDark)
    }

    @Test(arguments: [LinkTheme.system, nil])
    func systemThemeWithoutTokenThemeFollowsDeviceNotHostOverride(_ theme: LinkTheme?) throws {
        let (window, deviceIsDark) = overriddenWindow()
        #expect(window.traitCollection.userInterfaceStyle != window.screen.traitCollection.userInterfaceStyle)

        let session = LinkSession(token: "t", clientId: "c", options: LinkOptions(theme: theme), onExit: { _ in }, onError: { _ in })
        let controller = try #require(session.makeController(token: "t", clientId: "c", in: window))

        // A token without a theme: the native UI follows the device, and the URL
        // passes the theme through unchanged.
        #expect(controller.isDark == deviceIsDark)
        #expect(controller.built.href.contains("th=system") == (theme == .system))
        #expect(controller.built.href.contains("th=") == (theme != nil))
    }

    @Test(arguments: [LinkTheme.system, nil], ["LINK_THEME_LIGHT", "LINK_THEME_DARK"])
    func systemThemeTakesNativeThemeFromToken(_ theme: LinkTheme?, _ tokenTheme: String) throws {
        let (window, _) = overriddenWindow()
        let json = #"{"v":1,"c":"code","th":"\#(tokenTheme)"}"#
        let token = Data(json.utf8).base64EncodedString()
        let session = LinkSession(token: token, clientId: "c", options: LinkOptions(theme: theme), onExit: { _ in }, onError: { _ in })
        let controller = try #require(session.makeController(token: token, clientId: "c", in: window))
        #expect(controller.isDark == (tokenTheme == "LINK_THEME_DARK"))
    }

    @Test(arguments: [LinkTheme.light, .dark])
    func explicitThemeWinsOverDevice(_ theme: LinkTheme) throws {
        let (window, _) = overriddenWindow()
        let session = LinkSession(token: "t", clientId: "c", options: LinkOptions(theme: theme), onExit: { _ in }, onError: { _ in })
        let controller = try #require(session.makeController(token: "t", clientId: "c", in: window))
        #expect(controller.isDark == (theme == .dark))
        #expect(controller.built.href.contains("th=\(theme.rawValue)"))
    }
}
#endif
