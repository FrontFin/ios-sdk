# MeshLinkExample

A SwiftUI app that wires up the SDK's `.meshLink(...)` modifier against the
local `MeshLink` package.

The Xcode project is generated from [`project.yml`](project.yml) with
[XcodeGen](https://github.com/yonaskolb/XcodeGen) (so no `.xcodeproj` is committed):

```bash
brew install xcodegen   # once
cd Example
xcodegen generate
open MeshLinkExample.xcodeproj
```

To run on a device, set your Apple team in an untracked `Config/Local.xcconfig`
(simulator builds need no signing):

```bash
cp Config/Local.xcconfig.example Config/Local.xcconfig   # then set DEVELOPMENT_TEAM
```

Run it on a simulator or device, paste a **client ID** and a **session token**
(mint the token on your backend — the client secret must never be in the app),
pick an environment, and tap **Open Link**.

## Open Link from a deep link

The app handles `mfs-ios://link?token=<link token>`, the link
[mesh-link-token-cli](https://github.com/FrontFin/mesh-link-token-cli) sends for
`--app mfs-ios`. The link token is the Link URL, base64-encoded
(`https://link.<env>.meshpay.com/?token=…&clientId=…`): the app reads the session
token, client ID and environment from it, fills the form and opens Link. A link
that arrives while Link is open opens when that session ends. Other links, and
tokens on a host other than a Mesh Link host, are ignored.

```bash
mesh-token --env sandbox --app mfs-ios --device booted
xcrun simctl openurl booted 'mfs-ios://link?token=<url-encoded link token>'
```
