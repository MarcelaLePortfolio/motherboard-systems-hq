import Foundation
import CryptoKit

/*
 Focused synthetic provisioning tests.

 All keys are disposable and exist only in test memory.
 No native authentication or operational enrollment occurs.
*/

@main
struct EllisSyntheticTrustAnchorProvisioningTests {
    static var passed = 0

    static func expectRejection(
        _ expected: EllisSyntheticProvisioningError,
        _ name: String,
        _ operation: () throws -> Void
    ) {
        do {
            try operation()
            fatalError("FAIL: \(name)")
        } catch let error as EllisSyntheticProvisioningError {
            guard error == expected else {
                fatalError("FAIL: \(name): \(error)")
            }

            passed += 1
            print("PASS: \(name)")
        } catch {
            fatalError("FAIL: \(name): \(error)")
        }
    }

    static func main() throws {
        let authorityKey = P256.Signing.PrivateKey()
        let attackerKey = P256.Signing.PrivateKey()
        let evidenceKey = P256.Signing.PrivateKey()
        let replacementKey = P256.Signing.PrivateKey()

        let authority = EllisSyntheticProvisioningAuthority(
            signingKey: authorityKey
        )

        let attacker = EllisSyntheticProvisioningAuthority(
            signingKey: attackerKey
        )

        let record = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: "isolated-installation-A",
            verifierID: "trusted-synthetic-verifier",
            evidencePublicKey: evidenceKey.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let signed = try authority.sign(record)

        let registry = EllisSyntheticTrustAnchorRegistry(
            independentlyConfiguredAuthority:
                authorityKey.publicKey,
            expectedInstallationID: "isolated-installation-A"
        )

        expectRejection(.notProvisioned, "unprovisioned registry rejects identity") {
            try registry.validate(
                installationID: record.installationID,
                verifierID: record.verifierID,
                evidencePublicKey: evidenceKey.publicKey,
                operation: record.permittedOperation
            )
        }

        let missingAuthority = EllisSyntheticTrustAnchorRegistry(
            independentlyConfiguredAuthority: nil,
            expectedInstallationID: record.installationID
        )

        expectRejection(.missingAuthority, "missing authority rejected") {
            try missingAuthority.provision(signed)
        }

        let forged = try attacker.sign(record)

        expectRejection(
            .invalidAuthoritySignature,
            "caller-signed provisioning rejected"
        ) {
            try registry.provision(forged)
        }

        let attackerRecord = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: record.installationID,
            verifierID: "attacker-selected-verifier",
            evidencePublicKey: attackerKey.publicKey.rawRepresentation,
            permittedOperation: record.permittedOperation
        )

        expectRejection(
            .invalidAuthoritySignature,
            "self-enrollment rejected"
        ) {
            try registry.provision(
                attacker.sign(attackerRecord)
            )
        }

        let otherInstallation = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: "different-installation",
            verifierID: record.verifierID,
            evidencePublicKey: record.evidencePublicKey,
            permittedOperation: record.permittedOperation
        )

        expectRejection(
            .installationMismatch,
            "cross-installation provisioning rejected"
        ) {
            try registry.provision(
                authority.sign(otherInstallation)
            )
        }

        let tampered = EllisSyntheticSignedProvisioningRecord(
            record: attackerRecord,
            signature: signed.signature
        )

        expectRejection(
            .invalidAuthoritySignature,
            "modified signed provisioning rejected"
        ) {
            try registry.provision(tampered)
        }

        try registry.provision(signed)
        passed += 1
        print("PASS: independently authorized synthetic provisioning")

        try registry.validate(
            installationID: record.installationID,
            verifierID: record.verifierID,
            evidencePublicKey: evidenceKey.publicKey,
            operation: record.permittedOperation
        )

        passed += 1
        print("PASS: pinned verifier and evidence key accepted")

        expectRejection(
            .alreadyProvisioned,
            "trust-anchor replacement rejected"
        ) {
            try registry.provision(
                authority.sign(
                    EllisSyntheticProvisioningRecord(
                        version: 1,
                        installationID: record.installationID,
                        verifierID: "replacement-verifier",
                        evidencePublicKey:
                            replacementKey.publicKey.rawRepresentation,
                        permittedOperation: record.permittedOperation
                    )
                )
            )
        }

        expectRejection(
            .verifierMismatch,
            "caller-selected verifier rejected"
        ) {
            try registry.validate(
                installationID: record.installationID,
                verifierID: "attacker-selected-verifier",
                evidencePublicKey: evidenceKey.publicKey,
                operation: record.permittedOperation
            )
        }

        expectRejection(
            .evidenceKeyMismatch,
            "caller-selected evidence key rejected"
        ) {
            try registry.validate(
                installationID: record.installationID,
                verifierID: record.verifierID,
                evidencePublicKey: attackerKey.publicKey,
                operation: record.permittedOperation
            )
        }

        expectRejection(
            .installationMismatch,
            "caller-selected operation rejected"
        ) {
            try registry.validate(
                installationID: record.installationID,
                verifierID: record.verifierID,
                evidencePublicKey: evidenceKey.publicKey,
                operation: "different-operation"
            )
        }

        print("ALL \(passed) SYNTHETIC PROVISIONING ASSERTIONS PASSED")
    }
}
