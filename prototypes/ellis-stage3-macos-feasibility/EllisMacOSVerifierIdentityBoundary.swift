import Foundation
import Security

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Isolated, nonproduction macOS verifier identity boundary.

 This implementation inspects code-signing identity only.
 It does not authenticate an owner, request credentials,
 invoke Touch ID, enroll keys, issue authorization evidence,
 integrate SQLite, or establish operational authority.

 The trusted requirement must originate outside the verifier.
 A caller-provided requirement is not inherently trustworthy.
*/

enum EllisMacOSVerifierIdentityError: Error, Equatable {
    case missingPolicy
    case invalidPolicy
    case invalidCode
    case identityMismatch
}

struct EllisMacOSVerifierIdentityPolicy {
    let expectedIdentifier: String
    let signingRequirement: String
}

protocol EllisMacOSCodeIdentityInspecting {
    func inspect(
        executableURL: URL,
        requirement: String
    ) throws -> String
}

struct EllisMacOSSecurityCodeIdentityInspector:
    EllisMacOSCodeIdentityInspecting {

    func inspect(
        executableURL: URL,
        requirement: String
    ) throws -> String {
        var staticCode: SecStaticCode?

        let createStatus = SecStaticCodeCreateWithPath(
            executableURL as CFURL,
            [],
            &staticCode
        )

        guard createStatus == errSecSuccess,
              let staticCode else {
            throw EllisMacOSVerifierIdentityError.invalidCode
        }

        var requirementRef: SecRequirement?

        let requirementStatus = SecRequirementCreateWithString(
            requirement as CFString,
            [],
            &requirementRef
        )

        guard requirementStatus == errSecSuccess,
              let requirementRef else {
            throw EllisMacOSVerifierIdentityError.invalidPolicy
        }

        let validityStatus = SecStaticCodeCheckValidity(
            staticCode,
            SecCSFlags(rawValue: kSecCSStrictValidate),
            requirementRef
        )

        guard validityStatus == errSecSuccess else {
            throw EllisMacOSVerifierIdentityError.invalidCode
        }

        var signingInformation: CFDictionary?

        let informationStatus = SecCodeCopySigningInformation(
            staticCode,
            SecCSFlags(rawValue: kSecCSSigningInformation),
            &signingInformation
        )

        guard informationStatus == errSecSuccess,
              let information = signingInformation as? [String: Any],
              let identifier = information[
                kSecCodeInfoIdentifier as String
              ] as? String,
              !identifier.isEmpty else {
            throw EllisMacOSVerifierIdentityError.invalidCode
        }

        return identifier
    }
}

struct EllisMacOSVerifierIdentityBoundary {
    private let inspector: any EllisMacOSCodeIdentityInspecting

    init(inspector: any EllisMacOSCodeIdentityInspecting) {
        self.inspector = inspector
    }

    func validate(
        executableURL: URL,
        independentlyConfiguredPolicy: EllisMacOSVerifierIdentityPolicy?
    ) throws {
        guard let policy = independentlyConfiguredPolicy else {
            throw EllisMacOSVerifierIdentityError.missingPolicy
        }

        let identifier = policy.expectedIdentifier
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let requirement = policy.signingRequirement
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !identifier.isEmpty,
              !requirement.isEmpty else {
            throw EllisMacOSVerifierIdentityError.invalidPolicy
        }

        let observedIdentifier = try inspector.inspect(
            executableURL: executableURL,
            requirement: requirement
        )

        guard observedIdentifier == identifier else {
            throw EllisMacOSVerifierIdentityError.identityMismatch
        }
    }
}
