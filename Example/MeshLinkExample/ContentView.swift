import MeshLink
import SwiftUI

/// A minimal tester for Mesh Link: paste a client ID and a session token
/// (minted on your backend — never ship the client secret in an app), optionally
/// pick a language and environment, and open Link. A `mfs-ios://link?token=…`
/// test link (mesh-link-token-cli, `--app mfs-ios`) fills the form and opens Link.
struct ContentView: View {
    @State private var clientId = ""
    @State private var token = ""
    @State private var language = ""
    @State private var displayFiatCurrency = ""
    @State private var integrationId = ""
    @State private var environment: LinkEnvironment = .prod
    @State private var theme: LinkTheme?

    @State private var showLink = false
    @State private var lastResult: String?
    @State private var lastLoad: String?
    /// A test link arrived while Link was open: open it once that session ends.
    @State private var reopenAfterExit = false

    var body: some View {
        NavigationView {
            Form {
                Section("Credentials") {
                    ClearableField(title: "Client ID", text: $clientId)
                    ClearableField(title: "Session token", text: $token)
                }

                Section("Options") {
                    Picker("Environment", selection: $environment) {
                        Text("Sandbox").tag(LinkEnvironment.sbx)
                        Text("Production").tag(LinkEnvironment.prod)
                        Text("Dev").tag(LinkEnvironment.dev)
                    }
                    Picker("Theme", selection: $theme) {
                        Text("Not set").tag(LinkTheme?.none)
                        Text("System").tag(LinkTheme?.some(.system))
                        Text("Light").tag(LinkTheme?.some(.light))
                        Text("Dark").tag(LinkTheme?.some(.dark))
                    }
                    ClearableField(title: "Language (e.g. en, es)", text: $language)
                    ClearableField(title: "Display fiat currency (e.g. USD, DKK)", text: $displayFiatCurrency)
                    ClearableField(title: "Integration ID (e.g. metamask)", text: $integrationId)
                }

                Section("Result") {
                    if let lastLoad {
                        Text(lastLoad).font(.footnote).foregroundStyle(.secondary)
                    }
                    Text(lastResult ?? "No result yet").font(.footnote).foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }

                Section {
                    Button {
                        lastLoad = nil
                        showLink = true
                    } label: {
                        Text("Open Link")
                            .fontWeight(.semibold)
                            .foregroundColor(.meshYellow)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .navigationTitle("Mesh Link iOS")
            .navigationBarTitleDisplayMode(.inline)
            .meshLink(
                isPresented: $showLink,
                token: token,
                clientId: clientId,
                options: LinkOptions(
                    environment: environment,
                    language: language.isEmpty ? nil : language,
                    theme: theme,
                    integrationId: integrationId.isEmpty ? nil : integrationId,
                    displayFiatCurrency: displayFiatCurrency.isEmpty ? nil : displayFiatCurrency
                ),
                onExit: { summary in
                    lastResult = describe(summary)
                    reopenIfPending()
                },
                onError: { error in
                    lastResult = "Error: \(error.code.rawValue) — \(error.message)"
                    reopenIfPending()
                },
                onLoad: { info in
                    lastLoad = "Loaded: mode \(info.mode), tier \(info.tier)"
                }
            )
        }
        // Single-column stack on every device (iOS 15's NavigationView otherwise
        // shows a split layout on iPad).
        .navigationViewStyle(.stack)
        .onOpenURL(perform: open)
    }

    /// Fills the form from a test link and opens Link. While a session is on
    /// screen the new one waits until that session ends: `.meshLink` cannot close
    /// Link while Link covers its view. Any other URL (a wallet or exchange
    /// returning the user) only brings the app back; an open session resumes.
    private func open(_ url: URL) {
        guard let link = IncomingLink(url: url) else {
            return
        }
        clientId = link.clientId
        token = link.token
        environment = link.environment
        lastLoad = nil
        if showLink {
            reopenAfterExit = true
        } else {
            showLink = true
        }
    }

    private func reopenIfPending() {
        guard reopenAfterExit else {
            return
        }
        reopenAfterExit = false
        presentWhenDismissed()
    }

    /// Opens Link once the closed session has finished dismissing: UIKit drops a
    /// presentation made mid-transition. Gives up after about two seconds.
    private func presentWhenDismissed(attempts: Int = 20) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let root = UIApplication.shared.connectedScenes
                .compactMap { ($0 as? UIWindowScene)?.keyWindow?.rootViewController }
                .first
            if root?.presentedViewController == nil || attempts <= 0 {
                showLink = true
            } else {
                presentWhenDismissed(attempts: attempts - 1)
            }
        }
    }
}

/// Every field `onExit` got, under a line saying what the outcome means. For a
/// demo only: never credit funds from an SDK callback, use Mesh webhooks.
private func describe(_ summary: LinkExitSummary) -> String {
    let meaning = switch summary.outcome {
    case LinkExitOutcome.succeeded?: "Succeeded (deposit or read-only)"
    case LinkExitOutcome.withdrawalRequested?: "Withdrawal requested"
    case LinkExitOutcome.verified?: "Verified"
    case LinkExitOutcome.pending?: "Pending: money may have moved, check the transfer"
    case LinkExitOutcome.canceled?: "Canceled by the user"
    case LinkExitOutcome.failed?: "Failed"
    case let other?: "Unknown outcome \"\(other)\""
    case nil: "No outcome (older Link, or Link did not answer the close)"
    }
    var lines = ["Exit: \(meaning)", "status: \(summary.status.rawValue)"]
    let fields: [(String, String?)] = [
        ("outcome", summary.outcome),
        ("flow", summary.flow),
        ("step", summary.step),
        ("failureReason", summary.failureReason),
        ("transferId", summary.transferId)
    ]
    for (name, value) in fields {
        if let value {
            lines.append("\(name): \(value)")
        }
    }
    if let proof = summary.verifyResult {
        lines.append("verifyResult.address: \(proof.address)")
        lines.append("verifyResult.message: \(proof.message)")
        lines.append("verifyResult.signedMessageHash: \(proof.signedMessageHash)")
        lines.append("verifyResult.timeStamp: \(proof.timeStamp.formatted(.number.grouping(.never))) (\(proof.date.formatted()))")
        lines.append("verifyResult.isVerified: \(proof.isVerified)")
    }
    return lines.joined(separator: "\n")
}

extension Color {
    /// Mesh brand ("wordmark") yellow — `#F9FF4D`.
    static let meshYellow = Color(red: 0xF9 / 255, green: 0xFF / 255, blue: 0x4D / 255)
}

/// A text field with a trailing "✕" button that clears it while it has content.
private struct ClearableField: View {
    let title: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        HStack {
            TextField(title, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(keyboardType)
                .tint(.meshYellow)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(.meshYellow.opacity(0.7))
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Clear \(title)")
            }
        }
    }
}

#Preview {
    ContentView()
}
