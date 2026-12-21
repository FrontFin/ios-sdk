# Changelog

All notable changes to the Mesh Link iOS SDK are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
This project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 1.1.1

### Fixed
- If a page inside Link stops responding, the close button shows again.

## 1.1.0

### Added
- `onExit` now tells you more about how the session ended. `LinkExitSummary` has new optional fields: `outcome`, `flow`, `step`, `failureReason`, `transferId` and `verifyResult`. They are `nil` with an older Link.
- `outcome`, `flow` and `failureReason` are plain strings, so new values from Link never break your app. Compare `outcome` and `flow` with the new `LinkExitOutcome` and `LinkFlow` constants.
- Optional `onLoad` callback on `LinkSession` and `.meshLink(...)`, with Link's `mode` and `tier` (`LinkLoadInfo`). It fires once per session.
- README: never credit funds from an SDK callback; use webhooks.

## 1.0.3

### Fixed
- If Link reloads and the new page is slow or does not start, the close button shows again, so the user can always leave.

## 1.0.2

### Security
- Only Link's own page can open other apps, the browser or new windows. Embedded frames can no longer do this.
- Embedded frames can no longer replace the Link page with another page or Link session.
- `about:` pages no longer load in place of Link.

## 1.0.1

### Fixed
- `theme: .system` now shows your configured Link theme instead of the device's.
- The native UI around Link now matches Link's theme.

## 1.0.0

### Changed
- First stable release. The public API (`LinkSession`, the `.meshLink(...)` view modifier, `LinkOptions` and the exported types) now follows Semantic Versioning: breaking changes ship only in a new major version.
- `LinkErrorCode` and `LinkExitStatus` may gain new values in minor releases. Handle unknown values, for example with a `default` branch.
- `onExit` and `onError` are now typed `@MainActor`, matching the main-actor delivery the SDK already guaranteed.

### Added
- `MeshLinkSDK.version`, the SDK version string.

### Fixed
- `theme: .system` follows the device appearance even when the host app forces light or dark.

## 0.1.0

### Added
- `LinkSession` that opens the hosted Mesh Link UI full screen in a `WKWebView`, with `onExit(LinkExitSummary)` and `onError(LinkError)` callbacks and exactly one outcome per session
- SwiftUI `.meshLink(isPresented:token:clientId:options:onExit:onError:)` view modifier
- `LinkOptions` for environment, language, theme, pre-selected integration and display fiat currency
- Host-initiated close through `LinkSession.close()`, reporting the status Link returns
- Navigation policy that opens wallet deep links and external pages (OAuth, on-ramps) in the wallet app or browser and blocks unsafe schemes
- Privacy manifest (`PrivacyInfo.xcprivacy`): no tracking, no required-reason APIs
