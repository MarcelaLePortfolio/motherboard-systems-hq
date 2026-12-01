import Foundation

@main
struct EllisMacOSOwnerAuthenticationFeasibilityTests {

    static func main() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        func evidence(
            _ factor: EllisMacOSFactor,
            installation: String = "installation-1",
            authorization: String = "authorization-1",
            age: TimeInterval = 10,
            origin: EllisMacOSEvidenceOrigin = .simulated,
            verified: Bool = true
        ) -> EllisMacOSFactorEvidence {
            EllisMacOSFactorEvidence(
                factor: factor,
                installationID: installation,
                authorizationID: authorization,
                verifiedAt: now.addingTimeInterval(-age),
                origin: origin,
                independentlyVerified: verified
            )
        }

        func evaluate(
            _ password: EllisMacOSFactorEvidence?,
            _ touchID: EllisMacOSFactorEvidence?,
            installation: String = "installation-1",
            authorization: String = "authorization-1"
        ) -> EllisMacOSFeasibilityDecision {
            EllisMacOSOwnerAuthenticationFeasibility.evaluateSimulation(
                password: password,
                touchID: touchID,
                installationID: installation,
                authorizationID: authorization,
                now: now
            )
        }

        var passed = 0

        func check(
            _ name: String,
            _ actual: EllisMacOSFeasibilityDecision,
            _ expected: EllisMacOSFeasibilityDecision
        ) {
            guard actual == expected else {
                fatalError("FAILED: \(name)")
            }

            passed += 1
            print("PASS: \(name)")
        }

        let password = evidence(.password)
        let touchID = evidence(.touchID)

        check(
            "two fresh simulated factors",
            evaluate(password, touchID),
            .structurallyEligibleSimulation
        )

        check(
            "missing password",
            evaluate(nil, touchID),
            .rejected
        )

        check(
            "missing Touch ID",
            evaluate(password, nil),
            .rejected
        )

        check(
            "password cannot substitute for Touch ID",
            evaluate(password, evidence(.password)),
            .rejected
        )

        check(
            "Touch ID cannot substitute for password",
            evaluate(evidence(.touchID), touchID),
            .rejected
        )

        check(
            "stale Touch ID",
            evaluate(password, evidence(.touchID, age: 121)),
            .rejected
        )

        check(
            "stale password",
            evaluate(evidence(.password, age: 121), touchID),
            .rejected
        )

        check(
            "future-dated evidence",
            evaluate(password, evidence(.touchID, age: -1)),
            .rejected
        )

        check(
            "installation substitution",
            evaluate(
                password,
                evidence(.touchID, installation: "installation-2")
            ),
            .rejected
        )

        check(
            "authorization substitution",
            evaluate(
                password,
                evidence(.touchID, authorization: "authorization-2")
            ),
            .rejected
        )

        check(
            "unverified password",
            evaluate(evidence(.password, verified: false), touchID),
            .rejected
        )

        check(
            "unverified Touch ID",
            evaluate(password, evidence(.touchID, verified: false)),
            .rejected
        )

        check(
            "external evidence cannot be trusted by simulation",
            evaluate(
                password,
                evidence(
                    .touchID,
                    origin: .trustedExternalVerifier
                )
            ),
            .rejected
        )

        check(
            "empty installation identity",
            evaluate(password, touchID, installation: ""),
            .rejected
        )

        check(
            "empty authorization identity",
            evaluate(password, touchID, authorization: ""),
            .rejected
        )

        print("RESULT: \(passed) simulation tests passed")
        print("NO LIVE AUTHENTICATION PERFORMED")
        print("NO OPERATIONAL AUTHORITY ESTABLISHED")
    }
}
