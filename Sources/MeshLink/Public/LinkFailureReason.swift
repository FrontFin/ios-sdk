// swiftlint:disable file_length type_body_length
/// Known `failureReason` codes, as sent by Link in `close` (``LinkExitSummary/failureReason``).
///
/// `failureReason` is a plain `String`, not an enum: Link adds codes over time,
/// and an unknown code reaches `onExit` unchanged. Compare against these
/// constants, and keep a fallback for codes you don't know:
///
/// ```swift
/// switch summary.failureReason {
/// case LinkFailureReason.userClosed?: break
/// case LinkFailureReason.sessionExpired?: showRestart()
/// default: showGenericError()
/// }
/// ```
///
/// `userClosed` comes with outcome `canceled`. Every other code comes with
/// outcome `failed`; on `failed`, `failureReason` is missing when Link has no
/// known code. It is never sent on `pending` or a success.
///
/// Each constant's value is the wire code. Names are the code in lower camel
/// case, so `RAMP.KYC_REQUIRED` is ``rampKycRequired``.
public enum LinkFailureReason {
    /// The user closed Link. Comes with outcome `canceled`.
    public static let userClosed = "USER_CLOSED"
    public static let aborted = "ABORTED"
    public static let addressAllowlistPending = "ADDRESS_ALLOWLIST_PENDING"
    public static let addressNotAllowlisted = "ADDRESS_NOT_ALLOWLISTED"
    public static let alreadyExists = "ALREADY_EXISTS"
    public static let assetAccountNotFound = "ASSET_ACCOUNT_NOT_FOUND"
    public static let balanceBelowMinimum = "BALANCE_BELOW_MINIMUM"
    public static let batchReceiptMissing = "BATCH_RECEIPT_MISSING"
    public static let bitcoinAccountMismatch = "BITCOIN_ACCOUNT_MISMATCH"
    public static let bitcoinConversionUnsupported = "BITCOIN_CONVERSION_UNSUPPORTED"
    public static let bitcoinSenderAddressUnsupported = "BITCOIN_SENDER_ADDRESS_UNSUPPORTED"
    public static let bitcoinSenderTaprootUnsupported = "BITCOIN_SENDER_TAPROOT_UNSUPPORTED"
    public static let bitcoinSessionAddressMissing = "BITCOIN_SESSION_ADDRESS_MISSING"
    public static let bitcoinWalletProviderMissing = "BITCOIN_WALLET_PROVIDER_MISSING"
    public static let broadcastFailed = "BROADCAST_FAILED"
    public static let cancelled = "CANCELLED"
    public static let captchaInitFailed = "CAPTCHA_INIT_FAILED"
    public static let captchaLoadFailed = "CAPTCHA_LOAD_FAILED"
    public static let cardholderVerificationRejected = "CARDHOLDER_VERIFICATION_REJECTED"
    public static let cardholderVerificationRequired = "CARDHOLDER_VERIFICATION_REQUIRED"
    public static let connectionErrorCodeAuthorizationCodeInvalid = "CONNECTION_ERROR_CODE_AUTHORIZATION_CODE_INVALID"
    public static let connectionErrorCodeAuthSchemeNotSupported = "CONNECTION_ERROR_CODE_AUTH_SCHEME_NOT_SUPPORTED"
    public static let connectionErrorCodeCredentialsInvalid = "CONNECTION_ERROR_CODE_CREDENTIALS_INVALID"
    public static let connectionErrorCodeCsrfStateMismatch = "CONNECTION_ERROR_CODE_CSRF_STATE_MISMATCH"
    public static let connectionErrorCodeFaceVerificationFailed = "CONNECTION_ERROR_CODE_FACE_VERIFICATION_FAILED"
    public static let connectionErrorCodeFlowExpired = "CONNECTION_ERROR_CODE_FLOW_EXPIRED"
    public static let connectionErrorCodeFlowNotFound = "CONNECTION_ERROR_CODE_FLOW_NOT_FOUND"
    public static let connectionErrorCodeMfaCodeExpired = "CONNECTION_ERROR_CODE_MFA_CODE_EXPIRED"
    public static let connectionErrorCodeMfaCodeInvalid = "CONNECTION_ERROR_CODE_MFA_CODE_INVALID"
    public static let connectionErrorCodeMfaRateLimited = "CONNECTION_ERROR_CODE_MFA_RATE_LIMITED"
    public static let connectionErrorCodePasskeyRequired = "CONNECTION_ERROR_CODE_PASSKEY_REQUIRED"
    public static let connectionErrorCodeProviderRejected = "CONNECTION_ERROR_CODE_PROVIDER_REJECTED"
    public static let connectionErrorCodeProviderUnavailable = "CONNECTION_ERROR_CODE_PROVIDER_UNAVAILABLE"
    public static let connectionErrorCodeWalletAccountsDuplicateNetwork = "CONNECTION_ERROR_CODE_WALLET_ACCOUNTS_DUPLICATE_NETWORK"
    public static let connectionErrorCodeWalletTooManyAccounts = "CONNECTION_ERROR_CODE_WALLET_TOO_MANY_ACCOUNTS"
    public static let conversionAmountAboveRouteMaximum = "CONVERSION_AMOUNT_ABOVE_ROUTE_MAXIMUM"
    public static let conversionAmountBelowRouteMinimum = "CONVERSION_AMOUNT_BELOW_ROUTE_MINIMUM"
    public static let conversionFailed = "CONVERSION_FAILED"
    public static let conversionInsufficientLiquidity = "CONVERSION_INSUFFICIENT_LIQUIDITY"
    public static let conversionNoRouteFound = "CONVERSION_NO_ROUTE_FOUND"
    public static let credentialsInvalid = "CREDENTIALS_INVALID"
    public static let dappChildCanceled = "DAPP_CHILD_CANCELED"
    public static let deadlineExceeded = "DEADLINE_EXCEEDED"
    public static let destinationAddressPending = "DESTINATION_ADDRESS_PENDING"
    public static let exceedsAppLimit = "EXCEEDS_APP_LIMIT"
    public static let exchangeNoConnectionReturned = "EXCHANGE_NO_CONNECTION_RETURNED"
    public static let exchangeUnavailable = "EXCHANGE_UNAVAILABLE"
    public static let executeNoConnectionId = "EXECUTE_NO_CONNECTION_ID"
    public static let extensionNotDetected = "EXTENSION_NOT_DETECTED"
    public static let failedPrecondition = "FAILED_PRECONDITION"
    public static let fiatRequirementsStalled = "FIAT_REQUIREMENTS_STALLED"
    public static let fiatUnsupportedAction = "FIAT_UNSUPPORTED_ACTION"
    public static let flowExpired = "FLOW_EXPIRED"
    public static let fundingBoughtNotDelivered = "FUNDING_BOUGHT_NOT_DELIVERED"
    public static let fundingFailed = "FUNDING_FAILED"
    public static let fundingPlanInvalid = "FUNDING_PLAN_INVALID"
    public static let gasSponsorshipAmountTooLow = "GAS_SPONSORSHIP_AMOUNT_TOO_LOW"
    public static let gasSponsorshipRefused = "GAS_SPONSORSHIP_REFUSED"
    public static let hostedWidgetNoRedirect = "HOSTED_WIDGET_NO_REDIRECT"
    public static let identityEmailAlreadyExists = "IDENTITY_EMAIL_ALREADY_EXISTS"
    public static let insufficientBalance = "INSUFFICIENT_BALANCE"
    public static let insufficientFeeBalance = "INSUFFICIENT_FEE_BALANCE"
    public static let `internal` = "INTERNAL"
    public static let invalidArgument = "INVALID_ARGUMENT"
    public static let kycRequired = "KYC_REQUIRED"
    public static let meshAccountDeletionUnavailable = "MESH_ACCOUNT_DELETION_UNAVAILABLE"
    public static let meshAccountSignInNotAllowed = "MESH_ACCOUNT_SIGN_IN_NOT_ALLOWED"
    public static let mfaCodeInvalid = "MFA_CODE_INVALID"
    public static let networkError = "NETWORK_ERROR"
    public static let notFound = "NOT_FOUND"
    public static let noEligibleBalance = "NO_ELIGIBLE_BALANCE"
    public static let noOnrampDestination = "NO_ONRAMP_DESTINATION"
    public static let oauthAccessDenied = "OAUTH_ACCESS_DENIED"
    public static let oauthAuthorizationAbandoned = "OAUTH_AUTHORIZATION_ABANDONED"
    public static let onrampAmountAboveMaximum = "ONRAMP_AMOUNT_ABOVE_MAXIMUM"
    public static let onrampAmountBelowMinimum = "ONRAMP_AMOUNT_BELOW_MINIMUM"
    public static let onrampAmountNoPaymentRail = "ONRAMP_AMOUNT_NO_PAYMENT_RAIL"
    public static let onrampFiatNotSupported = "ONRAMP_FIAT_NOT_SUPPORTED"
    public static let onrampOrderFailed = "ONRAMP_ORDER_FAILED"
    public static let onrampPairUnavailable = "ONRAMP_PAIR_UNAVAILABLE"
    public static let otpExpired = "OTP_EXPIRED"
    public static let otpInvalid = "OTP_INVALID"
    public static let otpMaxAttemptsExceeded = "OTP_MAX_ATTEMPTS_EXCEEDED"
    public static let outcomeUnconfirmed = "OUTCOME_UNCONFIRMED"
    public static let passkeyNotSupported = "PASSKEY_NOT_SUPPORTED"
    public static let passkeyRequired = "PASSKEY_REQUIRED"
    public static let payerDetailRequired = "PAYER_DETAIL_REQUIRED"
    public static let paymentFailed = "PAYMENT_FAILED"
    public static let paymentLate = "PAYMENT_LATE"
    public static let paymentNotAttributed = "PAYMENT_NOT_ATTRIBUTED"
    public static let paymentOverpaid = "PAYMENT_OVERPAID"
    public static let paymentRejected = "PAYMENT_REJECTED"
    public static let paymentUnderpaid = "PAYMENT_UNDERPAID"
    public static let permissionDenied = "PERMISSION_DENIED"
    public static let quoteExpired = "QUOTE_EXPIRED"
    public static let quoteNoPsbt = "QUOTE_NO_PSBT"
    public static let quoteNoTransactionInstructions = "QUOTE_NO_TRANSACTION_INSTRUCTIONS"
    public static let quotePsbtUnreadable = "QUOTE_PSBT_UNREADABLE"
    public static let rampAlfredpayUnclassifiedError = "RAMP.ALFREDPAY_UNCLASSIFIED_ERROR"
    public static let rampAmountInvalid = "RAMP.AMOUNT_INVALID"
    public static let rampCorridorUnsupported = "RAMP.CORRIDOR_UNSUPPORTED"
    public static let rampDeviceInfoRequired = "RAMP.DEVICE_INFO_REQUIRED"
    public static let rampEmailVerificationFailed = "RAMP.EMAIL_VERIFICATION_FAILED"
    public static let rampFiatAccountExists = "RAMP.FIAT_ACCOUNT_EXISTS"
    public static let rampFiatAccountInvalid = "RAMP.FIAT_ACCOUNT_INVALID"
    public static let rampIdentityIncomplete = "RAMP.IDENTITY_INCOMPLETE"
    public static let rampInsufficientBalance = "RAMP.INSUFFICIENT_BALANCE"
    public static let rampKycEnhancedRequired = "RAMP.KYC_ENHANCED_REQUIRED"
    public static let rampKycPending = "RAMP.KYC_PENDING"
    public static let rampKycRequired = "RAMP.KYC_REQUIRED"
    public static let rampLimitExceeded = "RAMP.LIMIT_EXCEEDED"
    public static let rampPaymentMethodUnsupported = "RAMP.PAYMENT_METHOD_UNSUPPORTED"
    public static let rampPayoutBeneficiaryRequired = "RAMP.PAYOUT_BENEFICIARY_REQUIRED"
    public static let rampProviderUnclassifiedError = "RAMP.PROVIDER_UNCLASSIFIED_ERROR"
    public static let rampQuoteInvalid = "RAMP.QUOTE_INVALID"
    public static let rampTransactionNotFound = "RAMP.TRANSACTION_NOT_FOUND"
    public static let rampTransfiUnclassifiedError = "RAMP.TRANSFI_UNCLASSIFIED_ERROR"
    public static let rampUserBlocked = "RAMP.USER_BLOCKED"
    public static let rampUserIneligible = "RAMP.USER_INELIGIBLE"
    public static let rampUserUnderReview = "RAMP.USER_UNDER_REVIEW"
    public static let rampVendorUnauthorized = "RAMP.VENDOR_UNAUTHORIZED"
    public static let rampVendorUnavailable = "RAMP.VENDOR_UNAVAILABLE"
    public static let rampVendorUserConflict = "RAMP.VENDOR_USER_CONFLICT"
    public static let rampVendorUserNotFound = "RAMP.VENDOR_USER_NOT_FOUND"
    public static let rampVendorUserRejected = "RAMP.VENDOR_USER_REJECTED"
    public static let rampVendorValidationFailed = "RAMP.VENDOR_VALIDATION_FAILED"
    public static let rampWalletAddressInvalid = "RAMP.WALLET_ADDRESS_INVALID"
    public static let rateLimitExceeded = "RATE_LIMIT_EXCEEDED"
    public static let recentSignInRequired = "RECENT_SIGN_IN_REQUIRED"
    public static let reconnectRequired = "RECONNECT_REQUIRED"
    public static let regionBlocked = "REGION_BLOCKED"
    public static let resourceExhausted = "RESOURCE_EXHAUSTED"
    public static let screeningBlocked = "SCREENING_BLOCKED"
    public static let screeningUnavailable = "SCREENING_UNAVAILABLE"
    public static let selfTransferNotAllowed = "SELF_TRANSFER_NOT_ALLOWED"
    public static let senderAddressNotVerified = "SENDER_ADDRESS_NOT_VERIFIED"
    public static let sendAccessDisabled = "SEND_ACCESS_DISABLED"
    public static let sessionClientIdMismatch = "SESSION_CLIENT_ID_MISMATCH"
    public static let sessionExpired = "SESSION_EXPIRED"
    public static let sessionHasNoDestinations = "SESSION_HAS_NO_DESTINATIONS"
    public static let sessionSubClientIdMismatch = "SESSION_SUB_CLIENT_ID_MISMATCH"
    public static let solanaTransactionTooLarge = "SOLANA_TRANSACTION_TOO_LARGE"
    public static let subscriptionAmbiguousDestination = "SUBSCRIPTION.AMBIGUOUS_DESTINATION"
    public static let subscriptionContextUnavailable = "SUBSCRIPTION.CONTEXT_UNAVAILABLE"
    public static let subscriptionInsufficientSolBalance = "SUBSCRIPTION.INSUFFICIENT_SOL_BALANCE"
    public static let subscriptionMissingTokenAccount = "SUBSCRIPTION.MISSING_TOKEN_ACCOUNT"
    public static let subscriptionNotEnabled = "SUBSCRIPTION.NOT_ENABLED"
    public static let subscriptionNoEligibleDestination = "SUBSCRIPTION.NO_ELIGIBLE_DESTINATION"
    public static let subscriptionUnsupportedChargeMode = "SUBSCRIPTION.UNSUPPORTED_CHARGE_MODE"
    public static let subscriptionUnsupportedFiatCurrency = "SUBSCRIPTION.UNSUPPORTED_FIAT_CURRENCY"
    public static let subscriptionUnsupportedPeriod = "SUBSCRIPTION.UNSUPPORTED_PERIOD"
    public static let transactionReverted = "TRANSACTION_REVERTED"
    public static let transferAmountAboveMaximum = "TRANSFER_AMOUNT_ABOVE_MAXIMUM"
    public static let transferStatusCancelled = "TRANSFER_STATUS_CANCELLED"
    public static let transferStatusExpired = "TRANSFER_STATUS_EXPIRED"
    public static let transferStatusFailed = "TRANSFER_STATUS_FAILED"
    public static let transferStatusRefunded = "TRANSFER_STATUS_REFUNDED"
    public static let travelRuleBlocked = "TRAVEL_RULE_BLOCKED"
    public static let travelRuleInfoRequired = "TRAVEL_RULE_INFO_REQUIRED"
    public static let travelRuleUnavailable = "TRAVEL_RULE_UNAVAILABLE"
    public static let travelRuleWalletOwnershipRequired = "TRAVEL_RULE_WALLET_OWNERSHIP_REQUIRED"
    public static let unauthenticated = "UNAUTHENTICATED"
    public static let unavailable = "UNAVAILABLE"
    public static let unknown = "UNKNOWN"
    public static let unsupportedNetwork = "UNSUPPORTED_NETWORK"
    public static let verificationAddressIsDestination = "VERIFICATION_ADDRESS_IS_DESTINATION"
    public static let verificationAddressNotSupported = "VERIFICATION_ADDRESS_NOT_SUPPORTED"
    public static let verificationInsufficientBalance = "VERIFICATION_INSUFFICIENT_BALANCE"
    public static let walletAddressBlocked = "WALLET_ADDRESS_BLOCKED"
    public static let walletAddressMismatch = "WALLET_ADDRESS_MISMATCH"
    public static let walletCannotSignNetwork = "WALLET_CANNOT_SIGN_NETWORK"
    public static let walletConnectionExpired = "WALLET_CONNECTION_EXPIRED"
    public static let walletConnectionRejected = "WALLET_CONNECTION_REJECTED"
    public static let walletConnectFailed = "WALLET_CONNECT_FAILED"
    public static let walletNetworkError = "WALLET_NETWORK_ERROR"
    public static let walletNotAuthorized = "WALLET_NOT_AUTHORIZED"
    public static let walletNoAccountsReturned = "WALLET_NO_ACCOUNTS_RETURNED"
    public static let walletNoAddressReturned = "WALLET_NO_ADDRESS_RETURNED"
    public static let walletNoConnectionId = "WALLET_NO_CONNECTION_ID"
    public static let walletNoDestinationAccounts = "WALLET_NO_DESTINATION_ACCOUNTS"
    public static let walletProofUnsupported = "WALLET_PROOF_UNSUPPORTED"
    public static let walletProviderError = "WALLET_PROVIDER_ERROR"
    public static let walletProviderNotDetected = "WALLET_PROVIDER_NOT_DETECTED"
    public static let walletRelayUnavailable = "WALLET_RELAY_UNAVAILABLE"
    public static let walletRequestPending = "WALLET_REQUEST_PENDING"
    public static let walletRpcError = "WALLET_RPC_ERROR"
    public static let walletSignTimedOut = "WALLET_SIGN_TIMED_OUT"
    public static let walletSimulationFailed = "WALLET_SIMULATION_FAILED"
    public static let walletStatusUnavailable = "WALLET_STATUS_UNAVAILABLE"
    public static let withdrawalsPaused = "WITHDRAWALS_PAUSED"
    public static let withdrawalApprovalExpired = "WITHDRAWAL_APPROVAL_EXPIRED"
    public static let withdrawalApprovalFailed = "WITHDRAWAL_APPROVAL_FAILED"
    public static let withdrawalApprovalNoDepositAddress = "WITHDRAWAL_APPROVAL_NO_DEPOSIT_ADDRESS"
    public static let withdrawalApprovalRejected = "WITHDRAWAL_APPROVAL_REJECTED"
    public static let withdrawalDestinationAddressInvalid = "WITHDRAWAL_DESTINATION_ADDRESS_INVALID"
    public static let withdrawalDestinationPairUnsupported = "WITHDRAWAL_DESTINATION_PAIR_UNSUPPORTED"
    public static let withdrawalDestinationUnsupported = "WITHDRAWAL_DESTINATION_UNSUPPORTED"
    public static let withdrawalFailed = "WITHDRAWAL_FAILED"
    public static let withdrawalHostUnreachable = "WITHDRAWAL_HOST_UNREACHABLE"
    public static let withdrawalRouteTemporarilyUnavailable = "WITHDRAWAL_ROUTE_TEMPORARILY_UNAVAILABLE"

    /// Every known code, `userClosed` first. For tests.
    static let all: [String] = [
        userClosed,
        aborted,
        addressAllowlistPending,
        addressNotAllowlisted,
        alreadyExists,
        assetAccountNotFound,
        balanceBelowMinimum,
        batchReceiptMissing,
        bitcoinAccountMismatch,
        bitcoinConversionUnsupported,
        bitcoinSenderAddressUnsupported,
        bitcoinSenderTaprootUnsupported,
        bitcoinSessionAddressMissing,
        bitcoinWalletProviderMissing,
        broadcastFailed,
        cancelled,
        captchaInitFailed,
        captchaLoadFailed,
        cardholderVerificationRejected,
        cardholderVerificationRequired,
        connectionErrorCodeAuthorizationCodeInvalid,
        connectionErrorCodeAuthSchemeNotSupported,
        connectionErrorCodeCredentialsInvalid,
        connectionErrorCodeCsrfStateMismatch,
        connectionErrorCodeFaceVerificationFailed,
        connectionErrorCodeFlowExpired,
        connectionErrorCodeFlowNotFound,
        connectionErrorCodeMfaCodeExpired,
        connectionErrorCodeMfaCodeInvalid,
        connectionErrorCodeMfaRateLimited,
        connectionErrorCodePasskeyRequired,
        connectionErrorCodeProviderRejected,
        connectionErrorCodeProviderUnavailable,
        connectionErrorCodeWalletAccountsDuplicateNetwork,
        connectionErrorCodeWalletTooManyAccounts,
        conversionAmountAboveRouteMaximum,
        conversionAmountBelowRouteMinimum,
        conversionFailed,
        conversionInsufficientLiquidity,
        conversionNoRouteFound,
        credentialsInvalid,
        dappChildCanceled,
        deadlineExceeded,
        destinationAddressPending,
        exceedsAppLimit,
        exchangeNoConnectionReturned,
        exchangeUnavailable,
        executeNoConnectionId,
        extensionNotDetected,
        failedPrecondition,
        fiatRequirementsStalled,
        fiatUnsupportedAction,
        flowExpired,
        fundingBoughtNotDelivered,
        fundingFailed,
        fundingPlanInvalid,
        gasSponsorshipAmountTooLow,
        gasSponsorshipRefused,
        hostedWidgetNoRedirect,
        identityEmailAlreadyExists,
        insufficientBalance,
        insufficientFeeBalance,
        `internal`,
        invalidArgument,
        kycRequired,
        meshAccountDeletionUnavailable,
        meshAccountSignInNotAllowed,
        mfaCodeInvalid,
        networkError,
        notFound,
        noEligibleBalance,
        noOnrampDestination,
        oauthAccessDenied,
        oauthAuthorizationAbandoned,
        onrampAmountAboveMaximum,
        onrampAmountBelowMinimum,
        onrampAmountNoPaymentRail,
        onrampFiatNotSupported,
        onrampOrderFailed,
        onrampPairUnavailable,
        otpExpired,
        otpInvalid,
        otpMaxAttemptsExceeded,
        outcomeUnconfirmed,
        passkeyNotSupported,
        passkeyRequired,
        payerDetailRequired,
        paymentFailed,
        paymentLate,
        paymentNotAttributed,
        paymentOverpaid,
        paymentRejected,
        paymentUnderpaid,
        permissionDenied,
        quoteExpired,
        quoteNoPsbt,
        quoteNoTransactionInstructions,
        quotePsbtUnreadable,
        rampAlfredpayUnclassifiedError,
        rampAmountInvalid,
        rampCorridorUnsupported,
        rampDeviceInfoRequired,
        rampEmailVerificationFailed,
        rampFiatAccountExists,
        rampFiatAccountInvalid,
        rampIdentityIncomplete,
        rampInsufficientBalance,
        rampKycEnhancedRequired,
        rampKycPending,
        rampKycRequired,
        rampLimitExceeded,
        rampPaymentMethodUnsupported,
        rampPayoutBeneficiaryRequired,
        rampProviderUnclassifiedError,
        rampQuoteInvalid,
        rampTransactionNotFound,
        rampTransfiUnclassifiedError,
        rampUserBlocked,
        rampUserIneligible,
        rampUserUnderReview,
        rampVendorUnauthorized,
        rampVendorUnavailable,
        rampVendorUserConflict,
        rampVendorUserNotFound,
        rampVendorUserRejected,
        rampVendorValidationFailed,
        rampWalletAddressInvalid,
        rateLimitExceeded,
        recentSignInRequired,
        reconnectRequired,
        regionBlocked,
        resourceExhausted,
        screeningBlocked,
        screeningUnavailable,
        selfTransferNotAllowed,
        senderAddressNotVerified,
        sendAccessDisabled,
        sessionClientIdMismatch,
        sessionExpired,
        sessionHasNoDestinations,
        sessionSubClientIdMismatch,
        solanaTransactionTooLarge,
        subscriptionAmbiguousDestination,
        subscriptionContextUnavailable,
        subscriptionInsufficientSolBalance,
        subscriptionMissingTokenAccount,
        subscriptionNotEnabled,
        subscriptionNoEligibleDestination,
        subscriptionUnsupportedChargeMode,
        subscriptionUnsupportedFiatCurrency,
        subscriptionUnsupportedPeriod,
        transactionReverted,
        transferAmountAboveMaximum,
        transferStatusCancelled,
        transferStatusExpired,
        transferStatusFailed,
        transferStatusRefunded,
        travelRuleBlocked,
        travelRuleInfoRequired,
        travelRuleUnavailable,
        travelRuleWalletOwnershipRequired,
        unauthenticated,
        unavailable,
        unknown,
        unsupportedNetwork,
        verificationAddressIsDestination,
        verificationAddressNotSupported,
        verificationInsufficientBalance,
        walletAddressBlocked,
        walletAddressMismatch,
        walletCannotSignNetwork,
        walletConnectionExpired,
        walletConnectionRejected,
        walletConnectFailed,
        walletNetworkError,
        walletNotAuthorized,
        walletNoAccountsReturned,
        walletNoAddressReturned,
        walletNoConnectionId,
        walletNoDestinationAccounts,
        walletProofUnsupported,
        walletProviderError,
        walletProviderNotDetected,
        walletRelayUnavailable,
        walletRequestPending,
        walletRpcError,
        walletSignTimedOut,
        walletSimulationFailed,
        walletStatusUnavailable,
        withdrawalsPaused,
        withdrawalApprovalExpired,
        withdrawalApprovalFailed,
        withdrawalApprovalNoDepositAddress,
        withdrawalApprovalRejected,
        withdrawalDestinationAddressInvalid,
        withdrawalDestinationPairUnsupported,
        withdrawalDestinationUnsupported,
        withdrawalFailed,
        withdrawalHostUnreachable,
        withdrawalRouteTemporarilyUnavailable
    ]
}
// swiftlint:enable file_length type_body_length
