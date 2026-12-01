import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Independently protected synthetic recovery configuration.

 A trusted test harness constructs one configuration authority
 with independently selected installation identity, signing
 authority public key, and canonical provisioning-record digest.

 The requesting Ellis client receives only a restricted
 validation interface.

 The client cannot supply, replace, enroll, or delete
 authoritative recovery configuration through that interface.

 Recovery services are constructed by the trusted authority,
 not by the requesting client.

 This is a capability-separation model within one process.
 It does not provide operating-system process isolation,
 privileged storage, authenticated IPC, durable configuration
 provisioning, or protection against a compromised host process.

 Disposable keys and temporary test-only storage exclusively.
 No operational credentials, production enrollment, native
 authentication, SQLite integration, or deployment.
*/

enum EllisSyntheticProtectedConfigurationError: Error, Equatable {
    case missingAuthority
    case invalidInstallation
    case missingPin
    case invalidPin
    case unauthorizedMutation
    case authorityMismatch
    case installationMismatch
    case pinMismatch
}

private struct EllisSyntheticProtectedConfiguration {
    let authority: P256.Signing.PublicKey
    let installationID: String
    let pin: EllisSyntheticRecoveryPin
}

actor EllisSyntheticProtectedConfigurationAuthority {
    private let configuration:
        EllisSyntheticProtectedConfiguration?

    private let testDirectory: URL

    init(
        independentlyConfiguredAuthority: P256.Signing.PublicKey?,
        independentlyConfiguredInstallation: String,
        independentlyConfiguredPin: EllisSyntheticRecoveryPin?,
        trustedTestDirectory: URL
    ) {
        testDirectory = trustedTestDirectory

        if let authority = independentlyConfiguredAuthority,
           !independentlyConfiguredInstallation.isEmpty,
           let pin = independentlyConfiguredPin,
           pin.canonicalRecordDigest.count == 32 {
            configuration = EllisSyntheticProtectedConfiguration(
                authority: authority,
                installationID: independentlyConfiguredInstallation,
                pin: pin
            )
        } else {
            configuration = nil
        }
    }

    private func requireConfiguration() throws
        -> EllisSyntheticProtectedConfiguration {
        guard let configuration else {
            throw EllisSyntheticProtectedConfigurationError
                .missingAuthority
        }

        return configuration
    }

    func validate(
        installationID: String,
        verifierAuthority: P256.Signing.PublicKey,
        recordPin: EllisSyntheticRecoveryPin
    ) throws {
        let trusted = try requireConfiguration()

        guard installationID == trusted.installationID else {
            throw EllisSyntheticProtectedConfigurationError
                .installationMismatch
        }

        guard verifierAuthority.rawRepresentation ==
                trusted.authority.rawRepresentation else {
            throw EllisSyntheticProtectedConfigurationError
                .authorityMismatch
        }

        guard recordPin.canonicalRecordDigest ==
                trusted.pin.canonicalRecordDigest else {
            throw EllisSyntheticProtectedConfigurationError
                .pinMismatch
        }
    }

    func constructRecoveryService()
        throws -> EllisSyntheticRestartSafeTrustRecovery {
        let trusted = try requireConfiguration()

        return EllisSyntheticRestartSafeTrustRecovery(
            independentlyConfiguredAuthority: trusted.authority,
            expectedInstallationID: trusted.installationID,
            independentlyPinnedRecord: trusted.pin,
            trustedTestDirectory: testDirectory
        )
    }

    func requestAuthorityReplacement(
        _ replacement: P256.Signing.PublicKey
    ) throws {
        throw EllisSyntheticProtectedConfigurationError
            .unauthorizedMutation
    }

    func requestPinReplacement(
        _ replacement: EllisSyntheticRecoveryPin
    ) throws {
        throw EllisSyntheticProtectedConfigurationError
            .unauthorizedMutation
    }

    func requestInstallationReplacement(
        _ replacement: String
    ) throws {
        throw EllisSyntheticProtectedConfigurationError
            .unauthorizedMutation
    }

    func requestDeletion() throws {
        throw EllisSyntheticProtectedConfigurationError
            .unauthorizedMutation
    }
}

struct EllisSyntheticRestrictedRecoveryClient {
    private let authority:
        EllisSyntheticProtectedConfigurationAuthority

    init(
        independentlyEstablishedAuthority:
            EllisSyntheticProtectedConfigurationAuthority
    ) {
        authority = independentlyEstablishedAuthority
    }

    func validateConfiguration(
        installationID: String,
        verifierAuthority: P256.Signing.PublicKey,
        recordPin: EllisSyntheticRecoveryPin
    ) async throws {
        try await authority.validate(
            installationID: installationID,
            verifierAuthority: verifierAuthority,
            recordPin: recordPin
        )
    }

    func requestAuthorityReplacement(
        _ replacement: P256.Signing.PublicKey
    ) async throws {
        try await authority.requestAuthorityReplacement(replacement)
    }

    func requestPinReplacement(
        _ replacement: EllisSyntheticRecoveryPin
    ) async throws {
        try await authority.requestPinReplacement(replacement)
    }

    func requestInstallationReplacement(
        _ replacement: String
    ) async throws {
        try await authority.requestInstallationReplacement(replacement)
    }

    func requestDeletion() async throws {
        try await authority.requestDeletion()
    }
}
