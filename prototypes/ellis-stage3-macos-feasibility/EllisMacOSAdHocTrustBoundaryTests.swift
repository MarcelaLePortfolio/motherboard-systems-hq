import Foundation
import Security

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Noninteractive ad-hoc signing boundary characterization.

 This test demonstrates that identifier-only requirements are
 insufficient to establish trusted native verifier identity.

 It then checks that a stricter, independently configured
 Apple-issued signing-chain requirement rejects the same fixture.

 The fixture is disposable and ad-hoc signed.
 No authentication, credential enrollment, SQLite integration,
 persistent trust-anchor installation, or deployment occurs.
*/

@main
struct EllisMacOSAdHocTrustBoundaryTests {
    static func main() throws {
        guard CommandLine.arguments.count == 2 else {
            fatalError("Expected disposable executable path")
        }

        let executable = URL(
            fileURLWithPath: CommandLine.arguments[1]
        )

        let identifier = "com.example.ellis.disposable-verifier"

        let boundary = EllisMacOSVerifierIdentityBoundary(
            inspector: EllisMacOSSecurityCodeIdentityInspector()
        )

        let permissivePolicy = EllisMacOSVerifierIdentityPolicy(
            expectedIdentifier: identifier,
            signingRequirement: "identifier \"\(identifier)\""
        )

        try boundary.validate(
            executableURL: executable,
            independentlyConfiguredPolicy: permissivePolicy
        )

        print("PASS: identifier-only requirement accepts ad-hoc fixture")

        let strictPolicy = EllisMacOSVerifierIdentityPolicy(
            expectedIdentifier: identifier,
            signingRequirement:
                "identifier \"\(identifier)\" and anchor apple generic"
        )

        do {
            try boundary.validate(
                executableURL: executable,
                independentlyConfiguredPolicy: strictPolicy
            )

            fatalError(
                "FAIL: ad-hoc fixture accepted under Apple-chain requirement"
            )
        } catch EllisMacOSVerifierIdentityError.invalidCode {
            print("PASS: Apple-chain requirement rejects ad-hoc fixture")
        }

        print("""
        TRUST BOUNDARY CHARACTERIZATION COMPLETE:
        - Identifier-only matching is insufficient.
        - Ad-hoc signing is rejected by the stricter requirement.
        - A genuine trusted Ellis signing identity is NOT established.
        - Production verifier authority remains unproven.
        """)
    }
}
