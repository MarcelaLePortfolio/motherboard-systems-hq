import Foundation
import CryptoKit

// FA01: isolated, nonproduction architecture prototype.
// All authentication claims are synthetic.
// No macOS authentication APIs, credentials, enrollment,
// persistent keys, or SQLite services are used.

enum EllisSyntheticVerifierError: Error, Equatable {
    case missingTrustAnchor
    case invalidSignature
    case verifierMismatch
    case contextMismatch
    case invalidFactors
    case expiredEvidence
    case replayedChallenge
}

struct EllisSyntheticAuthorizationContext: Codable, Equatable {
    let installationID: String
    let authorizationID: String
    let operationID: String
    let accountID: String
    let challenge: String
}

struct EllisSyntheticEvidencePayload: Codable, Equatable {
    let version: Int
    let verifierID: String
    let context: EllisSyntheticAuthorizationContext
    let passwordVerified: Bool
    let touchIDVerified: Bool
    let issuedAt: Int64
    let expiresAt: Int64
}

struct EllisSyntheticSignedEvidence {
    let payload: EllisSyntheticEvidencePayload
    let signature: Data
}

enum EllisSyntheticCanonicalEncoding {
    static func encode(
        _ payload: EllisSyntheticEvidencePayload
    ) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(payload)
    }
}

// The caller supplies the trusted identity and public key.
// Evidence cannot establish or replace its own trust anchor.
struct EllisSyntheticTrustAnchor {
    let verifierID: String
    let publicKey: P256.Signing.PublicKey
}

struct EllisSyntheticVerifier {
    let verifierID: String
    private let signingKey: P256.Signing.PrivateKey

    init(
        verifierID: String,
        signingKey: P256.Signing.PrivateKey
    ) {
        self.verifierID = verifierID
        self.signingKey = signingKey
    }

    func issueSyntheticEvidence(
        context: EllisSyntheticAuthorizationContext,
        issuedAt: Int64,
        expiresAt: Int64,
        passwordVerified: Bool,
        touchIDVerified: Bool
    ) throws -> EllisSyntheticSignedEvidence {
        let payload = EllisSyntheticEvidencePayload(
            version: 1,
            verifierID: verifierID,
            context: context,
            passwordVerified: passwordVerified,
            touchIDVerified: touchIDVerified,
            issuedAt: issuedAt,
            expiresAt: expiresAt
        )

        let bytes = try EllisSyntheticCanonicalEncoding.encode(payload)
        let signature = try signingKey.signature(for: bytes)

        return EllisSyntheticSignedEvidence(
            payload: payload,
            signature: signature.derRepresentation
        )
    }
}

// This is an in-memory test consumer, not the SQLite verifier.
// A production consumer would need durable, atomic replay control.
final class EllisSyntheticEvidenceConsumer {
    private let anchor: EllisSyntheticTrustAnchor?
    private var consumedChallenges = Set<String>()

    init(anchor: EllisSyntheticTrustAnchor?) {
        self.anchor = anchor
    }

    func verifyAndConsume(
        _ evidence: EllisSyntheticSignedEvidence,
        expected: EllisSyntheticAuthorizationContext,
        now: Int64
    ) throws {
        guard let anchor else {
            throw EllisSyntheticVerifierError.missingTrustAnchor
        }

        let payload = evidence.payload

        guard payload.version == 1,
              payload.verifierID == anchor.verifierID else {
            throw EllisSyntheticVerifierError.verifierMismatch
        }

        guard payload.context == expected,
              !expected.installationID.isEmpty,
              !expected.authorizationID.isEmpty,
              !expected.operationID.isEmpty,
              !expected.accountID.isEmpty,
              !expected.challenge.isEmpty else {
            throw EllisSyntheticVerifierError.contextMismatch
        }

        guard payload.passwordVerified,
              payload.touchIDVerified else {
            throw EllisSyntheticVerifierError.invalidFactors
        }

        guard payload.issuedAt <= now,
              payload.expiresAt > now,
              payload.expiresAt > payload.issuedAt else {
            throw EllisSyntheticVerifierError.expiredEvidence
        }

        let bytes = try EllisSyntheticCanonicalEncoding.encode(payload)

        guard let signature = try? P256.Signing.ECDSASignature(
            derRepresentation: evidence.signature
        ), anchor.publicKey.isValidSignature(signature, for: bytes) else {
            throw EllisSyntheticVerifierError.invalidSignature
        }

        guard !consumedChallenges.contains(expected.challenge) else {
            throw EllisSyntheticVerifierError.replayedChallenge
        }

        consumedChallenges.insert(expected.challenge)
    }
}
