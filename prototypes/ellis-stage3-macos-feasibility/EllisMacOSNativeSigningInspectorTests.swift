import Foundation
import Security

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Noninteractive native code-signing inspector tests.

 The executable under inspection is a disposable test fixture.
 The signing requirement is independently supplied by this test.
 Ad-hoc signatures do not establish production verifier authority.

 No password authentication, Touch ID, credential enrollment,
 SQLite integration, or deployment is performed.
*/

@main
struct EllisMacOSNativeSigningInspectorTests {
    static var passed = 0

    static func expect(
        _ condition: @autoclosure () -> Bool,
        _ name: String
    ) {
        guard condition() else {
            fatalError("FAIL: \(name)")
        }

        passed += 1
        print("PASS: \(name)")
    }

    static func rejects(
        _ name: String,
        _ operation: () throws -> Void
    ) {
        do {
            try operation()
            fatalError("FAIL: \(name) unexpectedly accepted")
        } catch {
            passed += 1
            print("PASS: \(name)")
        }
    }

    static func main() throws {
        guard CommandLine.arguments.count == 2 else {
            fatalError("Expected disposable signed executable path")
        }

        let executable = URL(
            fileURLWithPath: CommandLine.arguments[1]
        )

        let identifier = "com.example.ellis.disposable-verifier"

        // This policy is supplied independently of the fixture.
        // It is not discovered from the executable being inspected.
        let policy = EllisMacOSVerifierIdentityPolicy(
            expectedIdentifier: identifier,
            signingRequirement: "identifier \"\(identifier)\""
        )

        let boundary = EllisMacOSVerifierIdentityBoundary(
            inspector: EllisMacOSSecurityCodeIdentityInspector()
        )

        try boundary.validate(
            executableURL: executable,
            independentlyConfiguredPolicy: policy
        )

        expect(true, "native inspector accepts matching signed fixture")

        rejects("native inspector rejects wrong identifier") {
            try boundary.validate(
                executableURL: executable,
                independentlyConfiguredPolicy:
                    EllisMacOSVerifierIdentityPolicy(
                        expectedIdentifier: "com.example.ellis.wrong",
                        signingRequirement:
                            "identifier \"com.example.ellis.wrong\""
                    )
            )
        }

        rejects("native inspector rejects malformed requirement") {
            try boundary.validate(
                executableURL: executable,
                independentlyConfiguredPolicy:
                    EllisMacOSVerifierIdentityPolicy(
                        expectedIdentifier: identifier,
                        signingRequirement: "this is not a valid requirement !!!"
                    )
            )
        }

        rejects("native inspector rejects missing executable") {
            try boundary.validate(
                executableURL: URL(
                    fileURLWithPath:
                        "/nonexistent/ellis-verifier-fixture"
                ),
                independentlyConfiguredPolicy: policy
            )
        }

        print("ALL \(passed) NATIVE SIGNING ASSERTIONS PASSED")
    }
}
