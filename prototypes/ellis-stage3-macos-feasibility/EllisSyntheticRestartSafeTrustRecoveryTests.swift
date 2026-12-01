import Foundation
import CryptoKit

/*
 FA01 isolated restart-recovery tests.

 The test harness independently controls the authority key,
 expected installation, and pinned record digest.

 No operational enrollment or authentication.
*/

@main
struct EllisSyntheticRestartSafeTrustRecoveryTests {
    static var passed = 0

    static func pass(_ name: String) {
        passed += 1
        print("PASS: \(name)")
    }

    static func reject(
        _ expected: EllisSyntheticRecoveryError,
        _ name: String,
        _ operation: () async throws -> Void
    ) async {
        do {
            try await operation()
            fatalError("FAIL: \(name)")
        } catch let error as EllisSyntheticRecoveryError {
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

        let pin = try EllisSyntheticRecoveryDigest.pin(recordA)

        func makeService(
            authorityKey overrideAuthority: P256.Signing.PublicKey?,
            pin overridePin: EllisSyntheticRecoveryPin?
        ) -> EllisSyntheticRestartSafeTrustRecovery {
            EllisSyntheticRestartSafeTrustRecovery(
                independentlyConfiguredAuthority: overrideAuthority,
                expectedInstallationID: installation,
                independentlyPinnedRecord: overridePin,
                trustedTestDirectory: directory
            )
        }

        let original = makeService(
            authorityKey: authorityKey.publicKey,
            pin: pin
        )

        let snapshotURL = directory
            .appendingPathComponent("synthetic-recovery-record.json")

        await reject(.missingRecord, "missing record fails closed") {
            try await original.recover()
        }

        await reject(.invalidSignature, "forged enrollment rejected") {
            try await original.establishSyntheticRecord(
                attacker.sign(recordA)
            )
        }

        await reject(.conflictingRecord, "conflicting enrollment rejected") {
            try await original.establishSyntheticRecord(
                authority.sign(recordB)
            )
        }

        try await original.establishSyntheticRecord(
            authority.sign(recordA)
        )
        pass("authorized synthetic record established")

        let restarted = makeService(
            authorityKey: authorityKey.publicKey,
            pin: pin
        )

        try await restarted.recover()
        try await restarted.validate(
            installationID: installation,
            verifierID: recordA.verifierID,
            evidencePublicKey: evidenceA.publicKey,
            operation: recordA.permittedOperation
        )
        pass("restart recovers independently pinned record")

        let missingAuthority = makeService(
            authorityKey: nil,
            pin: pin
        )

        await reject(.missingAuthority, "missing authority fails closed") {
            try await missingAuthority.recover()
        }

        let missingPin = makeService(
            authorityKey: authorityKey.publicKey,
            pin: nil
        )

        await reject(.missingPin, "missing independent pin fails closed") {
            try await missingPin.recover()
        }

        let wrongAuthority = makeService(
            authorityKey: attackerKey.publicKey,
            pin: pin
        )

        await reject(.invalidSignature, "wrong authority rejected") {
            try await wrongAuthority.recover()
        }

        let originalBytes = try Data(contentsOf: snapshotURL)

        let replacement = try authority.sign(recordB)

        struct Envelope: Codable {
            let record: EllisSyntheticProvisioningRecord
            let signature: Data
        }

        try JSONEncoder().encode(
            Envelope(
                record: replacement.record,
                signature: replacement.signature
            )
        ).write(to: snapshotURL, options: .atomic)

        let conflicting = makeService(
            authorityKey: authorityKey.publicKey,
            pin: pin
        )

        await reject(
            .conflictingRecord,
            "validly signed conflicting replacement rejected"
        ) {
            try await conflicting.recover()
        }

        try Data("corrupted".utf8).write(
            to: snapshotURL,
            options: .atomic
        )

        let corrupted = makeService(
            authorityKey: authorityKey.publicKey,
            pin: pin
        )

        await reject(.malformedRecord, "corrupted record rejected") {
            try await corrupted.recover()
        }

        try originalBytes.write(
            to: snapshotURL,
            options: .atomic
        )

        let restored = makeService(
            authorityKey: authorityKey.publicKey,
            pin: pin
        )

        try await restored.recover()
        pass("original signed and pinned record recovers")

        try FileManager.default.removeItem(at: snapshotURL)

        let deleted = makeService(
            authorityKey: authorityKey.publicKey,
            pin: pin
        )

        await reject(.missingRecord, "deleted record fails closed") {
            try await deleted.recover()
        }

        try await restarted.validate(
            installationID: installation,
            verifierID: recordA.verifierID,
            evidencePublicKey: evidenceA.publicKey,
            operation: recordA.permittedOperation
        )
        pass("existing recovered state unaffected by deletion")

        print("ALL \(passed) SYNTHETIC RESTART ASSERTIONS PASSED")
        print("""
        LIMITATIONS:
        - Independent authority and digest pin are test-harness inputs.
        - Their protected provisioning is not implemented.
        - A deleted file prevents recovery; it is not restored.
        - Filesystem rollback protection is not established.
        - No operational verifier trust is established.
        """)
    }
}
