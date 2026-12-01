import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Isolated synthetic trust-anchor provisioning prototype.

 The provisioning authority is represented by an independently
 configured P-256 public key.

 Provisioning records must be signed by the corresponding
 disposable authority key before they can be accepted.

 Requesting Ellis applications cannot establish authority
 by submitting their own verifier identity, evidence key,
 or replacement provisioning record.

 The authority key is supplied independently to the consumer.
 It is never discovered from the candidate provisioning record.

 This is an in-memory, nonproduction model.

 No operational credentials, persistent keys, native
 authentication, SQLite integration, or deployment.
*/

enum EllisSyntheticProvisioningError: Error, Equatable {
    case missingAuthority
    case invalidAuthoritySignature
    case invalidProvisioningRecord
    case installationMismatch
    case alreadyProvisioned
    case notProvisioned
    case verifierMismatch
    case evidenceKeyMismatch
}

struct EllisSyntheticProvisioningRecord: Codable, Equatable {
    let version: Int
    let installationID: String
    let verifierID: String
    let evidencePublicKey: Data
    let permittedOperation: String
}

struct EllisSyntheticSignedProvisioningRecord {
    let record: EllisSyntheticProvisioningRecord
    let signature: Data
}

enum EllisSyntheticProvisioningEncoding {
    static func encode(
        _ record: EllisSyntheticProvisioningRecord
    ) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(record)
    }
}

struct EllisSyntheticProvisioningAuthority {
    private let signingKey: P256.Signing.PrivateKey

    init(signingKey: P256.Signing.PrivateKey) {
        self.signingKey = signingKey
    }

    func sign(
        _ record: EllisSyntheticProvisioningRecord
    ) throws -> EllisSyntheticSignedProvisioningRecord {
        let bytes = try EllisSyntheticProvisioningEncoding.encode(record)
        let signature = try signingKey.signature(for: bytes)

        return EllisSyntheticSignedProvisioningRecord(
            record: record,
            signature: signature.derRepresentation
        )
    }
}

struct EllisSyntheticProvisionedTrustAnchor {
    let installationID: String
    let verifierID: String
    let evidencePublicKey: P256.Signing.PublicKey
    let permittedOperation: String
}

final class EllisSyntheticTrustAnchorRegistry {
    private let authorityPublicKey: P256.Signing.PublicKey?
    private let expectedInstallationID: String

    private var provisionedAnchor:
        EllisSyntheticProvisionedTrustAnchor?

    init(
        independentlyConfiguredAuthority:
            P256.Signing.PublicKey?,
        expectedInstallationID: String
    ) {
        self.authorityPublicKey =
            independentlyConfiguredAuthority

        self.expectedInstallationID =
            expectedInstallationID
    }

    func provision(
        _ signed: EllisSyntheticSignedProvisioningRecord
    ) throws {
        guard provisionedAnchor == nil else {
            throw EllisSyntheticProvisioningError.alreadyProvisioned
        }

        guard let authorityPublicKey else {
            throw EllisSyntheticProvisioningError.missingAuthority
        }

        let record = signed.record

        guard record.version == 1,
              !record.installationID.isEmpty,
              !record.verifierID.isEmpty,
              !record.permittedOperation.isEmpty,
              !record.evidencePublicKey.isEmpty else {
            throw EllisSyntheticProvisioningError
                .invalidProvisioningRecord
        }

        guard record.installationID ==
                expectedInstallationID,
              !expectedInstallationID.isEmpty else {
            throw EllisSyntheticProvisioningError
                .installationMismatch
        }

        let bytes = try EllisSyntheticProvisioningEncoding
            .encode(record)

        guard let signature = try?
                P256.Signing.ECDSASignature(
                    derRepresentation: signed.signature
                ),
              authorityPublicKey.isValidSignature(
                signature,
                for: bytes
              ) else {
            throw EllisSyntheticProvisioningError
                .invalidAuthoritySignature
        }

        guard let evidenceKey = try?
                P256.Signing.PublicKey(
                    rawRepresentation: record.evidencePublicKey
                ) else {
            throw EllisSyntheticProvisioningError
                .invalidProvisioningRecord
        }

        provisionedAnchor =
            EllisSyntheticProvisionedTrustAnchor(
                installationID: record.installationID,
                verifierID: record.verifierID,
                evidencePublicKey: evidenceKey,
                permittedOperation: record.permittedOperation
            )
    }

    func validate(
        installationID: String,
        verifierID: String,
        evidencePublicKey: P256.Signing.PublicKey,
        operation: String
    ) throws {
        guard let anchor = provisionedAnchor else {
            throw EllisSyntheticProvisioningError.notProvisioned
        }

        guard installationID == anchor.installationID,
              operation == anchor.permittedOperation else {
            throw EllisSyntheticProvisioningError
                .installationMismatch
        }

        guard verifierID == anchor.verifierID else {
            throw EllisSyntheticProvisioningError
                .verifierMismatch
        }

        guard evidencePublicKey.rawRepresentation ==
                anchor.evidencePublicKey.rawRepresentation else {
            throw EllisSyntheticProvisioningError
                .evidenceKeyMismatch
        }
    }
}
