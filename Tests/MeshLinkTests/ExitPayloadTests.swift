import Foundation
import Testing

@testable import MeshLink

/// The `close` and `loaded` payloads Link sends since FrontFin/link#1293
/// (PRG-3073). Source of truth: Link's `close-contract.ts`.
@Suite("Exit and load payloads")
struct ExitPayloadTests {
    private func close(_ payload: String) -> LinkExitSummary? {
        guard case let .close(summary) = BridgeMessage.parse(#"{"type":"close","payload":\#(payload)}"#) else {
            return nil
        }
        return summary
    }

    private func loaded(_ payload: String) -> LinkLoadInfo? {
        guard case let .loaded(info) = BridgeMessage.parse(#"{"type":"loaded","payload":\#(payload)}"#) else {
            return nil
        }
        return info
    }

    // MARK: - close: new Link

    @Test func readsAFullDepositPayload() {
        let summary = close("""
        {"page":"preview.submittingWallet","status":"success","step":"preview.submittingWallet",
         "outcome":"succeeded","flow":"deposit","transferId":"tr_123"}
        """)
        #expect(summary == LinkExitSummary(
            status: .success,
            outcome: LinkExitOutcome.succeeded,
            flow: LinkFlow.deposit,
            step: "preview.submittingWallet",
            transferId: "tr_123"
        ))
    }

    @Test func readsAVerifyPayloadWithItsProof() {
        let summary = close("""
        {"page":"verify.done","status":"success","step":"verify.done","outcome":"verified","flow":"verify",
         "verifyResult":{"address":"0xabc","message":"Sign this","signedMessageHash":"0xsig",
                         "timeStamp":1765000000123,"isVerified":true}}
        """)
        #expect(summary?.outcome == LinkExitOutcome.verified)
        #expect(summary?.flow == LinkFlow.verify)
        #expect(summary?.verifyResult == LinkVerifyResult(
            address: "0xabc",
            message: "Sign this",
            signedMessageHash: "0xsig",
            timeStamp: 1_765_000_000_123,
            isVerified: true
        ))
        #expect(summary?.verifyResult?.date == Date(timeIntervalSince1970: 1_765_000_000.123))
    }

    @Test func readsVerifiedWithoutAProof() {
        let summary = close(#"{"page":"verify.done","status":"success","outcome":"verified","flow":"verify"}"#)
        #expect(summary?.outcome == LinkExitOutcome.verified)
        #expect(summary?.verifyResult == nil)
    }

    @Test func readsAFailureWithItsReason() {
        let summary = close(#"{"page":"error","status":"canceled","outcome":"failed","flow":"deposit","failureReason":"RAMP.KYC_REQUIRED"}"#)
        #expect(summary?.status == .canceled)
        #expect(summary?.outcome == LinkExitOutcome.failed)
        #expect(summary?.failureReason == LinkFailureReason.rampKycRequired)
    }

    @Test func readsACancelAndPending() {
        let canceled = close(#"{"page":"home","status":"canceled","outcome":"canceled","flow":"withdrawal","failureReason":"USER_CLOSED"}"#)
        #expect(canceled?.outcome == LinkExitOutcome.canceled)
        #expect(canceled?.flow == LinkFlow.withdrawal)
        #expect(canceled?.failureReason == LinkFailureReason.userClosed)

        let pending = close(#"{"page":"x","status":"canceled","outcome":"pending","flow":"deposit","transferId":"tr_9"}"#)
        #expect(pending?.outcome == LinkExitOutcome.pending)
        #expect(pending?.transferId == "tr_9")
        #expect(pending?.failureReason == nil)
    }

    @Test func passesUnknownValuesThrough() {
        let summary = close(#"{"page":"x","status":"done","outcome":"refunded_later","flow":"swap","failureReason":"SOME_NEW_CODE"}"#)
        #expect(summary?.status == .canceled)
        #expect(summary?.outcome == "refunded_later")
        #expect(summary?.flow == "swap")
        #expect(summary?.failureReason == "SOME_NEW_CODE")
    }

    @Test func readsTheBootScreenPayload() {
        // Link's boot error screen sends only `outcome`, plus `failureReason` on a cancel.
        let summary = close(#"{"outcome":"canceled","failureReason":"USER_CLOSED"}"#)
        #expect(summary == LinkExitSummary(status: .canceled, outcome: "canceled", failureReason: "USER_CLOSED"))
    }

    // MARK: - close: old Link

    @Test func readsAnOldPayloadWithTheNewFieldsNil() {
        #expect(close(#"{"page":"done","status":"success"}"#) == LinkExitSummary(status: .success))
        #expect(close(#"{"page":"home","status":"canceled"}"#) == LinkExitSummary(status: .canceled))
    }

    @Test func doesNotFillStepFromPage() {
        #expect(close(#"{"page":"done","status":"success"}"#)?.step == nil)
    }

    // MARK: - close: malformed

    @Test(arguments: [
        #""not an object""#,
        "42",
        "[1,2]",
        "true",
        "{}"
    ])
    func readsANonObjectPayloadAsCanceled(_ payload: String) {
        #expect(close(payload) == LinkExitSummary(status: .canceled))
    }

    @Test func dropsBadlyTypedAndEmptyFields() {
        let summary = close("""
        {"page":7,"status":true,"step":"","outcome":1,"flow":null,"failureReason":["X"],
         "transferId":{"id":"t"},"verifyResult":"0xsig"}
        """)
        #expect(summary == LinkExitSummary(status: .canceled))
    }

    @Test func keepsWellTypedFieldsNextToBadOnes() {
        let summary = close(#"{"status":"success","outcome":"succeeded","flow":3,"transferId":""}"#)
        #expect(summary == LinkExitSummary(status: .success, outcome: "succeeded"))
    }

    @Test(arguments: [
        // missing key
        #"{"address":"a","message":"m","signedMessageHash":"s","timeStamp":1}"#,
        #"{"message":"m","signedMessageHash":"s","timeStamp":1,"isVerified":true}"#,
        // wrong types
        #"{"address":1,"message":"m","signedMessageHash":"s","timeStamp":1,"isVerified":true}"#,
        #"{"address":"a","message":"m","signedMessageHash":"s","timeStamp":"1","isVerified":true}"#,
        #"{"address":"a","message":"m","signedMessageHash":"s","timeStamp":true,"isVerified":true}"#,
        #"{"address":"a","message":"m","signedMessageHash":"s","timeStamp":1,"isVerified":1}"#,
        #"{"address":"a","message":"m","signedMessageHash":"s","timeStamp":1,"isVerified":"true"}"#,
        // not verified
        #"{"address":"a","message":"m","signedMessageHash":"s","timeStamp":1,"isVerified":false}"#
    ])
    func dropsAPartialOrMistypedProofWhole(_ proof: String) {
        let summary = close(#"{"status":"success","outcome":"verified","verifyResult":\#(proof)}"#)
        #expect(summary?.outcome == "verified")
        #expect(summary?.verifyResult == nil)
    }

    @Test func readsAProofFromAnAlreadyParsedDictionary() {
        // WebKit hands the body over as Foundation objects, not JSON text.
        let body: [String: Any] = [
            "type": "close",
            "payload": [
                "status": "success",
                "outcome": "verified",
                "verifyResult": [
                    "address": "a", "message": "m", "signedMessageHash": "s",
                    "timeStamp": NSNumber(value: 5), "isVerified": NSNumber(value: true)
                ] as [String: Any]
            ] as [String: Any]
        ]
        guard case let .close(summary) = BridgeMessage.parse(body) else {
            Issue.record("not a close")
            return
        }
        #expect(summary.verifyResult?.timeStamp == 5)
        #expect(summary.verifyResult?.isVerified == true)
    }

    @Test func dropsANonFiniteTimeStamp() {
        let proof: [String: Any] = [
            "address": "a", "message": "m", "signedMessageHash": "s",
            "timeStamp": Double.infinity, "isVerified": true
        ]
        #expect(BridgeMessage.verifyResult(proof) == nil)
    }

    // MARK: - loaded

    @Test func readsLoadModeAndTier() {
        #expect(loaded(#"{"mode":"normal","tier":1}"#) == LinkLoadInfo(mode: LinkLoadMode.normal, tier: 1))
        #expect(loaded(#"{"mode":"backup","tier":2}"#) == LinkLoadInfo(mode: LinkLoadMode.backup, tier: 2))
    }

    @Test(arguments: [
        "null",
        "{}",
        #""backup""#,
        #"{"mode":"other","tier":3}"#,
        #"{"mode":2,"tier":"2"}"#,
        #"{"mode":"","tier":true}"#
    ])
    func readsAMissingOrUnknownLoadPayloadAsNormalTierOne(_ payload: String) {
        #expect(loaded(payload) == LinkLoadInfo(mode: "normal", tier: 1))
    }

    // MARK: - Constants

    @Test func keepsTheWireValues() {
        #expect([
            LinkExitOutcome.succeeded, LinkExitOutcome.withdrawalRequested, LinkExitOutcome.verified,
            LinkExitOutcome.pending, LinkExitOutcome.canceled, LinkExitOutcome.failed
        ] == ["succeeded", "withdrawal_requested", "verified", "pending", "canceled", "failed"])
        #expect([LinkFlow.deposit, LinkFlow.withdrawal, LinkFlow.verify, LinkFlow.readOnly]
            == ["deposit", "withdrawal", "verify", "read-only"])
        #expect(LinkFailureReason.userClosed == "USER_CLOSED")
        #expect(LinkFailureReason.internal == "INTERNAL")
        #expect(LinkFailureReason.subscriptionNotEnabled == "SUBSCRIPTION.NOT_ENABLED")
    }

    @Test func listsEveryKnownFailureReasonOnce() {
        // USER_CLOSED plus the 199 codes Link can send on `failed`.
        #expect(LinkFailureReason.all.count == 200)
        #expect(Set(LinkFailureReason.all).count == 200)
        // Wire codes are upper case, dot-separated namespaces allowed.
        for code in LinkFailureReason.all {
            #expect(code == code.uppercased(), "\(code)")
        }
    }

    @Test func matchesConstantsInASwitch() {
        func label(_ summary: LinkExitSummary) -> String {
            switch summary.outcome {
            case LinkExitOutcome.succeeded?: "done"
            case LinkExitOutcome.pending?: "processing"
            case nil: "no outcome"
            default: "other"
            }
        }
        #expect(label(LinkExitSummary(status: .success, outcome: "succeeded")) == "done")
        #expect(label(LinkExitSummary(status: .canceled, outcome: "pending")) == "processing")
        #expect(label(LinkExitSummary(status: .canceled, outcome: "new")) == "other")
        #expect(label(LinkExitSummary(status: .canceled)) == "no outcome")
    }
}
