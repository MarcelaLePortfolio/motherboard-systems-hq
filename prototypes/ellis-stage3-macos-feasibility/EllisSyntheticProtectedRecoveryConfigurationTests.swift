import Foundation
import CryptoKit

/*
 FA01 protected synthetic recovery-configuration tests.

 The test harness independently establishes the trusted
 authority, installation identity, and canonical record pin.

 The requesting client is not permitted to configure them.

 All keys are disposable and all storage is temporary.
*/

@main
struct EllisSyntheticProtectedRecoveryConfigurationTests {
    static var passed = 0

    static func pass(_ name: String) {
        passed += 1
        print("PASS: \(name)")
    }

    static func reject(
        _ expected: EllisSyntheticProtectedConfigurationError,
        _ name: String,
        _ operation: () async throws -> Void
    ) async {
        do {
            try await operation()
            fatalError("FAIL: \(name)")
        } catch let error as EllisSyntheticProtectedConfigurationError {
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
        let evidenceKey = P256.Signing.PrivateKey()
        let replacementEvidenceKey = P256.Signing.PrivateKey()

        let installation = "isolated-installation-A"

        let record = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installation,
            verifierID: "trusted-synthetic-verifier",
            evidencePublicKey:
                evidenceKey.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let replacementRecord = EllisSyntheticProvisioningRecord(
            version: 1,
            installationID: installation,
            verifierID: "attacker-selected-verifier",
            evidencePublicKey:
                replacementEvidenceKey.publicKey.rawRepresentation,
            permittedOperation: "owner-bootstrap"
        )

        let trustedPin = try EllisSyntheticRecoveryDigest.pin(record)
        let replacementPin = try EllisSyntheticRecoveryDigest
            .pin(replacementRecord)

        let trustedAuthority =
            EllisSyntheticProtectedConfigurationAuthority(
                independentlyConfiguredAuthority:
                    authorityKey.publicKey,
                independentlyConfiguredInstallation: installation,
                independentlyConfiguredPin: trustedPin,
                trustedTestDirectory: directory
            )

        let client = EllisSyntheticRestrictedRecoveryClient(
            independentlyEstablishedAuthority: trustedAuthority
        )

        try await client.validateConfiguration(
            installationID: installation,
            verifierAuthority: authorityKey.publicKey,
            recordPin: trustedPin
        )

        pass("independently established configuration accepted")

        await reject(
            .authorityMismatch,
            "caller-controlled authority substitution rejected"
        ) {
            try await client.validateConfiguration(
                installationID: installation,
                verifierAuthority: attackerKey.publicKey,
                recordPin: trustedPin
            )
        }

        await reject(
            .pinMismatch,
            "caller-controlled digest pin rejected"
        ) {
            try await client.validateConfiguration(
                installationID: installation,
                verifierAuthority: authorityKey.publicKey,
                recordPin: replacementPin
            )
        }

        await reject(
            .installationMismatch,
            "caller-controlled installation rejected"
        ) {
            try await client.validateConfiguration(
                installationID: "different-installation",
                verifierAuthority: authorityKey.publicKey,
                recordPin: trustedPin
            )
        }

        await reject(
            .unauthorizedMutation,
            "authority replacement request rejected"
        ) {
            try await client.requestAuthorityReplacement(
                attackerKey.publicKey
            )
        }

        await reject(
            .unauthorizedMutation,
            "digest pin replacement request rejected"
        ) {
            try await client.requestPinReplacement(replacementPin)
        }

        await reject(
            .unauthorizedMutation,
            "installation replacement request rejected"
        ) {
            try await client.requestInstallationReplacement(
                "attacker-installation"
            )
        }

        await reject(
            .unauthorizedMutation,
            "configuration deletion request rejected"
        ) {
            try await client.requestDeletion()
        }

        let missingConfiguration =
            EllisSyntheticProtectedConfigurationAuthority(
                independentlyConfiguredAuthority: nil,
                independentlyConfiguredInstallation: installation,
                independentlyConfiguredPin: trustedPin,
                trustedTestDirectory: directory
            )

        await reject(
            .missingAuthority,
            "missing independent configuration fails closed"
        ) {
            try await missingConfiguration.constructRecoveryService()
        }

        let invalidPinConfiguration =
            EllisSyntheticProtectedConfigurationAuthority(
                independentlyConfiguredAuthority:
                    authorityKey.publicKey,
                independentlyConfiguredInstallation: installation,
                independentlyConfiguredPin:
                    EllisSyntheticRecoveryPin(
                        canonicalRecordDigest: Data()
                    ),
                trustedTestDirectory: directory
            )

        await reject(
            .missingAuthority,
            "invalid independent pin fails closed"
        ) {
            try await invalidPinConfiguration
                .constructRecoveryService()
        }

        let trustedRecovery = try await trustedAuthority
            .constructRecoveryService()

        let signed = try EllisSyntheticProvisioningAuthority(
            signingKey: authorityKey
        ).sign(record)

        try await trustedRecovery.establishSyntheticRecord(signed)

        let restartedRecovery = try await trustedAuthority
            .constructRecoveryService()

        try await restartedRecovery.recover()

        try await restartedRecovery.validate(
            installationID: installation,
            verifierID: record.verifierID,
            evidencePublicKey: evidenceKey.publicKey,
            operation: record.permittedOperation
        )

        pass("trusted configuration supports synthetic restart recovery")

        try await client.validateConfiguration(
            installationID: installation,
            verifierAuthority: authorityKey.publicKey,
            recordPin: trustedPin
        )

        pass("rejected mutation attempts preserve trusted configuration")

        print("ALL \(passed) PROTECTED CONFIGURATION ASSERTIONS PASSED")
        print("""
        LIMITATIONS:
        - Independent configuration is established by the test harness.
        - The requesting client cannot mutate the supplied authority actor.
        - A compromised host process remains outside this protection model.
        - Protected durable configuration and process isolation are absent.
        - No operational verifier trust has been established.
        """)
    }
}
