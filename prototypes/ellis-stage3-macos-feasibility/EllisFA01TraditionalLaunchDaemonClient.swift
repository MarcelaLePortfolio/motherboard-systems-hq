import Foundation

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Disposable traditional system LaunchDaemon Mach/XPC client.

 This client is isolated from the existing SMAppService client.

 Scope:
 - Synthetic PING/PONG compatibility only.
 - Connect to the privileged system Mach bootstrap.
 - No installation or service lifecycle operations.
 - No production trust or protected configuration.
 - No privileged business operations.

 Authentication limitations:
 - The daemon's identifier-only signing requirement remains unresolved.
 - This client does not establish an authorized signing identity.
 - Successful communication must not be represented as production trust.
 - Actual runtime authentication remains unverified.

 Execution requires separate explicit authorization.
*/

@objc protocol EllisFA01TraditionalSmokeTestProtocol {
    func ping(
        _ message: String,
        withReply reply: @escaping (String) -> Void
    )
}

@main
struct EllisFA01TraditionalLaunchDaemonClient {

    static let machService =
        "com.ellis.fa01.smoketest.mach"

    static func main() {

        guard CommandLine.arguments.count == 2 else {
            print("FA01_TRADITIONAL_CLIENT_NO_ACTION")
            print("FA01_XPC_CONNECTION_NOT_ATTEMPTED")
            return
        }

        switch CommandLine.arguments[1] {

        case "connect":
            performCompatibilityRequest()

        default:
            print("FA01_TRADITIONAL_CLIENT_UNKNOWN_ACTION")
            exit(2)
        }
    }

    private static func performCompatibilityRequest() {

        let connection = NSXPCConnection(
            machServiceName: machService,
            options: .privileged
        )

        connection.remoteObjectInterface = NSXPCInterface(
            with: EllisFA01TraditionalSmokeTestProtocol.self
        )

        let completion = DispatchSemaphore(value: 0)

        var response: String?
        var connectionError: Error?

        connection.resume()

        let proxy = connection.remoteObjectProxyWithErrorHandler {
            error in
            connectionError = error
            completion.signal()
        }

        guard let service =
            proxy as? EllisFA01TraditionalSmokeTestProtocol
        else {
            print("FA01_XPC_PROXY_UNAVAILABLE")
            connection.invalidate()
            exit(1)
        }

        service.ping("FA01_COMPATIBILITY_PING") {
            value in
            response = value
            completion.signal()
        }

        let result = completion.wait(
            timeout: .now() + 10
        )

        connection.invalidate()

        guard result == .success else {
            print("FA01_XPC_TIMEOUT")
            exit(1)
        }

        if let error = connectionError {
            print("FA01_XPC_CONNECTION_ERROR: \(error)")
            exit(1)
        }

        guard response == "FA01_COMPATIBILITY_PONG" else {
            print("FA01_XPC_RESPONSE_REJECTED")
            exit(1)
        }

        print("FA01_TRADITIONAL_XPC_COMPATIBILITY_VERIFIED")
        print("FA01_PRODUCTION_AUTHENTICATION_NOT_ESTABLISHED")
    }
}
