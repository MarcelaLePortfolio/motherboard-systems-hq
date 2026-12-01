import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Synthetic cross-instance trust-anchor characterization.

 Demonstrates that independent in-memory registries can
 accept conflicting provisioning records signed by the
 same independently configured synthetic authority.

 This test documents a limitation, not a security guarantee.

 No persistent state, operational credentials, live
 authentication, SQLite integration, or deployment.
*/

@main
struct EllisSyntheticTrustAnchorCrossInstanceTests {
    static func main() throws {
        let authorityKey = P256.Signing.PrivateKey()
        let firstEvidenceKey = P256.Signing.PrivateKey()
        let secondEvidenceKey = P256.Signing.PrivateKey()

        let authority = EllisSyntheticProvisioningAuthority(
            signingKey: authorityKey
        )

        let installationID = "isolated-installation-A"
        let operation = "owner-bootstrap"

        let firstRecord = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installationID,
            verifierID: "synthetic-verifier-A",
            evidencePublicKey:
                firstEvidenceKey.publicKey.rawRepresentation,
            permittedOperation: operation
        )

        let secondRecord = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installationID,
            verifierID: "synthetic-verifier-B",
            evidencePublicKey:
                secondEvidenceKey.publicKey.rawRepresentation,
            permittedOperation: operation
        )

        let firstRegistry = EllisSyntheticTrustAnchorRegistry(
            independentlyConfiguredAuthority:
                authorityKey.publicKey,
            expectedInstallationID: installationID
        )

        let secondRegistry = EllisSyntheticTrustAnchorRegistry(
            independentlyConfiguredAuthority:
                authorityKey.publicKey,
            expectedInstallationID: installationID
        )

        try firstRegistry.provision(
            authority.sign(firstRecord)
        )

        try secondRegistry.provision(
            authority.sign(secondRecord)
        )

        try firstRegistry.validate(
            installationID: installationID,
            verifierID: firstRecord.verifierID,
            evidencePublicKey: firstEvidenceKey.publicKey,
            operation: operation
        )

        print("PASS: first registry accepts first authorized anchor")

        try secondRegistry.validate(
            installationID: installationID,
            verifierID: secondRecord.verifierID,
            evidencePublicKey: secondEvidenceKey.publicKey,
            operation: operation
        )

        print("PASS: second registry accepts conflicting authorized anchor")

        do {
            try firstRegistry.validate(
                installationID: installationID,
                verifierID: secondRecord.verifierID,
                evidencePublicKey: secondEvidenceKey.publicKey,
                operation: operation
            )

            fatalError("FAIL: first registry accepted second anchor")
        } catch EllisSyntheticProvisioningError.verifierMismatch {
            print("PASS: first registry rejects second anchor locally")
        }

        do {
            try secondRegistry.validate(
                installationID: installationID,
                verifierID: firstRecord.verifierID,
                evidencePublicKey: firstEvidenceKey.publicKey,
                operation: operation
            )

            fatalError("FAIL: second registry accepted first anchor")
        } catch EllisSyntheticProvisioningError.verifierMismatch {
            print("PASS: second registry rejects first anchor locally")
        }

        print("""
        CROSS-INSTANCE CHARACTERIZATION COMPLETE:
        - Both records were signed by the configured authority.
        - Each registry enforced its own pinned identity.
        - Different registries accepted conflicting anchors.
        - Shared trust-anchor consistency is NOT established.
        - Persistent provisioning and replacement policy remain unresolved.
        """)
    }
}
