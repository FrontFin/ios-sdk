/// Known values of ``LinkExitSummary/outcome``.
///
/// `outcome` is a plain `String`, not an enum: Link may add values, and an
/// unknown value reaches `onExit` unchanged. Keep a fallback:
///
/// ```swift
/// switch summary.outcome {
/// case LinkExitOutcome.succeeded?, LinkExitOutcome.withdrawalRequested?: showDone()
/// case LinkExitOutcome.pending?: showProcessing(summary.transferId)
/// default: showClosed()
/// }
/// ```
///
/// `succeeded`, `withdrawalRequested` and `verified` come only with status
/// `success`. None of these is proof of payment: confirm money movement
/// server-side.
public enum LinkExitOutcome {
    /// Deposit or read-only flow succeeded, or a success before the flow was
    /// known.
    public static let succeeded = "succeeded"
    /// Withdrawal flow succeeded: the withdrawal was requested.
    public static let withdrawalRequested = "withdrawal_requested"
    /// Verify flow succeeded. ``LinkExitSummary/verifyResult`` may carry the proof.
    public static let verified = "verified"
    /// Money may have moved, but the result is unknown. Read the transfer by
    /// ``LinkExitSummary/transferId``, or wait for its webhook. Comes with
    /// status `success` or `canceled`.
    public static let pending = "pending"
    /// The user closed Link.
    public static let canceled = "canceled"
    /// An error, an expired session, a region block or an already used link.
    /// ``LinkExitSummary/failureReason`` says why when Link knows.
    public static let failed = "failed"
}

/// Known values of ``LinkExitSummary/flow``.
///
/// `flow` is a plain `String`, not an enum: Link may add values, and an unknown
/// value reaches `onExit` unchanged.
public enum LinkFlow {
    public static let deposit = "deposit"
    public static let withdrawal = "withdrawal"
    public static let verify = "verify"
    public static let readOnly = "read-only"
}

/// Known values of ``LinkLoadInfo/mode``.
public enum LinkLoadMode {
    /// The normal Link UI. What Link sends today.
    public static let normal = "normal"
    /// The SDK's backup widget.
    public static let backup = "backup"
}

/// Passed to `onLoad` when Link has loaded.
public struct LinkLoadInfo: Sendable, Equatable {
    /// ``LinkLoadMode/normal`` or ``LinkLoadMode/backup``. Any other value Link
    /// sends, or none, reads as `normal`.
    public let mode: String
    /// `1` or `2`. Any other value Link sends, or none, reads as `1`.
    public let tier: Int

    public init(mode: String = LinkLoadMode.normal, tier: Int = 1) {
        self.mode = mode
        self.tier = tier
    }
}
