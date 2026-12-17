# Mesh Link iOS SDK

Open the hosted **Mesh Link** UI full screen in an iOS app.

A thin native wrapper around `link.meshpay.com`: it builds the Link URL, shows it
in a `WKWebView`, speaks the Link bridge, routes wallet and OAuth hand-offs to the
OS, and reports exactly one outcome per session. **WebKit, UIKit and SwiftUI only
— no third-party dependencies.**

Distributed as `MeshLink` via Swift Package Manager.

## Requirements

- iOS 15+
- Swift 6 / Xcode 16+

## Install

Add the package in Xcode (**File ▸ Add Package Dependencies…**) with the repository
URL:

```
https://github.com/FrontFin/ios-sdk
```

or in a `Package.swift`:

```swift
.package(url: "https://github.com/FrontFin/ios-sdk.git", from: "1.1.0")
```

then add `MeshLink` to your target's dependencies.

## Get a session token

Mint a session token on **your backend** from `POST /v2/sessions` (it needs your
client secret, which must never ship in the app), send it to the app, and pass it
to the SDK together with your client ID.

## Usage (UIKit)

```swift
import MeshLink

let session = LinkSession(
    token: sessionToken,
    clientId: clientId,
    options: LinkOptions(environment: .prod, theme: .system, language: "en"),
    onExit: { summary in
        // summary.status is .success or .canceled; summary.outcome says more
        // (see "Exit summary"). Drive your UI only: never credit funds here.
    },
    onError: { error in
        print(error.code) // .loadError / .loadTimeout / .sessionInterrupted
    },
    onLoad: { info in
        // Optional. Link is on screen: info.mode "normal", info.tier 1.
    }
)
session.present(from: viewController)
```

Storing `session` is optional: Link keeps it alive while it is on screen. Keep a
reference only if you want to close it from your app with `session.close()`.

If your app dismisses Link itself, or a screen below it (for example on logout),
the session ends with `onExit` and status `canceled`. A session is presented at
most once; create a new one, with a new token, to open Link again.

## Usage (SwiftUI)

```swift
struct DepositButton: View {
    let token: String
    let clientId: String
    @State private var showLink = false

    var body: some View {
        Button("Deposit") { showLink = true }
            .meshLink(
                isPresented: $showLink,
                token: token,
                clientId: clientId,
                options: LinkOptions(theme: .system),
                onExit: { _ in },
                onError: { _ in },
                onLoad: { _ in } // optional
            )
    }
}
```

Link opens while `isPresented` is `true`; the SDK sets it back to `false` when the
session ends. Exactly one of `onExit` / `onError` fires per session, on the main
actor.

## Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `environment` | `.prod` / `.sbx` / `.dev` | `.prod` | Which Link deployment to open. |
| `language` | `String?` | — | UI language, e.g. `"en"` (Link `lng`). |
| `theme` | `.light` / `.dark` / `.system` | — | `system` uses the Link theme you configured; with none, it follows the device appearance, even if your app forces light or dark (`overrideUserInterfaceStyle`, `.preferredColorScheme`); pass `.light` / `.dark` to match a forced app appearance. |
| `integrationId` | `String?` | — | Pre-select a wallet or exchange. |
| `displayFiatCurrency` | `String?` | — | ISO 4217 code, e.g. `"DKK"`. A hint; Link validates it. |

A blank (empty or whitespace-only) `token` or `clientId` does not throw: when you
call `present`, the session ends at once with `onError` and code `.loadError`
(message `"token is required."` or `"clientId is required."`), and Link is not
shown.

## Exit summary

> **Never credit funds from an SDK callback.** `onExit` tells your UI how the
> session ended. It is not proof of payment. Confirm money movement on your
> backend with Mesh webhooks, or by reading the transfer.

`onExit` gets a `LinkExitSummary`:

| Field | Type | Description |
| --- | --- | --- |
| `status` | `LinkExitStatus` | Always set. Legacy `success` / `canceled`, unchanged. |
| `outcome` | `String?` | How the session ended. See below. |
| `flow` | `String?` | `deposit`, `withdrawal`, `verify` or `read-only` (`LinkFlow`). `nil` if Link closed before the session loaded. |
| `step` | `String?` | The last Link screen, e.g. `"preview.submittingWallet"`. |
| `failureReason` | `String?` | Why it failed or was canceled (`LinkFailureReason`). |
| `transferId` | `String?` | The transfer the session points at, when it has one. |
| `verifyResult` | `LinkVerifyResult?` | Verify flow proof: `address`, `message`, `signedMessageHash` (the wallet's signature), `timeStamp` (when Link saw it verified, epoch ms; `date` as a `Date`), `isVerified` (always `true`). |

`outcome` values (`LinkExitOutcome`):

| Constant | Value | Meaning |
| --- | --- | --- |
| `.succeeded` | `"succeeded"` | Deposit or read-only flow succeeded (also a success before the flow was known). |
| `.withdrawalRequested` | `"withdrawal_requested"` | Withdrawal flow succeeded. |
| `.verified` | `"verified"` | Verify flow succeeded. `verifyResult` is set when Link has a new proof (not for a proof already on file). |
| `.pending` | `"pending"` | **Money may have moved**, but the result is unknown. Read the transfer by `transferId`, or wait for its webhook. Comes with `status` `success` or `canceled`. Never has a `failureReason`. |
| `.canceled` | `"canceled"` | The user closed Link. `failureReason` is `USER_CLOSED`. |
| `.failed` | `"failed"` | An error, an expired session, a region block or an already used link. `failureReason` has Link's code, or is `nil` if Link has none. |

`outcome`, `flow` and `failureReason` are plain strings, not enums: Link can add
values, and an unknown value reaches you unchanged. Compare them with the
constants and keep a fallback:

```swift
switch summary.outcome {
case LinkExitOutcome.succeeded?, LinkExitOutcome.withdrawalRequested?, LinkExitOutcome.verified?:
    showDone()
case LinkExitOutcome.pending?:
    showProcessing() // your backend checks summary.transferId
case LinkExitOutcome.failed?:
    showError(summary.failureReason ?? "unknown")
default:
    showClosed() // canceled, an unknown value, or no outcome
}
```

`LinkFailureReason` has a constant for every code Link sends today, e.g.
`LinkFailureReason.sessionExpired` (`"SESSION_EXPIRED"`) or
`LinkFailureReason.rampKycRequired` (`"RAMP.KYC_REQUIRED"`). The name is the code
in lower camel case.

Every field but `status` is optional. An older Link sends none of them. The
native close button and `session.close()` ask Link to close, and Link's answer
carries the full summary, so read `outcome` there too. If Link does not answer
within 1 s, or your app dismisses Link, the session ends with only
`status: .canceled`. A field Link sends with the wrong type, or empty, is `nil`.

`status`: `success` means the user completed the target action. Anything else,
including a session that ends with no status, is `canceled`. `succeeded`,
`withdrawal_requested` and `verified` come only with `success`, but `pending`
can come with either status: check `outcome` before you treat `success` as done. New statuses can be
added in minor versions, so a `switch` over `summary.status` needs a `default`
branch.

## onLoad

The optional `onLoad` fires once per session, the first time Link reports it has
loaded, and never after `onExit` / `onError`. It gets a `LinkLoadInfo`:

| Field | Type | Values |
| --- | --- | --- |
| `mode` | `String` | `"normal"` or `"backup"` (`LinkLoadMode`). Link sends `normal` today. |
| `tier` | `Int` | `1` or `2`. Link sends `1` today. |

An older Link sends no mode or tier; then `onLoad` gets `normal` / `1`.

## Errors

| `error.code` | Meaning |
| --- | --- |
| `.loadError` | The Link page failed to load, Link could not be presented, or `token` / `clientId` is blank. |
| `.loadTimeout` | The Link page did not finish loading within 15 s. |
| `.sessionInterrupted` | The WebView's content process stopped and the session cannot resume. |

`.loadTimeout` covers loading the Link page itself: it fires only if the page has
not finished loading after 15 s. A page that loads but never starts Link (for
example, its script fails) does not report an error; the native close button
appears instead, and closing it ends the session with `onExit` and status
`canceled`.

New error codes can be added in minor versions, so handle unknown ones:

```swift
switch error.code {
case .loadError, .loadTimeout:
    showRetry()
case .sessionInterrupted:
    showRestart()
default:
    showGenericError(error.code.rawValue)
}
```

## Wallet apps

Wallet deep links and external pages (OAuth, on-ramps) open in the wallet app or
the browser. Configure your app's own deep link / universal link so users can
return to it afterwards.

## SDK version

`MeshLinkSDK.version` is the SDK's version string (e.g. `"1.1.0"`). Include it
when you report an issue.

## Example app

[`Example/`](Example) is a SwiftUI app that wires up `.meshLink(...)`. It uses
[XcodeGen](https://github.com/yonaskolb/XcodeGen) — run `xcodegen generate` in
`Example/` to produce the Xcode project, then open and run it. Paste a client ID
and a session token to launch Link. After Link closes, it shows every `onExit`
field, what the outcome means, and the `onLoad` mode and tier.

## Development

| Command | Does |
| --- | --- |
| `swift build` | Build the package. |
| `swift test` | Run the `Core` unit tests (URL, navigation, bridge, scripts) against the shared vectors. |
| `xcodebuild -scheme MeshLink -destination 'generic/platform=iOS Simulator' build` | Compile the full UIKit/SwiftUI surface. |

The URL and navigation test vectors in [`test-vectors/`](test-vectors) are shared
with the other Mesh mobile SDKs — keep them in sync.

### Versioning

The SDK version lives in both [`VERSION`](VERSION) and
[`Sources/MeshLink/Version.swift`](Sources/MeshLink/Version.swift); CI fails
when they disagree. Bump both with the `bump-version` skill
([`.claude/commands/bump-version.md`](.claude/commands/bump-version.md)). SPM
resolves git tags, so the GitHub Release (tag `X.Y.Z`) is the publication. There is
no release workflow yet: after the version-bump PR merges, push tag `X.Y.Z` on
`main` and create the GitHub Release by hand.

## License

[MIT](LICENSE)
