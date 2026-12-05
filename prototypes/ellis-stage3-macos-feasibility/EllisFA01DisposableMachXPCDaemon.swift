import Foundation

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Disposable Mach/XPC compatibility daemon.

 Purpose:
 - Establish a disposable Mach-service listener.
 - Apply a signed-peer code-signing requirement before listener activation.
 - Accept a narrowly defined synthetic XPC request.
 - Return a fixed, non-sensitive compatibility response.
 - Preserve the selected SMAppService bundled-LaunchDaemon architecture.

 Exclusions:
 - No production trust.
 - No owner authority.
 - No protected configuration.
 - No filesystem mutation.
 - No credential provisioning.
 - No privileged operations.
 - No production service integration.

 This source must not be installed or registered without
 separate explicit authorization.

 Security limitations:
 - The identifier-only requirement is a compatibility-test constraint,
   not a complete production client-authentication policy.
 - The test client has not been signed or operationally authenticated.
 - Actual OS enforcement and unauthorized-client rejection remain untested.
 - Static compilation does not establish operational compatibility.
*/

@objc protocol EllisFA01SmokeTestProtocol {
    func ping(
        _ message: String,
        withReply reply: @escaping (String) -> Void
    )
}

final class EllisFA01SmokeTestService:
    NSObject, EllisFA01SmokeTestProtocol {

    func ping(
        _ message: String,
        withReply reply: @escaping (String) -> Void
    ) {
        guard message == "FA01_COMPATIBILITY_PING" else {
            reply("FA01_INVALID_REQUEST")
            return
        }

        reply("FA01_COMPATIBILITY_PONG")
    }
}

final class EllisFA01SmokeTestDelegate:
    NSObject, NSXPCListenerDelegate {

    private let service = EllisFA01SmokeTestService()
    private let delegateEntryLock = NSLock()
    private var delegateEntryCount: UInt64 = 0

    func logInitialDelegateEntryCount() {
        logDelegateEntries(increment: false)
    }

    private func logDelegateEntries(increment: Bool) {
        delegateEntryLock.lock()
        defer { delegateEntryLock.unlock() }

        if increment {
            delegateEntryCount += 1
        }

        print("FA01_DELEGATE_ENTRY_COUNT=\(delegateEntryCount) PID=\(ProcessInfo.processInfo.processIdentifier)")
        fflush(stdout)
    }

    func listener(
        _ listener: NSXPCListener,
        shouldAcceptNewConnection connection: NSXPCConnection
    ) -> Bool {
        logDelegateEntries(increment: true)

        connection.exportedInterface = NSXPCInterface(
            with: EllisFA01SmokeTestProtocol.self
        )

        connection.exportedObject = service
        connection.resume()

        return true
    }
}

@main
struct EllisFA01DisposableMachXPCDaemon {

    static let machService =
        "com.ellis.fa01.smoketest.mach"

    static let authorizedClientRequirement =
        "identifier \"com.ellis.fa01.smoketest.client\""

    static func main() {
        guard CommandLine.arguments.count == 1 else {
            print("FA01_DAEMON_ARGUMENT_REJECTED")
            exit(2)
        }

        let delegate = EllisFA01SmokeTestDelegate()

        let listener = NSXPCListener(
            machServiceName: machService
        )

        listener.setConnectionCodeSigningRequirement(
            authorizedClientRequirement
        )

        listener.delegate = delegate
        delegate.logInitialDelegateEntryCount()
        listener.activate()

        print("FA01_DISPOSABLE_MACH_LISTENER_ACTIVATED")
        print("FA01_SIGNED_PEER_REQUIREMENT_CONFIGURED")
        print("FA01_SIGNED_PEER_ENFORCEMENT_NOT_YET_TESTED")
        print("FA01_PRODUCTION_TRUST_NOT_ACCESSED")
        print("FA01_PRIVILEGED_OPERATIONS_NOT_IMPLEMENTED")

        fflush(stdout)

        withExtendedLifetime(delegate) {
            RunLoop.current.run()
        }
    }
}
