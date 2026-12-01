import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Disposable, unprivileged, cryptographically verified daemon prototype.

 Trusted inputs are supplied independently through command-line arguments
 by the disposable test harness. The requesting XPC client cannot supply
 or modify the authority, installation identifier, or digest pin.

 This does not establish OS-protected storage, privileged execution,
 notarization, registration, or production trust isolation.
*/

@objc protocol EllisFA01VerifiedDaemonProtocol {
    func validate(
        _ installationID: String,
        withReply reply: @escaping (Bool) -> Void
    )

    func requestMutation(
        _ value: String,
        withReply reply: @escaping (Bool) -> Void
    )
}

private struct ProvisioningRecord: Codable {
    let installationID: String
    let permittedOperation: String
}

private struct SignedEnvelope: Codable {
    let record: ProvisioningRecord
    let signatureDER: Data
}

private enum VerificationError: Error {
    case invalidArguments
    case invalidAuthority
    case invalidDigest
    case invalidRecord
    case invalidSignature
    case installationMismatch
    case digestMismatch
}

private enum Verification {
    static func load(
        recordPath: String,
        authorityHex: String,
        installationID: String,
        digestHex: String
    ) throws -> ProvisioningRecord {
        guard !installationID.isEmpty,
              let authorityData = Data(hex: authorityHex),
              let authority = try? P256.Signing.PublicKey(
                  rawRepresentation: authorityData
              ) else {
            throw VerificationError.invalidAuthority
        }

        guard let pinnedDigest = Data(hex: digestHex),
              pinnedDigest.count == 32 else {
            throw VerificationError.invalidDigest
        }

        let data = try Data(
            contentsOf: URL(fileURLWithPath: recordPath)
        )

        let envelope = try JSONDecoder().decode(
            SignedEnvelope.self,
            from: data
        )

        guard envelope.record.installationID == installationID,
              !envelope.record.permittedOperation.isEmpty else {
            throw VerificationError.installationMismatch
        }

        let canonical = try JSONEncoder().encode(envelope.record)

        guard let signature = try? P256.Signing.ECDSASignature(
            derRepresentation: envelope.signatureDER
        ),
        authority.isValidSignature(
            signature,
            for: canonical
        ) else {
            throw VerificationError.invalidSignature
        }

        let actualDigest = Data(SHA256.hash(data: canonical))

        guard actualDigest == pinnedDigest else {
            throw VerificationError.digestMismatch
        }

        return envelope.record
    }
}

private extension Data {
    init?(hex: String) {
        guard hex.count.isMultiple(of: 2),
              !hex.isEmpty,
              hex.unicodeScalars.allSatisfy({
                  CharacterSet(charactersIn: "0123456789abcdef")
                      .contains($0)
              }) else {
            return nil
        }

        var bytes = [UInt8]()
        bytes.reserveCapacity(hex.count / 2)

        var index = hex.startIndex

        while index < hex.endIndex {
            let next = hex.index(index, offsetBy: 2)

            guard let byte = UInt8(hex[index..<next], radix: 16) else {
                return nil
            }

            bytes.append(byte)
            index = next
        }

        self = Data(bytes)
    }
}

private final class VerifiedService:
    NSObject, EllisFA01VerifiedDaemonProtocol {

    private let record: ProvisioningRecord

    init(record: ProvisioningRecord) {
        self.record = record
    }

    func validate(
        _ installationID: String,
        withReply reply: @escaping (Bool) -> Void
    ) {
        reply(
            installationID == record.installationID &&
            record.permittedOperation == "validate"
        )
    }

    func requestMutation(
        _ value: String,
        withReply reply: @escaping (Bool) -> Void
    ) {
        reply(false)
    }
}

private final class VerifiedDelegate:
    NSObject, NSXPCListenerDelegate {

    private let service: VerifiedService

    init(service: VerifiedService) {
        self.service = service
    }

    func listener(
        _ listener: NSXPCListener,
        shouldAcceptNewConnection connection: NSXPCConnection
    ) -> Bool {
        connection.exportedInterface = NSXPCInterface(
            with: EllisFA01VerifiedDaemonProtocol.self
        )

        connection.exportedObject = service
        connection.resume()

        return true
    }
}

@main
struct EllisFA01VerifiedDaemonRuntime {
    static func main() {
        guard CommandLine.arguments.count == 6,
              CommandLine.arguments[1] == "server" else {
            print("FA01_VERIFIED_DAEMON_USAGE_ERROR")
            exit(2)
        }

        let record: ProvisioningRecord

        do {
            record = try Verification.load(
                recordPath: CommandLine.arguments[2],
                authorityHex: CommandLine.arguments[3],
                installationID: CommandLine.arguments[4],
                digestHex: CommandLine.arguments[5]
            )
        } catch {
            print("FA01_VERIFIED_DAEMON_FAIL_CLOSED")
            exit(1)
        }

        let service = VerifiedService(record: record)
        let delegate = VerifiedDelegate(service: service)

        let listener = NSXPCListener(
            machServiceName: "com.ellis.fa01.feasibility"
        )

        listener.setConnectionCodeSigningRequirement(
            "identifier \"com.ellis.fa01.disposable.client.allowed\""
        )

        listener.delegate = delegate
        listener.activate()

        print("FA01_VERIFIED_DAEMON_LISTENER_ACTIVATED")
        print("FA01_PRIVILEGED_INSTALLATION_NOT_ATTEMPTED")
        print("FA01_OS_PROTECTED_CONFIGURATION_NOT_ESTABLISHED")
        fflush(stdout)

        withExtendedLifetime(delegate) {
            RunLoop.current.run()
        }
    }
}
