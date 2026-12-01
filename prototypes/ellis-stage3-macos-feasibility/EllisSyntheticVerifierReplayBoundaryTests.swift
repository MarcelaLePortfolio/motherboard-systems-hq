import Foundation
import CryptoKit

// FA01 nonproduction characterization test.
//
// This test deliberately demonstrates the current limitation:
// separate in-memory consumers do not share replay state.
//
// Successful execution is NOT evidence of durable replay protection,
// real authentication, or authorization for SQLite integration.

@main
struct EllisSyntheticVerifierReplayBoundaryTests {
    static func main() throws {
        let signingKey = P256.Signing.PrivateKey()

        let verifier = EllisSyntheticVerifier(
            verifierID: "synthetic-verifier-replay-test",
            signingKey: signingKey
        )

        // Configured independently of the signed evidence.
        let anchor = EllisSyntheticTrustAnchor(
            verifierID: "synthetic-verifier-replay-test",
            publicKey: signingKey.publicKey
        )

        let context = EllisSyntheticAuthorizationContext(
            installationID: "isolated-installation",
            authorizationID: "authorization-replay-test",
            operationID: "owner-bootstrap",
            accountID: "synthetic-owner",
            challenge: "single-synthetic-challenge"
        )

        let evidence = try verifier.issueSyntheticEvidence(
            context: context,
            issuedAt: 100,
            expiresAt: 200,
            passwordVerified: true,
            touchIDVerified: true
        )

        let firstConsumer = EllisSyntheticEvidenceConsumer(
            anchor: anchor
        )

        let secondConsumer = EllisSyntheticEvidenceConsumer(
            anchor: anchor
        )

        try firstConsumer.verifyAndConsume(
            evidence,
            expected: context,
            now: 150
        )

        print("PASS: first consumer accepted synthetic evidence")

        do {
            try firstConsumer.verifyAndConsume(
                evidence,
                expected: context,
                now: 150
            )

            fatalError("FAIL: same-consumer replay was accepted")
        } catch EllisSyntheticVerifierError.replayedChallenge {
            print("PASS: same-consumer replay rejected")
        }

        // Characterization of the known limitation:
        // this second consumer has an independent, empty replay set.
        try secondConsumer.verifyAndConsume(
            evidence,
            expected: context,
            now: 150
        )

        print("PASS: cross-consumer replay limitation reproduced")

        // The second consumer must still reject its own subsequent replay.
        do {
            try secondConsumer.verifyAndConsume(
                evidence,
                expected: context,
                now: 150
            )

            fatalError("FAIL: second consumer accepted repeated evidence")
        } catch EllisSyntheticVerifierError.replayedChallenge {
            print("PASS: second consumer rejects subsequent replay")
        }

        print("""
        CHARACTERIZATION COMPLETE:
        - Signature and context validation remain enforced.
        - Replay rejection is local to each consumer instance.
        - Cross-consumer single-use authorization is NOT established.
        - Durable atomic replay control remains outside this prototype.
        """)
    }
}
