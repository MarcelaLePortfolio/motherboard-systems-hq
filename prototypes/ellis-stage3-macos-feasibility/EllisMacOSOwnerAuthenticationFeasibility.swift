import Foundation

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Isolated, nonproduction macOS authentication feasibility contract.

 No LocalAuthentication invocation.
 No password collection.
 No Touch ID prompt.
 No Secure Enclave or Keychain operations.
 No credential enrollment or trusted-key publication.
 No SQLite or production integration.

 This contract models independently supplied evidence.

 IMPORTANT:
 A successful macOS LocalAuthentication callback does not, by itself,
 establish that both a password and fresh Touch ID were verified.

 This prototype never converts an application-controlled boolean into
 trusted owner authority.
*/

enum EllisMacOSFactor: String {
    case password
    case touchID
}

enum EllisMacOSEvidenceOrigin: String {
    case simulated
    case trustedExternalVerifier
}

struct EllisMacOSFactorEvidence {
    let factor: EllisMacOSFactor
    let installationID: String
    let authorizationID: String
    let verifiedAt: Date
    let origin: EllisMacOSEvidenceOrigin
    let independentlyVerified: Bool
}

enum EllisMacOSFeasibilityDecision: Equatable {
    case structurallyEligibleSimulation
    case rejected
}

enum EllisMacOSOwnerAuthenticationFeasibility {

    static let maximumEvidenceAge: TimeInterval = 120

    /*
     Simulation-only evaluation.

     This result is not an authorization token and must never be
     consumed by the operational owner-bootstrap verifier.

     The trustedExternalVerifier origin is deliberately rejected here.
     Production evidence validation requires a separately authorized,
     cryptographically grounded integration.
    */
    static func evaluateSimulation(
        password: EllisMacOSFactorEvidence?,
        touchID: EllisMacOSFactorEvidence?,
        installationID: String,
        authorizationID: String,
        now: Date
    ) -> EllisMacOSFeasibilityDecision {

        guard
            !installationID.isEmpty,
            !authorizationID.isEmpty,
            let password,
            let touchID,
            password.factor == .password,
            touchID.factor == .touchID,
            password.origin == .simulated,
            touchID.origin == .simulated,
            password.independentlyVerified,
            touchID.independentlyVerified,
            password.installationID == installationID,
            touchID.installationID == installationID,
            password.authorizationID == authorizationID,
            touchID.authorizationID == authorizationID
        else {
            return .rejected
        }

        for evidence in [password, touchID] {
            let age = now.timeIntervalSince(evidence.verifiedAt)

            guard
                age >= 0,
                age <= maximumEvidenceAge
            else {
                return .rejected
            }
        }

        return .structurallyEligibleSimulation
    }
}

/*
 macOS API feasibility findings:

 1. LocalAuthentication provides biometric-only policy evaluation
    through deviceOwnerAuthenticationWithBiometrics.

 2. deviceOwnerAuthentication may permit different authentication
    methods and cannot alone establish that both factors occurred.

 3. A fresh LAContext and disabled biometric reuse are relevant
    controls for a future Touch ID implementation.

 4. A successful evaluatePolicy result is application-observed
    authentication success, not independent cryptographic proof
    of both password and biometric verification.

 5. This prototype does not implement password verification.

 6. Actual macOS API behavior, hardware availability, and
    independently verifiable evidence remain untested.

 7. Operational trust establishment remains prohibited.
*/
