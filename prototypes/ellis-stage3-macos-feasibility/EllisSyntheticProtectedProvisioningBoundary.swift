import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Protected synthetic provisioning-boundary prototype.

 An isolated service actor owns the authoritative in-memory
 provisioning state. Requesting applications receive only
 a restricted client interface.

 Initial enrollment requires an independently configured
 authority signature. Once enrolled, the anchor cannot be
 replaced or deleted through the service interface.

 Temporary storage is a diagnostic snapshot, not the source
 of authority. The actor does not reload it.

 This is a nonproduction capability-boundary model.
 A caller capable of constructing its own service, modifying
 the host process, or controlling the trusted authority key
 is outside the protection demonstrated here.

 No operational credentials, production trust enrollment,
 live authentication, SQLite integration, or deployment.
*/

enum EllisSyntheticProtectedBoundaryError: Error, Equatable {
    case missingAuthority
    case invalidRecord
    case invalidSignature
    case installationMismatch
    case notProvisioned
    case conflictingEnrollment
    case unauthorizedMutation
    case storageFailure
}

private struct EllisSyntheticProtectedSnapshot: Codable {
    let record: EllisSyntheticProvisioningRecord
    let signature: Data
}

actor EllisSyntheticProtectedProvisioningService {
    private let authority: P256.Signing.PublicKey?
    private let installationID: String
    private let diagnosticURL: URL

    private var establishedRecord:
        EllisSyntheticProvisioningRecord?

    init(
        independentlyConfiguredAuthority: P256.Signing.PublicKey?,
        expectedInstallationID: String,
        trustedTestDirectory: URL
    ) {
        authority = independentlyConfiguredAuthority
        installationID = expectedInstallationID
        diagnosticURL = trustedTestDirectory
            .appendingPathComponent("synthetic-provisioning-snapshot.json")
    }

    private func verify(
        _ signed: EllisSyntheticSignedProvisioningRecord
    ) throws {
        guard let authority else {
            throw EllisSyntheticProtectedBoundaryError.missingAuthority
        }

        let record = signed.record

        guard record.version == 1,
              !record.verifierID.isEmpty,
              !record.permittedOperation.isEmpty,
              (try? P256.Signing.PublicKey(
                  rawRepresentation: record.evidencePublicKey
              )) != nil else {
            throw EllisSyntheticProtectedBoundaryError.invalidRecord
        }

        guard !installationID.isEmpty,
              record.installationID == installationID else {
            throw EllisSyntheticProtectedBoundaryError
                .installationMismatch
        }

        let bytes = try EllisSyntheticProvisioningEncoding
            .encode(record)

        guard let signature = try?
                P256.Signing.ECDSASignature(
                    derRepresentation: signed.signature
                ),
              authority.isValidSignature(signature, for: bytes) else {
            throw EllisSyntheticProtectedBoundaryError.invalidSignature
        }
    }

    func enroll(
        _ signed: EllisSyntheticSignedProvisioningRecord
    ) throws {
        try verify(signed)

        if let existing = establishedRecord {
            guard existing == signed.record else {
                throw EllisSyntheticProtectedBoundaryError
                    .conflictingEnrollment
            }
            return
        }

        let snapshot = EllisSyntheticProtectedSnapshot(
            record: signed.record,
            signature: signed.signature
        )

        let bytes = try JSONEncoder().encode(snapshot)

        do {
            try bytes.write(to: diagnosticURL, options: .atomic)
        } catch {
            throw EllisSyntheticProtectedBoundaryError.storageFailure
        }

        establishedRecord = signed.record
    }

    func validate(
        installationID requestedInstallation: String,
        verifierID: String,
        evidencePublicKey: P256.Signing.PublicKey,
        operation: String
    ) throws {
        guard let record = establishedRecord else {
            throw EllisSyntheticProtectedBoundaryError.notProvisioned
        }

        guard requestedInstallation == installationID,
              record.installationID == installationID else {
            throw EllisSyntheticProtectedBoundaryError
                .installationMismatch
        }

        guard record.verifierID == verifierID,
              record.evidencePublicKey ==
                  evidencePublicKey.rawRepresentation,
              record.permittedOperation == operation else {
            throw EllisSyntheticProtectedBoundaryError
                .conflictingEnrollment
        }
    }

    func requestReplacement(
        _ candidate: EllisSyntheticSignedProvisioningRecord
    ) throws {
        throw EllisSyntheticProtectedBoundaryError
            .unauthorizedMutation
    }

    func requestDeletion() throws {
        throw EllisSyntheticProtectedBoundaryError
            .unauthorizedMutation
    }
}

struct EllisSyntheticProvisioningClient {
    private let service: EllisSyntheticProtectedProvisioningService

    init(service: EllisSyntheticProtectedProvisioningService) {
        self.service = service
    }

    func validate(
        installationID: String,
        verifierID: String,
        evidencePublicKey: P256.Signing.PublicKey,
        operation: String
    ) async throws {
        try await service.validate(
            installationID: installationID,
            verifierID: verifierID,
            evidencePublicKey: evidencePublicKey,
            operation: operation
        )
    }

    func requestReplacement(
        _ candidate: EllisSyntheticSignedProvisioningRecord
    ) async throws {
        try await service.requestReplacement(candidate)
    }

    func requestDeletion() async throws {
        try await service.requestDeletion()
    }
}
