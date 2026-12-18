import Foundation

/// How a Link session ended, as reported by Link.
///
/// - `success` — the user completed the target action (submitted the deposit or
///   transfer, finished a verify-only or connect-only flow, confirmed a
///   withdrawal, created a fiat ramp transfer).
/// - `canceled` — anything else: the user dropped out, the last attempt failed,
///   or the session ended without Link reporting a status.
///
/// Use it to drive your UI, never as proof of payment — confirm the outcome
/// server-side.
///
/// An open set: new statuses can be added in minor versions, so a `switch` over
/// a status needs a `default` branch. Today the SDK reports only `success` and
/// `canceled`; any other status Link sends is reported as `canceled`.
public struct LinkExitStatus: RawRepresentable, Hashable, Sendable, CustomStringConvertible {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public var description: String {
        rawValue
    }

    /// The user completed the target action.
    public static let success = LinkExitStatus(rawValue: "success")
    /// Anything else, including a session that ended without a status.
    public static let canceled = LinkExitStatus(rawValue: "canceled")
}

/// Passed to `onExit` when the session ends normally.
///
/// `status` is always set. Every other field is optional: an older Link, Link's
/// boot error screen and the OAuth callback send fewer of them, or none. The
/// native close button and ``LinkSession/close()`` ask Link to close, and Link's
/// answer carries the full summary. Only when Link doesn't answer within one
/// second, or the host dismisses Link, does the SDK end the session itself, with
/// `status` `canceled` and nothing else. A field Link sent with the wrong type, or
/// as an empty string, is left `nil`.
///
/// `outcome`, `flow` and `failureReason` are plain strings, not enums: Link may
/// add values, and an unknown value reaches you unchanged. Compare `outcome` and
/// `flow` with ``LinkExitOutcome`` and ``LinkFlow``, and keep a fallback for
/// values you don't know.
///
/// **Never credit funds from this callback.** Use it to drive your UI; confirm
/// money movement server-side, with Mesh webhooks or by reading the transfer.
public struct LinkExitSummary: Sendable, Equatable {
    /// Legacy `success` / `canceled`. Unchanged; see ``outcome`` for more detail.
    /// Outcome `pending` comes with either status, so check ``outcome`` before
    /// you treat `success` as done.
    public let status: LinkExitStatus
    /// How the session ended, e.g. ``LinkExitOutcome/succeeded`` or
    /// ``LinkExitOutcome/pending``. `nil` when Link didn't say.
    public let outcome: String?
    /// The session's flow, e.g. ``LinkFlow/deposit``. `nil` when Link closed
    /// before the session's options loaded, or didn't say.
    public let flow: String?
    /// The last Link screen the user saw, e.g. `"preview.submittingWallet"`.
    public let step: String?
    /// Why the session failed or was canceled: `"USER_CLOSED"` on outcome
    /// `canceled`, or Link's error code on `failed`, e.g. `"SESSION_EXPIRED"`
    /// (missing when Link has no known code). Never on `pending` or a success.
    /// Link adds codes over time, so treat an unknown one as a generic failure.
    public let failureReason: String?
    /// The transfer this session points at, when it has one. On `pending`, only
    /// when this is the transfer whose result is unknown: read it by this ID, or
    /// wait for its webhook.
    public let transferId: String?
    /// The signed proof from a verify flow. Only on outcome `verified`, and not
    /// always: a proof already on file has no message or signature.
    public let verifyResult: LinkVerifyResult?

    public init(
        status: LinkExitStatus,
        outcome: String? = nil,
        flow: String? = nil,
        step: String? = nil,
        failureReason: String? = nil,
        transferId: String? = nil,
        verifyResult: LinkVerifyResult? = nil
    ) {
        self.status = status
        self.outcome = outcome
        self.flow = flow
        self.step = step
        self.failureReason = failureReason
        self.transferId = transferId
        self.verifyResult = verifyResult
    }
}

/// The wallet's signed proof of address ownership, from a verify flow.
public struct LinkVerifyResult: Sendable, Equatable {
    /// The verified wallet address.
    public let address: String
    /// The message the wallet signed.
    public let message: String
    /// The wallet's signature over ``message``.
    public let signedMessageHash: String
    /// When Link saw the proof verified, in milliseconds since 1970 (Unix epoch).
    public let timeStamp: Double
    /// Always `true`: Link only sends a proof that verified.
    public let isVerified: Bool

    public init(address: String, message: String, signedMessageHash: String, timeStamp: Double, isVerified: Bool) {
        self.address = address
        self.message = message
        self.signedMessageHash = signedMessageHash
        self.timeStamp = timeStamp
        self.isVerified = isVerified
    }

    /// ``timeStamp`` as a `Date`.
    public var date: Date {
        Date(timeIntervalSince1970: timeStamp / 1000)
    }
}

/// Why Link could not be shown or could not continue.
///
/// An open set: new codes can be added in minor versions, so a `switch` over a
/// code needs a `default` branch. `rawValue` is the wire string shared with the
/// other Mesh SDKs (e.g. `"load-error"`).
public struct LinkErrorCode: RawRepresentable, Hashable, Sendable, CustomStringConvertible {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public var description: String {
        rawValue
    }

    /// The Link page failed to load (a network failure or an HTTP error on the
    /// page itself).
    public static let loadError = LinkErrorCode(rawValue: "load-error")
    /// The Link page did not finish loading within 15 s. A page that loads but
    /// never posts `loaded` is not covered.
    public static let loadTimeout = LinkErrorCode(rawValue: "load-timeout")
    /// The WebView's content process died mid-session and the session cannot
    /// resume.
    public static let sessionInterrupted = LinkErrorCode(rawValue: "session-interrupted")
}

/// Reported via `onError` when Link can't be shown or can't continue.
///
/// `message` is for developers only: it never contains the token, the Link URL
/// or a stack trace.
public struct LinkError: Error, Sendable, Equatable {
    public let code: LinkErrorCode
    public let message: String

    public init(code: LinkErrorCode, message: String) {
        self.code = code
        self.message = message
    }
}
