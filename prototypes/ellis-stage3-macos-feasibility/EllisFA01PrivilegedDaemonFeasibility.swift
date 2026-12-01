import Foundation
import ServiceManagement

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Disposable privileged-daemon packaging feasibility probe.

 Scope:
 - Compile a native macOS executable.
 - Confirm ServiceManagement daemon API availability.
 - Validate a synthetic LaunchDaemon plist.
 - Assemble a disposable, uninstalled application bundle.
 - Perform local code-signing checks.

 Explicit exclusions:
 - No privileged installation.
 - No SMAppService registration.
 - No launchctl bootstrap.
 - No administrator approval request.
 - No production credentials.
 - No operational trust authority.
 - No protected configuration provisioning.

 A successful build does not establish macOS-enforced trust isolation.
*/

@main
struct EllisFA01PrivilegedDaemonFeasibility {
    static func main() {
        guard #available(macOS 13.0, *) else {
            print("FA01_SERVICE_MANAGEMENT_UNAVAILABLE")
            exit(1)
        }

        let service = SMAppService.daemon(
            plistName: "com.ellis.fa01.feasibility.plist"
        )

        _ = service

        print("FA01_SERVICE_MANAGEMENT_DAEMON_API_COMPILED")
        print("FA01_REGISTRATION_NOT_ATTEMPTED")
        print("FA01_PRIVILEGED_INSTALLATION_NOT_ATTEMPTED")
        print("FA01_OS_PROTECTED_CONFIGURATION_NOT_ESTABLISHED")
    }
}
