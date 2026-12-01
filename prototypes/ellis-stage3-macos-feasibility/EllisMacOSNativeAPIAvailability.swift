import Foundation
import LocalAuthentication
import Security

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Noninteractive native API availability probe.

 This file only references macOS API declarations.
 It does not invoke authentication, request credentials,
 create keys, establish authority, or perform enrollment.

 Successful compilation establishes API availability only.
*/

enum EllisMacOSNativeAPIAvailability {

    static let biometricPolicy:
        LAPolicy = .deviceOwnerAuthenticationWithBiometrics

    static let generalOwnerPolicy:
        LAPolicy = .deviceOwnerAuthentication

    static let authorizationInteractionFlag:
        AuthorizationFlags = [.interactionAllowed]

    static let passwordVerificationEstablished = false

    static let freshTouchIDVerificationEstablished = false

    static let independentTwoFactorProofEstablished = false

    static let operationalAuthorityEstablished = false
}
