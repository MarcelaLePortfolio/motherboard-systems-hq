import Foundation
import CryptoKit

/*
 FA01 shared synthetic trust-anchor characterization.

 Disposable signing keys and temporary test-only storage.
 No operational credentials or authentication.
*/

@main
struct EllisSyntheticSharedTrustAnchorStoreTests {
    static var passed = 0

    static func expect(
        _ name: String,
        _ operation: () throws -> Void
    ) throws {
        try operation()
        passed += 1
        print("PASS: \(name)")
    }

    static func reject(
        _ expected: EllisSyntheticSharedTrustError,
        _ name: String,
        _ operation: () throws -> Void
    ) {
        do {
            try operation()
            fatalError("FAIL: \(name)")
        } catch let error as EllisSyntheticSharedTrustError {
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

        let missingAuthority = EllisSyntheticSharedTrustAnchorStore(
            independentlyConfiguredAuthority: nil,
            expectedInstallationID: installation,
            trustedTestDirectory: directory
        )

        reject(.missingAuthority, "missing authority fails closed") {
            try missingAuthority.provision(authority.sign(recordA))
        }

        reject(.invalidSignature, "caller self-enrollment rejected") {
            try first.provision(attacker.sign(recordB))
        }

        try expect("first registry establishes synthetic anchor") {
            try first.provision(authority.sign(recordA))
        }

        try expect("second registry observes shared anchor") {
            try second.validate(
                installationID: installation,
                verifierID: recordA.verifierID,
                evidencePublicKey: evidenceA.publicKey,
                operation: recordA.permittedOperation
            )
        }

        try expect("identical authorized content is idempotent") {
            try second.provision(authority.sign(recordA))
        }

        reject(.conflictingAnchor, "conflicting authorized anchor rejected") {
            try second.provision(authority.sign(recordB))
        }

        reject(.conflictingAnchor, "caller-selected verifier rejected") {
            try second.validate(
                installationID: installation,
                verifierID: recordB.verifierID,
                evidencePublicKey: evidenceA.publicKey,
                operation: recordA.permittedOperation
            )
        }

        reject(.conflictingAnchor, "caller-selected evidence key rejected") {
            try second.validate(
                installationID: installation,
                verifierID: recordA.verifierID,
                evidencePublicKey: evidenceB.publicKey,
                operation: recordA.permittedOperation
            )
        }

        reject(.installationMismatch, "cross-installation access rejected") {
            try second.validate(
                installationID: "different-installation",
                verifierID: recordA.verifierID,
                evidencePublicKey: evidenceA.publicKey,
                operation: recordA.permittedOperation
            )
        }

        let storedURL = directory
            .appendingPathComponent("synthetic-anchor.json")

        try Data("corrupted".utf8).write(to: storedURL)

        reject(.invalidRecord, "corrupted shared record fails closed") {
            try second.validate(
                installationID: installation,
                verifierID: recordA.verifierID,
                evidencePublicKey: evidenceA.publicKey,
                operation: recordA.permittedOperation
            )
        }

        print("ALL \(passed) SHARED SYNTHETIC ASSERTIONS PASSED")
        print("TEMPORARY STORAGE ONLY — NO OPERATIONAL TRUST ESTABLISHED")
    }
}
