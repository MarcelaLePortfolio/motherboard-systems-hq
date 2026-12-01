import Foundation
import CryptoKit

@main
struct EllisSyntheticTrustedVerifierTests {
    static var passed = 0

    static func expect(
        _ condition: @autoclosure () -> Bool,
        _ name: String
    ) {
        guard condition() else {
            fatalError("FAIL: \(name)")
        }
        passed += 1
        print("PASS: \(name)")
    }

    static func rejects(
        _ expected: EllisSyntheticVerifierError,
        _ name: String,
        _ operation: () throws -> Void
    ) {
        do {
            try operation()
            fatalError("FAIL: \(name) unexpectedly succeeded")
        } catch let error as EllisSyntheticVerifierError {
            expect(error == expected, name)
        } catch {
            fatalError("FAIL: \(name): \(error)")
        }
    }

    static func main() throws {
        let key = P256.Signing.PrivateKey()
        let otherKey = P256.Signing.PrivateKey()

        let verifier = EllisSyntheticVerifier(
            verifierID: "synthetic-verifier-A",
            signingKey: key
        )

        let context = EllisSyntheticAuthorizationContext(
            installationID: "isolated-installation-A",
            authorizationID: "authorization-A",
            operationID: "owner-bootstrap-A",
            accountID: "synthetic-account-A",
            challenge: "synthetic-challenge-A"
        )

        let anchor = EllisSyntheticTrustAnchor(
            verifierID: "synthetic-verifier-A",
            publicKey: key.publicKey
        )

        func evidence(
            password: Bool = true,
            touchID: Bool = true,
            context: EllisSyntheticAuthorizationContext? = nil,
            issuedAt: Int64 = 100,
            expiresAt: Int64 = 200
        ) throws -> EllisSyntheticSignedEvidence {
            try verifier.issueSyntheticEvidence(
                context: context ?? contextDefault,
                issuedAt: issuedAt,
                expiresAt: expiresAt,
                passwordVerified: password,
                touchIDVerified: touchID
            )
        }

        // Explicit alias avoids any ambiguity between the
        // closure parameter and the expected context.
        let contextDefault = context

        let valid = try evidence()
        let consumer = EllisSyntheticEvidenceConsumer(anchor: anchor)

        try consumer.verifyAndConsume(
            valid,
            expected: context,
            now: 150
        )
        expect(true, "valid synthetic evidence accepted")

        rejects(.replayedChallenge, "replay rejected") {
            try consumer.verifyAndConsume(
                valid,
                expected: context,
                now: 150
            )
        }

        rejects(.missingTrustAnchor, "missing anchor rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: nil)
                .verifyAndConsume(valid, expected: context, now: 150)
        }

        let wrongAnchor = EllisSyntheticTrustAnchor(
            verifierID: "synthetic-verifier-A",
            publicKey: otherKey.publicKey
        )

        rejects(.invalidSignature, "untrusted signing key rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: wrongAnchor)
                .verifyAndConsume(valid, expected: context, now: 150)
        }

        let wrongIdentity = EllisSyntheticTrustAnchor(
            verifierID: "synthetic-verifier-B",
            publicKey: key.publicKey
        )

        rejects(.verifierMismatch, "verifier identity mismatch rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: wrongIdentity)
                .verifyAndConsume(valid, expected: context, now: 150)
        }

        func changed(
            installation: String? = nil,
            authorization: String? = nil,
            operation: String? = nil,
            account: String? = nil,
            challenge: String? = nil
        ) -> EllisSyntheticAuthorizationContext {
            EllisSyntheticAuthorizationContext(
                installationID: installation ?? context.installationID,
                authorizationID: authorization ?? context.authorizationID,
                operationID: operation ?? context.operationID,
                accountID: account ?? context.accountID,
                challenge: challenge ?? context.challenge
            )
        }

        let mismatches: [(String, EllisSyntheticAuthorizationContext)] = [
            ("installation mismatch rejected",
             changed(installation: "installation-B")),
            ("authorization mismatch rejected",
             changed(authorization: "authorization-B")),
            ("operation mismatch rejected",
             changed(operation: "operation-B")),
            ("account mismatch rejected",
             changed(account: "account-B")),
            ("challenge mismatch rejected",
             changed(challenge: "challenge-B"))
        ]

        for (name, unexpected) in mismatches {
            rejects(.contextMismatch, name) {
                try EllisSyntheticEvidenceConsumer(anchor: anchor)
                    .verifyAndConsume(
                        valid,
                        expected: unexpected,
                        now: 150
                    )
            }
        }

        rejects(.invalidFactors, "missing password factor rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: anchor)
                .verifyAndConsume(
                    try evidence(password: false),
                    expected: context,
                    now: 150
                )
        }

        rejects(.invalidFactors, "missing Touch ID factor rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: anchor)
                .verifyAndConsume(
                    try evidence(touchID: false),
                    expected: context,
                    now: 150
                )
        }

        rejects(.expiredEvidence, "expired evidence rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: anchor)
                .verifyAndConsume(valid, expected: context, now: 200)
        }

        rejects(.expiredEvidence, "future evidence rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: anchor)
                .verifyAndConsume(valid, expected: context, now: 99)
        }

        let tamperedPayload = EllisSyntheticEvidencePayload(
            version: valid.payload.version,
            verifierID: valid.payload.verifierID,
            context: changed(operation: "tampered-operation"),
            passwordVerified: true,
            touchIDVerified: true,
            issuedAt: valid.payload.issuedAt,
            expiresAt: valid.payload.expiresAt
        )

        let tampered = EllisSyntheticSignedEvidence(
            payload: tamperedPayload,
            signature: valid.signature
        )

        rejects(.invalidSignature, "modified signed payload rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: anchor)
                .verifyAndConsume(
                    tampered,
                    expected: tamperedPayload.context,
                    now: 150
                )
        }

        let forgedVerifier = EllisSyntheticVerifier(
            verifierID: "synthetic-verifier-A",
            signingKey: otherKey
        )

        let forged = try forgedVerifier.issueSyntheticEvidence(
            context: context,
            issuedAt: 100,
            expiresAt: 200,
            passwordVerified: true,
            touchIDVerified: true
        )

        rejects(.invalidSignature, "self-asserted verifier rejected") {
            try EllisSyntheticEvidenceConsumer(anchor: anchor)
                .verifyAndConsume(forged, expected: context, now: 150)
        }

        print("ALL \(passed) SYNTHETIC VERIFIER ASSERTIONS PASSED")
    }
}
