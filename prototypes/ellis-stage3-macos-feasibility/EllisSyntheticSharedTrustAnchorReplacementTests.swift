import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Nonproduction filesystem replacement characterization.

 This test demonstrates that exclusive initial creation
 does not establish immutable trust-anchor storage.

 The replacement is performed by the test harness, not
 through the registry's authorized provisioning method.

 All signing keys are disposable.
 All storage is temporary.
 No operational credentials or authentication.
*/

private struct StoredRecord: Codable {
    let record: EllisSyntheticProvisioningRecord
    let signature: Data
}

@main
struct EllisSyntheticSharedTrustAnchorReplacementTests {
    static func main() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let authorityKey = P256.Signing.PrivateKey()
        let evidenceA = P256.Signing.PrivateKey()
        let evidenceB = P256.Signing.PrivateKey()

        let authority = EllisSyntheticProvisioningAuthority(
            signingKey: authorityKey
        )

        let installation = "synthetic-installation-A"

        let recordA = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installation,
            verifierID: "verifier-A",
            evidencePublicKey: evidenceA.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let recordB = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installation,
            verifierID: "verifier-B",
            evidencePublicKey: evidenceB.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let first = EllisSyntheticSharedTrustAnchorStore(
            independentlyConfiguredAuthority: authorityKey.publicKey,
            expectedInstallationID: installation,
            trustedTestDirectory: directory
        )

        let second = EllisSyntheticSharedTrustAnchorStore(
            independentlyConfiguredAuthority: authorityKey.publicKey,
            expectedInstallationID: installation,
            trustedTestDirectory: directory
        )

        try first.provision(authority.sign(recordA))

        try second.validate(
            installationID: installation,
            verifierID: recordA.verifierID,
            evidencePublicKey: evidenceA.publicKey,
            operation: recordA.permittedOperation
        )

        print("PASS: original anchor accepted")

        do {
            try second.provision(authority.sign(recordB))
            fatalError("FAIL: conflicting provisioning accepted")
        } catch EllisSyntheticSharedTrustError.conflictingAnchor {
            print("PASS: conflicting provisioning API request rejected")
        }

        let replacement = try authority.sign(recordB)

        let replacementBytes = try JSONEncoder().encode(
            StoredRecord(
                record: replacement.record,
                signature: replacement.signature
            )
        )

        let storedURL = directory
            .appendingPathComponent("synthetic-anchor.json")

        try replacementBytes.write(
            to: storedURL,
            options: .atomic
        )

        try second.validate(
            installationID: installation,
            verifierID: recordB.verifierID,
            evidencePublicKey: evidenceB.publicKey,
            operation: recordB.permittedOperation
        )

        print("PASS: filesystem replacement limitation reproduced")

        do {
            try first.validate(
                installationID: installation,
                verifierID: recordA.verifierID,
                evidencePublicKey: evidenceA.publicKey,
                operation: recordA.permittedOperation
            )

            fatalError("FAIL: original anchor remained accepted")
        } catch EllisSyntheticSharedTrustError.conflictingAnchor {
            print("PASS: original anchor no longer accepted")
        }

        print("""
        FILESYSTEM REPLACEMENT CHARACTERIZATION COMPLETE:
        - Initial exclusive creation rejected API-level conflicts.
        - A validly signed replacement file bypassed that restriction.
        - Both instances subsequently observed the replacement.
        - Storage immutability is NOT established.
        - A protected operational provisioning boundary remains unresolved.
        """)
    }
}
