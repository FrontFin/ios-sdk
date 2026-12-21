import Foundation

/// A message from Link that the SDK acts on.
///
/// Link also posts `transferFinished`, `withdrawalRequested` and
/// `brokerageAccountAccessToken`; those are parsed-and-dropped, because their
/// payloads carry user data and broker credentials that the SDK must never
/// surface, log or store.
enum BridgeMessage: Equatable {
    case close(LinkExitSummary)
    case loaded(LinkLoadInfo)

    /// Parse a message posted by Link. On iOS the body arrives as a dictionary;
    /// a string (JSON) is accepted too. Anything that is not a known message —
    /// invalid JSON, a non-object, a missing `type`, or a dropped message type —
    /// yields `nil` and never throws.
    static func parse(_ body: Any?) -> BridgeMessage? {
        let object: [String: Any]?
        if let string = body as? String {
            guard
                let data = string.data(using: .utf8),
                let json = try? JSONSerialization.jsonObject(with: data),
                let dictionary = json as? [String: Any]
            else {
                return nil
            }
            object = dictionary
        } else if let dictionary = body as? [String: Any] {
            object = dictionary
        } else {
            object = nil
        }

        guard let message = object, let type = message["type"] as? String else {
            return nil
        }

        switch type {
        case "close":
            return .close(exitSummary(message["payload"]))
        case "loaded":
            return .loaded(loadInfo(message["payload"]))
        default:
            return nil
        }
    }

    /// Reads a `close` payload. Older Link builds send no payload, or only
    /// `page` and `status`. Only an explicit `success` counts, so `success` is
    /// never reported unless Link says so. A field of the wrong type, or an empty
    /// string, is dropped; an unknown value of a known field passes through.
    static func exitSummary(_ payload: Any?) -> LinkExitSummary {
        let payload = payload as? [String: Any] ?? [:]
        return LinkExitSummary(
            status: string(payload["status"]) == "success" ? .success : .canceled,
            outcome: string(payload["outcome"]),
            flow: string(payload["flow"]),
            step: string(payload["step"]),
            failureReason: string(payload["failureReason"]),
            transferId: string(payload["transferId"]),
            verifyResult: verifyResult(payload["verifyResult"])
        )
    }

    /// Kept only when all five keys are well typed: three strings, a finite
    /// number and `isVerified == true`. Anything else drops it whole.
    static func verifyResult(_ value: Any?) -> LinkVerifyResult? {
        guard
            let object = value as? [String: Any],
            let address = object["address"] as? String,
            let message = object["message"] as? String,
            let signedMessageHash = object["signedMessageHash"] as? String,
            let timeStamp = number(object["timeStamp"]),
            boolean(object["isVerified"]) == true
        else {
            return nil
        }
        return LinkVerifyResult(
            address: address,
            message: message,
            signedMessageHash: signedMessageHash,
            timeStamp: timeStamp,
            isVerified: true
        )
    }

    /// Reads a `loaded` payload. Older Link sends none. A mode other than
    /// `backup` reads as `normal`, a tier other than `2` as `1`.
    static func loadInfo(_ payload: Any?) -> LinkLoadInfo {
        let payload = payload as? [String: Any] ?? [:]
        let mode = string(payload["mode"]) == LinkLoadMode.backup ? LinkLoadMode.backup : LinkLoadMode.normal
        let tier = number(payload["tier"]) == 2 ? 2 : 1
        return LinkLoadInfo(mode: mode, tier: tier)
    }

    /// A non-empty string, else nil.
    private static func string(_ value: Any?) -> String? {
        guard let string = value as? String, !string.isEmpty else {
            return nil
        }
        return string
    }

    /// A finite number that is not a boolean, else nil. WebKit and
    /// `JSONSerialization` both hand numbers and booleans over as `NSNumber`.
    private static func number(_ value: Any?) -> Double? {
        guard let number = value as? NSNumber, !isBoolean(number) else {
            return nil
        }
        let double = number.doubleValue
        return double.isFinite ? double : nil
    }

    /// A boolean, else nil (a number `1` is not `true`).
    private static func boolean(_ value: Any?) -> Bool? {
        guard let number = value as? NSNumber, isBoolean(number) else {
            return nil
        }
        return number.boolValue
    }

    private static func isBoolean(_ number: NSNumber) -> Bool {
        CFGetTypeID(number) == CFBooleanGetTypeID()
    }
}
