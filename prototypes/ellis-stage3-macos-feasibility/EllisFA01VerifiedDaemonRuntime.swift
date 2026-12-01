import Foundation
import CryptoKit

/*
 Ellis Stage 3 / Corridor 17 / FA01

 Disposable, unprivileged daemon prototype.

 The bundled LaunchDaemon invokes this executable without arguments.

 Trusted authority, installation identity, and digest pin must originate
 from an independently established trust source. No such source is
 provisioned by this prototype.

 Until that independent source exists, startup deliberately fails closed
 before constructing or activating an XPC listener.

 The signed provisioning record uses deterministic JSON key ordering
 through JSONEncoder.OutputFormatting.sortedKeys.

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

private struct IndependentTrustInputs {
    let authority: P256.Signing.PublicKey
    let installationID: String
    let canonicalDigest: Data
}

private enum TrustSourceError: Error {
    case notProvisioned
}

private enum IndependentTrustSource {
    static func load() throws -> IndependentTrustInputs {
        throw TrustSourceError.notProvisioned
    }
}

private enum VerificationError: Error {
    case invalidSignature
    case installationMismatch
    case digestMismatch
}

private enum CanonicalProvisioningEncoding {
    static func encode(
        _ record: ProvisioningRecord
    ) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(record)
    }
}

private enum Verification {
    static let recordPath =
        "/Library/Application Support/EllisFA01Feasibility/configuration.json"

    static func load(
        trust: IndependentTrustInputs
    ) throws -> ProvisioningRecord {
        let data = try Data(
            contentsOf: URL(fileURLWithPath: recordPath)
        )

        let envelope = try JSONDecoder().decode(
            SignedEnvelope.self,
            from: data
        )

        guard envelope.record.installationID == trust.installationID,
              envelope.record.permittedOperation == "validate" else {
            throw VerificationError.installationMismatch
        }

        let canonical = try CanonicalProvisioningEncoding.encode(
            envelope.record
        )

        guard let signature = try? P256.Signing.ECDSASignature(
            derRepresentation: envelope.signatureDER
        ),
        trust.authority.isValidSignature(
            signature,
            for: canonical
        ) else {
            throw VerificationError.invalidSignature
        }

        guard Data(SHA256.hash(data: canonical)) ==
                trust.canonicalDigest else {
            throw VerificationError.digestMismatch
        }

        return envelope.record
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
        guard CommandLine.arguments.count == 1 else {
            print("FA01_VERIFIED_DAEMON_USAGE_ERROR")
            exit(2)
        }

        let record: ProvisioningRecord

        do {
            let trust = try IndependentTrustSource.load()
            record = try Verification.load(trust: trust)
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
