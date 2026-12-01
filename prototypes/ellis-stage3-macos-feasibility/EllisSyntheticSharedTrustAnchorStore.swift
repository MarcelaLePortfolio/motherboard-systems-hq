import Foundation
import CryptoKit
import Darwin

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Temporary, nonproduction shared synthetic trust-anchor store.

 The trusted authority public key and expected installation
 identity are configured independently of provisioning records.

 A single file is created atomically with O_CREAT | O_EXCL.
 Existing records must verify against the independently
 configured authority before they can be accepted.

 Identical signed provisioning content is idempotent.
 Conflicting content fails closed.

 This model assumes a trusted test harness controls the
 temporary directory. It does not defend against malicious
 filesystem replacement, deletion, symlink attacks, or
 privileged local tampering.

 No operational enrollment, live authentication, SQLite
 integration, deployment, or production trust establishment.
*/

enum EllisSyntheticSharedTrustError: Error, Equatable {
    case missingAuthority
    case invalidRecord
    case invalidSignature
    case installationMismatch
    case conflictingAnchor
    case storageFailure
}

private struct EllisSyntheticStoredProvisioning: Codable {
    let record: EllisSyntheticProvisioningRecord
    let signature: Data
}

final class EllisSyntheticSharedTrustAnchorStore {
    private let authority: P256.Signing.PublicKey?
    private let installationID: String
    private let fileURL: URL

    init(
        independentlyConfiguredAuthority: P256.Signing.PublicKey?,
        expectedInstallationID: String,
        trustedTestDirectory: URL
    ) {
        authority = independentlyConfiguredAuthority
        installationID = expectedInstallationID
        fileURL = trustedTestDirectory
            .appendingPathComponent("synthetic-anchor.json")
    }

    private func verified(
        _ signed: EllisSyntheticSignedProvisioningRecord
    ) throws -> Data {
        guard let authority else {
            throw EllisSyntheticSharedTrustError.missingAuthority
        }

        let record = signed.record

        guard record.version == 1,
              !record.verifierID.isEmpty,
              !record.permittedOperation.isEmpty,
              (try? P256.Signing.PublicKey(
                  rawRepresentation: record.evidencePublicKey
              )) != nil else {
            throw EllisSyntheticSharedTrustError.invalidRecord
        }

        guard !installationID.isEmpty,
              record.installationID == installationID else {
            throw EllisSyntheticSharedTrustError.installationMismatch
        }

        let canonical = try EllisSyntheticProvisioningEncoding
            .encode(record)

        guard let signature = try?
                P256.Signing.ECDSASignature(
                    derRepresentation: signed.signature
                ),
              authority.isValidSignature(
                  signature,
                  for: canonical
              ) else {
            throw EllisSyntheticSharedTrustError.invalidSignature
        }

        return canonical
    }

    private func readExisting() throws
        -> EllisSyntheticSignedProvisioningRecord {
        let data: Data

        do {
            data = try Data(contentsOf: fileURL)
        } catch {
            throw EllisSyntheticSharedTrustError.storageFailure
        }

        guard let stored = try?
                JSONDecoder().decode(
                    EllisSyntheticStoredProvisioning.self,
                    from: data
                ) else {
            throw EllisSyntheticSharedTrustError.invalidRecord
        }

        return EllisSyntheticSignedProvisioningRecord(
            record: stored.record,
            signature: stored.signature
        )
    }

    func provision(
        _ candidate: EllisSyntheticSignedProvisioningRecord
    ) throws {
        let candidateCanonical = try verified(candidate)

        let encoded = try JSONEncoder().encode(
            EllisSyntheticStoredProvisioning(
                record: candidate.record,
                signature: candidate.signature
            )
        )

        let descriptor = fileURL.path.withCString {
            open($0, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0o600)
        }

        if descriptor >= 0 {
            var written = 0
            let success = encoded.withUnsafeBytes { buffer -> Bool in
                guard let base = buffer.baseAddress else {
                    return false
                }

                while written < buffer.count {
                    let count = Darwin.write(
                        descriptor,
                        base.advanced(by: written),
                        buffer.count - written
                    )

                    if count <= 0 {
                        return false
                    }

                    written += count
                }

                return true
            }

            let closeResult = Darwin.close(descriptor)

            guard success, closeResult == 0 else {
                throw EllisSyntheticSharedTrustError.storageFailure
            }

            return
        }

        guard errno == EEXIST else {
            throw EllisSyntheticSharedTrustError.storageFailure
        }

        let existing = try readExisting()
        let existingCanonical = try verified(existing)

        guard existingCanonical == candidateCanonical else {
            throw EllisSyntheticSharedTrustError.conflictingAnchor
        }
    }

    func validate(
        installationID requestedInstallation: String,
        verifierID: String,
        evidencePublicKey: P256.Signing.PublicKey,
        operation: String
    ) throws {
        let existing = try readExisting()
        _ = try verified(existing)

        let record = existing.record

        guard requestedInstallation == installationID,
              record.installationID == installationID else {
            throw EllisSyntheticSharedTrustError.installationMismatch
        }

        guard record.verifierID == verifierID,
              record.permittedOperation == operation,
              record.evidencePublicKey ==
                  evidencePublicKey.rawRepresentation else {
            throw EllisSyntheticSharedTrustError.conflictingAnchor
        }
    }
}
