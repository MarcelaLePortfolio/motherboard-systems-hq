import Foundation

/*
 Synthetic identity-inspector tests.

 No live authentication or credential access.
 No executable signing or trust-anchor installation.
*/

struct EllisMockCodeIdentityInspector:
    EllisMacOSCodeIdentityInspecting {

    let identifier: String?
    let error: EllisMacOSVerifierIdentityError?

    func inspect(
        executableURL: URL,
        requirement: String
    ) throws -> String {
        if let error {
            throw error
        }

        guard let identifier else {
            throw EllisMacOSVerifierIdentityError.invalidCode
        }

        return identifier
    }
}

@main
struct EllisMacOSVerifierIdentityBoundaryTests {
    static var passed = 0

    static func expectRejection(
        _ expected: EllisMacOSVerifierIdentityError,
        name: String,
        operation: () throws -> Void
    ) {
        do {
            try operation()
            fatalError("FAIL: \(name)")
        } catch let error as EllisMacOSVerifierIdentityError {
            guard error == expected else {
                fatalError("FAIL: \(name): \(error)")
            }
            passed += 1
            print("PASS: \(name)")
        } catch {
            fatalError("FAIL: \(name): \(error)")
        }
    }

    static func main() throws {
        let executable = URL(fileURLWithPath: "/nonexistent/synthetic-verifier")

        let policy = EllisMacOSVerifierIdentityPolicy(
            expectedIdentifier: "com.example.ellis.synthetic-verifier",
            signingRequirement:
                "identifier \"com.example.ellis.synthetic-verifier\""
        )

        let accepted = EllisMacOSVerifierIdentityBoundary(
            inspector: EllisMockCodeIdentityInspector(
                identifier: policy.expectedIdentifier,
                error: nil
            )
        )

        try accepted.validate(
            executableURL: executable,
            independentlyConfiguredPolicy: policy
        )

        passed += 1
        print("PASS: matching synthetic identity and supplied policy")

        expectRejection(.missingPolicy, name: "missing policy rejected") {
            try accepted.validate(
                executableURL: executable,
                independentlyConfiguredPolicy: nil
            )
        }

        expectRejection(.invalidPolicy, name: "empty identifier rejected") {
            try accepted.validate(
                executableURL: executable,
                independentlyConfiguredPolicy:
                    EllisMacOSVerifierIdentityPolicy(
                        expectedIdentifier: "",
                        signingRequirement: policy.signingRequirement
                    )
            )
        }

        expectRejection(.invalidPolicy, name: "empty requirement rejected") {
            try accepted.validate(
                executableURL: executable,
                independentlyConfiguredPolicy:
                    EllisMacOSVerifierIdentityPolicy(
                        expectedIdentifier: policy.expectedIdentifier,
                        signingRequirement: ""
                    )
            )
        }

        let mismatched = EllisMacOSVerifierIdentityBoundary(
            inspector: EllisMockCodeIdentityInspector(
                identifier: "com.example.untrusted",
                error: nil
            )
        )

        expectRejection(.identityMismatch, name: "identifier mismatch rejected") {
            try mismatched.validate(
                executableURL: executable,
                independentlyConfiguredPolicy: policy
            )
        }

        let invalidCode = EllisMacOSVerifierIdentityBoundary(
            inspector: EllisMockCodeIdentityInspector(
                identifier: nil,
                error: .invalidCode
            )
        )

        expectRejection(.invalidCode, name: "invalid code rejected") {
            try invalidCode.validate(
                executableURL: executable,
                independentlyConfiguredPolicy: policy
            )
        }

        let invalidRequirement = EllisMacOSVerifierIdentityBoundary(
            inspector: EllisMockCodeIdentityInspector(
                identifier: nil,
                error: .invalidPolicy
            )
        )

        expectRejection(.invalidPolicy, name: "invalid requirement rejected") {
            try invalidRequirement.validate(
                executableURL: executable,
                independentlyConfiguredPolicy: policy
            )
        }

        print("ALL \(passed) IDENTITY BOUNDARY ASSERTIONS PASSED")
    }
}
