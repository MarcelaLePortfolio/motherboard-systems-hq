import Foundation

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Disposable, unprivileged daemon-runtime prototype.

 This prototype:
 - Compiles as a standalone macOS executable.
 - Provides an NSXPCListener Mach-service entry point.
 - Uses an operating-system code-signing requirement for clients.
 - Rejects mutation requests.
 - Fails closed when independently supplied configuration is absent,
   malformed, or inconsistent.
 - Never creates or modifies authoritative configuration.

 Explicit exclusions:
 - No privileged execution.
 - No SMAppService registration.
 - No launchctl bootstrap.
 - No installation into system directories.
 - No notarization.
 - No production authority provisioning.
 - No claim of OS-protected persistent configuration.
 - No G4 or G5 advancement.

 The expected installation identity, authority public key, and
 configuration digest are supplied independently through a local
 test-only configuration file.

 This prototype does not establish that the file is OS-protected.
*/

@objc protocol EllisFA01DisposableDaemonProtocol {
    func validate(
        _ value: String,
        withReply reply: @escaping (Bool) -> Void
    )

    func requestMutation(
        _ value: String,
        withReply reply: @escaping (Bool) -> Void
    )
}

private struct EllisFA01DisposableConfiguration: Decodable {
    let installationID: String
    let authorityPublicKey: String
    let configurationDigest: String
}

private enum EllisFA01DisposableConfigurationLoader {
    static func load(
        from path: String
    ) throws -> EllisFA01DisposableConfiguration {
        let url = URL(fileURLWithPath: path)

        let data = try Data(contentsOf: url)

        let configuration = try JSONDecoder().decode(
            EllisFA01DisposableConfiguration.self,
            from: data
        )

        guard !configuration.installationID.isEmpty,
              !configuration.authorityPublicKey.isEmpty,
              configuration.configurationDigest.count == 64,
              configuration.configurationDigest.unicodeScalars.allSatisfy({
                  CharacterSet(charactersIn: "0123456789abcdef")
                      .contains($0)
              }) else {
            throw NSError(
                domain: "EllisFA01DisposableConfiguration",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Missing or malformed configuration fields"
                ]
            )
        }

        return configuration
    }
}

private final class EllisFA01DisposableDaemonService:
    NSObject, EllisFA01DisposableDaemonProtocol {

    private let configuration: EllisFA01DisposableConfiguration

    init(configuration: EllisFA01DisposableConfiguration) {
        self.configuration = configuration
    }

    func validate(
        _ value: String,
        withReply reply: @escaping (Bool) -> Void
    ) {
        reply(value == configuration.installationID)
    }

    func requestMutation(
        _ value: String,
        withReply reply: @escaping (Bool) -> Void
    ) {
        reply(false)
    }
}

private final class EllisFA01DisposableDaemonDelegate:
    NSObject, NSXPCListenerDelegate {

    private let service: EllisFA01DisposableDaemonService

    init(service: EllisFA01DisposableDaemonService) {
        self.service = service
    }

    func listener(
        _ listener: NSXPCListener,
        shouldAcceptNewConnection connection: NSXPCConnection
    ) -> Bool {
        connection.exportedInterface = NSXPCInterface(
            with: EllisFA01DisposableDaemonProtocol.self
        )

        connection.exportedObject = service
        connection.resume()

        return true
    }
}

@main
struct EllisFA01DisposableDaemonRuntime {
    private static let serviceName =
        "com.ellis.fa01.feasibility"

    private static let authorizedClientRequirement =
        "identifier \"com.ellis.fa01.disposable.client.allowed\""

    static func main() {
        guard CommandLine.arguments.count == 3,
              CommandLine.arguments[1] == "server" else {
            print("FA01_DISPOSABLE_DAEMON_USAGE_ERROR")
            exit(2)
        }

        let configurationPath = CommandLine.arguments[2]

        let configuration: EllisFA01DisposableConfiguration

        do {
            configuration = try
                EllisFA01DisposableConfigurationLoader.load(
                    from: configurationPath
                )
        } catch {
            print("FA01_DISPOSABLE_DAEMON_FAIL_CLOSED")
            exit(1)
        }

        let service = EllisFA01DisposableDaemonService(
            configuration: configuration
        )

        let delegate = EllisFA01DisposableDaemonDelegate(
            service: service
        )

        let listener = NSXPCListener(
            machServiceName: serviceName
        )

        listener.setConnectionCodeSigningRequirement(
            authorizedClientRequirement
        )

        listener.delegate = delegate
        listener.activate()

        print("FA01_DISPOSABLE_DAEMON_LISTENER_ACTIVATED")
        print("FA01_PRIVILEGED_INSTALLATION_NOT_ATTEMPTED")
        print("FA01_OS_PROTECTED_CONFIGURATION_NOT_ESTABLISHED")

        fflush(stdout)

        withExtendedLifetime(delegate) {
            RunLoop.current.run()
        }

        fatalError("FA01 disposable daemon run loop exited")
    }
}
