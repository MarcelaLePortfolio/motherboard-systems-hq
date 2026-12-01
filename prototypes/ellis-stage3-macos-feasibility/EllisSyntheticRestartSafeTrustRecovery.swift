import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Isolated synthetic restart-recovery prototype.

 Recovery requires three independently supplied inputs:

 1. A provisioning-authority public key.
 2. An expected installation identifier.
 3. A previously pinned SHA-256 digest of the exact
    authorized provisioning record.

 The digest is supplied by a trusted test harness, never
 discovered from the recovery file or requesting application.

 The stored provisioning signature must verify under the
 independent authority key. The canonical record digest
 must also match the independently pinned digest.

 A different record signed by the same authority is rejected.
 A missing, corrupted, forged, or mismatched record fails closed.

 This demonstrates conditional restart recovery only.
 It does NOT establish protected storage, durable pin
 provisioning, rollback resistance, authenticated IPC,
 operational identity, or production authority.

 All keys and storage are synthetic and disposable.
*/

enum EllisSyntheticRecoveryError: Error, Equatable {
    case missingAuthority
    case missingPin
    case invalidInstallation
    case missingRecord
    case malformedRecord
    case invalidSignature
    case conflictingRecord
    case storageFailure
}

private struct EllisSyntheticRecoveryEnvelope: Codable {
    let record: EllisSyntheticProvisioningRecord
    let signature: Data
}

struct EllisSyntheticRecoveryPin {
    let canonicalRecordDigest: Data
}

enum EllisSyntheticRecoveryDigest {
    static func pin(
        _ record: EllisSyntheticProvisioningRecord
    ) throws -> EllisSyntheticRecoveryPin {
        let canonical = try EllisSyntheticProvisioningEncoding
            .encode(record)

        return EllisSyntheticRecoveryPin(
            canonicalRecordDigest: Data(SHA256.hash(data: canonical))
        )
    }
}

actor EllisSyntheticRestartSafeTrustRecovery {
    private let authority: P256.Signing.PublicKey?
    private let installationID: String
    private let pin: EllisSyntheticRecoveryPin?
    private let fileURL: URL

    private var recoveredRecord:
        EllisSyntheticProvisioningRecord?

    init(
        independentlyConfiguredAuthority: P256.Signing.PublicKey?,
        expectedInstallationID: String,
        independentlyPinnedRecord: EllisSyntheticRecoveryPin?,
        trustedTestDirectory: URL
    ) {
        authority = independentlyConfiguredAuthority
        installationID = expectedInstallationID
        pin = independentlyPinnedRecord
        fileURL = trustedTestDirectory
            .appendingPathComponent("synthetic-recovery-record.json")
    }

    private func verify(
        _ signed: EllisSyntheticSignedProvisioningRecord
    ) throws {
        guard let authority else {
            throw EllisSyntheticRecoveryError.missingAuthority
        }

        guard let pin,
              pin.canonicalRecordDigest.count == 32 else {
            throw EllisSyntheticRecoveryError.missingPin
        }

        let record = signed.record

        guard !installationID.isEmpty,
              record.installationID == installationID else {
            throw EllisSyntheticRecoveryError.invalidInstallation
        }

        guard record.version == 1,
              !record.verifierID.isEmpty,
              !record.permittedOperation.isEmpty,
              (try? P256.Signing.PublicKey(
                  rawRepresentation: record.evidencePublicKey
              )) != nil else {
            throw EllisSyntheticRecoveryError.malformedRecord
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
            throw EllisSyntheticRecoveryError.invalidSignature
        }

        let digest = Data(SHA256.hash(data: canonical))

        guard digest == pin.canonicalRecordDigest else {
            throw EllisSyntheticRecoveryError.conflictingRecord
        }
    }

    func establishSyntheticRecord(
        _ signed: EllisSyntheticSignedProvisioningRecord
    ) throws {
        try verify(signed)

        guard recoveredRecord == nil else {
            guard recoveredRecord == signed.record else {
                throw EllisSyntheticRecoveryError.conflictingRecord
            }
            return
        }

        let envelope = EllisSyntheticRecoveryEnvelope(
            record: signed.record,
            signature: signed.signature
        )

        let bytes = try JSONEncoder().encode(envelope)

        // Test-only initial establishment. The file is NOT
        // a protected source of authority without the pin.
        let descriptor = fileURL.path.withCString {
            open($0, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0o600)
        }

        guard descriptor >= 0 else {
            throw EllisSyntheticRecoveryError.storageFailure
        }

        let writeSucceeded = bytes.withUnsafeBytes { buffer -> Bool in
            guard let base = buffer.baseAddress else {
                return false
            }

            var offset = 0

            while offset < buffer.count {
                let count = Darwin.write(
                    descriptor,
                    base.advanced(by: offset),
                    buffer.count - offset
                )

                if count <= 0 {
                    return false
                }

                offset += count
            }

            return true
        }

        let closeResult = Darwin.close(descriptor)

        guard writeSucceeded, closeResult == 0 else {
            throw EllisSyntheticRecoveryError.storageFailure
        }

        recoveredRecord = signed.record
    }

    func recover() throws {
        // Never replace already established in-memory authority
        // with filesystem content during the same service lifetime.
        guard recoveredRecord == nil else {
            throw EllisSyntheticRecoveryError.conflictingRecord
        }

        guard authority != nil else {
            throw EllisSyntheticRecoveryError.missingAuthority
        }

        guard let pin,
              pin.canonicalRecordDigest.count == 32 else {
            throw EllisSyntheticRecoveryError.missingPin
        }

        guard FileManager.default.fileExists(
            atPath: fileURL.path
        ) else {
            throw EllisSyntheticRecoveryError.missingRecord
        }

        let bytes: Data

        do {
            bytes = try Data(contentsOf: fileURL)
        } catch {
            throw EllisSyntheticRecoveryError.storageFailure
        }

        guard let envelope = try?
                JSONDecoder().decode(
                    EllisSyntheticRecoveryEnvelope.self,
                    from: bytes
                ) else {
            throw EllisSyntheticRecoveryError.malformedRecord
        }

        try verify(
            EllisSyntheticSignedProvisioningRecord(
                record: envelope.record,
                signature: envelope.signature
            )
        )

        recoveredRecord = envelope.record
    }

    func validate(
        installationID requestedInstallation: String,
        verifierID: String,
        evidencePublicKey: P256.Signing.PublicKey,
        operation: String
    ) throws {
        guard let record = recoveredRecord else {
            throw EllisSyntheticRecoveryError.missingRecord
        }

        guard requestedInstallation == installationID else {
            throw EllisSyntheticRecoveryError.invalidInstallation
        }

        guard record.verifierID == verifierID,
              record.evidencePublicKey ==
                  evidencePublicKey.rawRepresentation,
              record.permittedOperation == operation else {
            throw EllisSyntheticRecoveryError.conflictingRecord
        }
    }
}
