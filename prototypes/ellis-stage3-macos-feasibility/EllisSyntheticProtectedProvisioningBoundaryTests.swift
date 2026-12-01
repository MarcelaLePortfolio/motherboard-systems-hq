import Foundation
import CryptoKit

/*
 FA01 protected synthetic provisioning-boundary tests.

 All keys are disposable. Storage is temporary.
 No operational enrollment or authentication.
*/

@main
struct EllisSyntheticProtectedProvisioningBoundaryTests {
    static var passed = 0

    static func pass(_ name: String) {
        passed += 1
        print("PASS: \(name)")
    }

    static func reject(
        _ expected: EllisSyntheticProtectedBoundaryError,
        _ name: String,
        _ operation: () async throws -> Void
    ) async {
        do {
            try await operation()
            fatalError("FAIL: \(name)")
        } catch let error as EllisSyntheticProtectedBoundaryError {
            guard error == expected else {
                fatalError("FAIL: \(name): \(error)")
            }
            pass(name)
        } catch {
            fatalError("FAIL: \(name): \(error)")
        }
    }

    static func main() async throws {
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
        let attackerKey = P256.Signing.PrivateKey()
        let evidenceA = P256.Signing.PrivateKey()
        let evidenceB = P256.Signing.PrivateKey()

        let authority = EllisSyntheticProvisioningAuthority(
            signingKey: authorityKey
        )

        let attacker = EllisSyntheticProvisioningAuthority(
            signingKey: attackerKey
        )

        let installation = "isolated-installation-A"

        let recordA = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installation,
            verifierID: "authorized-verifier-A",
            evidencePublicKey: evidenceA.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let recordB = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installation,
            verifierID: "replacement-verifier-B",
            evidencePublicKey: evidenceB.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let service = EllisSyntheticProtectedProvisioningService(
            independentlyConfiguredAuthority: authorityKey.publicKey,
            expectedInstallationID: installation,
            trustedTestDirectory: directory
        )

        let client = EllisSyntheticProvisioningClient(
            service: service
        )

        await reject(.notProvisioned, "unprovisioned access rejected") {
            try await client.validate(
                installationID: installation,
                verifierID: recordA.verifierID,
                evidencePublicKey: evidenceA.publicKey,
                operation: recordA.permittedOperation
            )
        }

        await reject(.invalidSignature, "self-enrollment rejected") {
            try await service.enroll(attacker.sign(recordB))
        }

        try await service.enroll(authority.sign(recordA))
        pass("authorized synthetic enrollment")

        try await client.validate(
            installationID: installation,
            verifierID: recordA.verifierID,
            evidencePublicKey: evidenceA.publicKey,
            operation: recordA.permittedOperation
        )
        pass("restricted client validates established anchor")

        await reject(.unauthorizedMutation, "client replacement rejected") {
            try await client.requestReplacement(authority.sign(recordB))
        }

        await reject(.unauthorizedMutation, "client deletion rejected") {
            try await client.requestDeletion()
        }

        await reject(.conflictingEnrollment, "conflicting enrollment rejected") {
            try await service.enroll(authority.sign(recordB))
        }

        try await service.enroll(authority.sign(recordA))
        pass("identical authorized enrollment is idempotent")

        let snapshotURL = directory
            .appendingPathComponent("synthetic-provisioning-snapshot.json")

        try Data("tampered".utf8).write(
            to: snapshotURL,
            options: .atomic
        )

        try await client.validate(
            installationID: installation,
            verifierID: recordA.verifierID,
            evidencePublicKey: evidenceA.publicKey,
            operation: recordA.permittedOperation
        )
        pass("snapshot replacement does not change active anchor")

        try FileManager.default.removeItem(at: snapshotURL)

        try await client.validate(
            installationID: installation,
            verifierID: recordA.verifierID,
            evidencePublicKey: evidenceA.publicKey,
            operation: recordA.permittedOperation
        )
        pass("snapshot deletion does not change active anchor")

        await reject(.conflictingEnrollment, "replacement identity rejected") {
            try await client.validate(
                installationID: installation,
                verifierID: recordB.verifierID,
                evidencePublicKey: evidenceB.publicKey,
                operation: recordB.permittedOperation
            )
        }

        print("ALL \(passed) PROTECTED SYNTHETIC ASSERTIONS PASSED")
        print("""
        PROTOTYPE LIMITATIONS:
        - Protection exists only while the service actor remains alive.
        - Snapshot tampering does not mutate live actor state.
        - Restart recovery and protected persistent storage are absent.
        - The test harness can still modify temporary files.
        - No operational verifier authority has been established.
        """)
    }
}
