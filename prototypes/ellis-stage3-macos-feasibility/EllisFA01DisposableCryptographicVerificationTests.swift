import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Disposable cryptographic verification harness.

 Generates ephemeral P-256 signing keys in memory.
 Performs no XPC activation, installation, registration,
 privileged operations, or production trust provisioning.

 This harness tests an isolated verification contract.
 It does not execute the daemon's private verifier.
*/

private struct ProvisioningRecord: Codable {
    let installationID: String
    let permittedOperation: String
}

private struct SignedEnvelope: Codable {
    let record: ProvisioningRecord
    let signatureDER: Data
}

private struct TrustInputs {
    let authority: P256.Signing.PublicKey
    let installationID: String
    let canonicalDigest: Data
}

private enum VerificationError: Error {
    case installationMismatch
    case invalidSignature
    case digestMismatch
}

private enum TestFailure: Error {
    case assertionFailed(String)
}

private func canonicalData(
    _ record: ProvisioningRecord
) throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    return try encoder.encode(record)
}

private func require(
    _ condition: Bool,
    _ message: String
) throws {
    guard condition else {
        throw TestFailure.assertionFailed(message)
    }
}

private func expectRejection(
    _ name: String,
    _ operation: () throws -> Void
) throws {
    var rejected = false

    do {
        try operation()
    } catch {
        rejected = true
    }

    try require(
        rejected,
        "\(name) was unexpectedly accepted"
    )

    print("PASS: \(name)")
}

private enum DisposableVerification {
    static func verify(
        envelopeData: Data,
        trust: TrustInputs
    ) throws -> ProvisioningRecord {
        let envelope = try JSONDecoder().decode(
            SignedEnvelope.self,
            from: envelopeData
        )

        guard envelope.record.installationID ==
                trust.installationID,
              envelope.record.permittedOperation ==
                "validate" else {
            throw VerificationError.installationMismatch
        }

        let canonical = try canonicalData(envelope.record)

        guard let signature =
                try? P256.Signing.ECDSASignature(
                    derRepresentation: envelope.signatureDER
                ),
              trust.authority.isValidSignature(
                    signature,
                    for: canonical
                ) else {
            throw VerificationError.invalidSignature
        }

        guard Data(SHA256.hash(data: canonical)) ==
                trust.canonicalDigest else {
            throw VerificationError.digestMismatch
        }

        return envelope.record
    }
}

private func signedEnvelope(
    record: ProvisioningRecord,
    key: P256.Signing.PrivateKey
) throws -> Data {
    let canonical = try canonicalData(record)
    let signature = try key.signature(for: canonical)

    return try JSONEncoder().encode(
        SignedEnvelope(
            record: record,
            signatureDER: signature.derRepresentation
        )
    )
}

@main
struct EllisFA01DisposableCryptographicVerificationTests {
    static func main() {
        do {
            try run()
            print("FA01_DISPOSABLE_CRYPTOGRAPHIC_TESTS_PASSED")
        } catch {
            fputs(
                "FA01_DISPOSABLE_CRYPTOGRAPHIC_TESTS_FAILED: \(error)\n",
                stderr
            )
            exit(1)
        }
    }

    private static func run() throws {
        let signingKey = P256.Signing.PrivateKey()
        let unrelatedKey = P256.Signing.PrivateKey()

        let record = ProvisioningRecord(
            installationID: "FA01_DISPOSABLE_TEST_INSTALLATION",
            permittedOperation: "validate"
        )

        let canonical = try canonicalData(record)

        let trust = TrustInputs(
            authority: signingKey.publicKey,
            installationID: record.installationID,
            canonicalDigest: Data(
                SHA256.hash(data: canonical)
            )
        )

        let validEnvelope = try signedEnvelope(
            record: record,
            key: signingKey
        )

        let verified = try DisposableVerification.verify(
            envelopeData: validEnvelope,
            trust: trust
        )

        try require(
            verified.installationID == record.installationID &&
            verified.permittedOperation == "validate",
            "Valid signed record was not accepted"
        )

        print("PASS: valid P-256 signature and SHA-256 digest")

        try expectRejection("wrong signing authority") {
            let wrongTrust = TrustInputs(
                authority: unrelatedKey.publicKey,
                installationID: trust.installationID,
                canonicalDigest: trust.canonicalDigest
            )

            _ = try DisposableVerification.verify(
                envelopeData: validEnvelope,
                trust: wrongTrust
            )
        }

        try expectRejection("wrong installation identity") {
            let wrongTrust = TrustInputs(
                authority: trust.authority,
                installationID: "FA01_DIFFERENT_INSTALLATION",
                canonicalDigest: trust.canonicalDigest
            )

            _ = try DisposableVerification.verify(
                envelopeData: validEnvelope,
                trust: wrongTrust
            )
        }

        try expectRejection("incorrect digest pin") {
            let wrongTrust = TrustInputs(
                authority: trust.authority,
                installationID: trust.installationID,
                canonicalDigest: Data(repeating: 0, count: 32)
            )

            _ = try DisposableVerification.verify(
                envelopeData: validEnvelope,
                trust: wrongTrust
            )
        }

        try expectRejection("tampered signed record") {
            let original = try JSONDecoder().decode(
                SignedEnvelope.self,
                from: validEnvelope
            )

            let tampered = SignedEnvelope(
                record: ProvisioningRecord(
                    installationID: record.installationID,
                    permittedOperation: "mutate"
                ),
                signatureDER: original.signatureDER
            )

            _ = try DisposableVerification.verify(
                envelopeData: JSONEncoder().encode(tampered),
                trust: trust
            )
        }

        try expectRejection("tampered signature") {
            let original = try JSONDecoder().decode(
                SignedEnvelope.self,
                from: validEnvelope
            )

            var bytes = original.signatureDER

            try require(
                !bytes.isEmpty,
                "Signature was unexpectedly empty"
            )

            bytes[bytes.count - 1] ^= 0x01

            let tampered = SignedEnvelope(
                record: original.record,
                signatureDER: bytes
            )

            _ = try DisposableVerification.verify(
                envelopeData: JSONEncoder().encode(tampered),
                trust: trust
            )
        }

        try expectRejection("malformed envelope") {
            _ = try DisposableVerification.verify(
                envelopeData: Data("not-json".utf8),
                trust: trust
            )
        }

        try expectRejection(
            "valid signature with unauthorized operation"
        ) {
            let unauthorized = ProvisioningRecord(
                installationID: record.installationID,
                permittedOperation: "mutate"
            )

            let envelope = try signedEnvelope(
                record: unauthorized,
                key: signingKey
            )

            _ = try DisposableVerification.verify(
                envelopeData: envelope,
                trust: trust
            )
        }

        print("PASS: disposable verification without XPC")
    }
}
