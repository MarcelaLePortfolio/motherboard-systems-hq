import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Nonproduction restart-boundary characterization.

 Demonstrates that a newly constructed protected service
 does not recover previously established authority from
 a diagnostic snapshot.

 All keys are disposable.
 Storage exists only inside a temporary test directory.

 No operational trust enrollment, live authentication,
 SQLite integration, deployment, or gate advancement.
*/

@main
struct EllisSyntheticProtectedProvisioningRestartTests {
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
        let evidenceKey = P256.Signing.PrivateKey()

        let authority = EllisSyntheticProvisioningAuthority(
            signingKey: authorityKey
        )

        let installation = "isolated-installation-A"

        let record = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installation,
            verifierID: "synthetic-verifier-A",
            evidencePublicKey: evidenceKey.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let original = EllisSyntheticProtectedProvisioningService(
            independentlyConfiguredAuthority: authorityKey.publicKey,
            expectedInstallationID: installation,
            trustedTestDirectory: directory
        )

        try await original.enroll(authority.sign(record))

        try await original.validate(
            installationID: installation,
            verifierID: record.verifierID,
            evidencePublicKey: evidenceKey.publicKey,
            operation: record.permittedOperation
        )

        print("PASS: original service validates enrolled anchor")

        let restarted = EllisSyntheticProtectedProvisioningService(
            independentlyConfiguredAuthority: authorityKey.publicKey,
            expectedInstallationID: installation,
            trustedTestDirectory: directory
        )

        do {
            try await restarted.validate(
                installationID: installation,
                verifierID: record.verifierID,
                evidencePublicKey: evidenceKey.publicKey,
                operation: record.permittedOperation
            )

            fatalError("FAIL: new service unexpectedly recovered authority")
        } catch EllisSyntheticProtectedBoundaryError.notProvisioned {
            print("PASS: new service starts without recovered authority")
        }

        let snapshotURL = directory
            .appendingPathComponent(
                "synthetic-provisioning-snapshot.json"
            )

        guard FileManager.default.fileExists(
            atPath: snapshotURL.path
        ) else {
            fatalError("FAIL: diagnostic snapshot missing")
        }

        print("PASS: diagnostic snapshot exists but is not authoritative")

        try await restarted.enroll(authority.sign(record))

        try await restarted.validate(
            installationID: installation,
            verifierID: record.verifierID,
            evidencePublicKey: evidenceKey.publicKey,
            operation: record.permittedOperation
        )

        print("PASS: new service requires explicit synthetic enrollment")

        print("""
        RESTART CHARACTERIZATION COMPLETE:
        - Live actor state is authoritative within one service instance.
        - A newly constructed service does not recover that state.
        - Diagnostic snapshot existence does not establish authority.
        - Protected restart recovery remains unresolved.
        - No operational trust boundary has been established.
        """)
    }
}
