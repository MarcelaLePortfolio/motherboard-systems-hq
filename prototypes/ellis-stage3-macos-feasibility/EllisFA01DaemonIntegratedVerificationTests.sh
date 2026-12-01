#!/usr/bin/env bash
set -euo pipefail

SOURCE="$(cd "$(dirname "$0")" && pwd)/EllisFA01VerifiedDaemonRuntime.swift"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export FA01_TEST_SOURCE="$SOURCE"
export FA01_TEST_OUTPUT="$TMP/Integrated.swift"
export FA01_TEST_RECORD="$TMP/configuration.json"

python3 - << 'PY'
import os
from pathlib import Path

source = Path(os.environ["FA01_TEST_SOURCE"]).read_text()

old_entry = "@main\nstruct EllisFA01VerifiedDaemonRuntime"
new_entry = "struct EllisFA01VerifiedDaemonRuntime"

assert source.count(old_entry) == 1
source = source.replace(old_entry, new_entry)

old_path = (
    '"/Library/Application Support/'
    'EllisFA01Feasibility/configuration.json"'
)

new_path = '"' + os.environ["FA01_TEST_RECORD"] + '"'

assert source.count(old_path) == 1
source = source.replace(old_path, new_path)

Path(os.environ["FA01_TEST_OUTPUT"]).write_text(source)
PY

cat >> "$TMP/Integrated.swift" << 'SWIFT'

private enum IntegratedTestError: Error {
    case unexpectedAcceptance(String)
    case unexpectedRejection(String)
}

private func canonical(
    _ record: ProvisioningRecord
) throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    return try encoder.encode(record)
}

private func fixture(
    _ record: ProvisioningRecord,
    key: P256.Signing.PrivateKey
) throws -> Data {
    let signature = try key.signature(for: canonical(record))

    return try JSONEncoder().encode(
        SignedEnvelope(
            record: record,
            signatureDER: signature.derRepresentation
        )
    )
}

private func verify(
    _ data: Data,
    trust: IndependentTrustInputs
) throws -> ProvisioningRecord {
    try data.write(
        to: URL(fileURLWithPath: Verification.recordPath),
        options: .atomic
    )

    return try Verification.load(trust: trust)
}

private func rejects(
    _ name: String,
    _ operation: () throws -> Void
) throws {
    do {
        try operation()
    } catch {
        print("PASS: \(name)")
        return
    }

    throw IntegratedTestError.unexpectedAcceptance(name)
}

@main
struct EllisFA01DaemonIntegratedVerificationTests {
    static func main() {
        do {
            try run()
            print("FA01_DAEMON_INTEGRATED_VERIFICATION_PASSED")
        } catch {
            fputs(
                "FA01_DAEMON_INTEGRATED_VERIFICATION_FAILED: \(error)\n",
                stderr
            )
            exit(1)
        }
    }

    private static func run() throws {
        let key = P256.Signing.PrivateKey()
        let wrongKey = P256.Signing.PrivateKey()

        let record = ProvisioningRecord(
            installationID: "FA01_DISPOSABLE_INTEGRATION",
            permittedOperation: "validate"
        )

        let digest = Data(SHA256.hash(data: try canonical(record)))

        let trust = IndependentTrustInputs(
            authority: key.publicKey,
            installationID: record.installationID,
            canonicalDigest: digest
        )

        let valid = try fixture(record, key: key)
        let accepted = try verify(valid, trust: trust)

        guard accepted.installationID == record.installationID,
              accepted.permittedOperation == "validate" else {
            throw IntegratedTestError.unexpectedRejection(
                "valid signed record"
            )
        }

        print("PASS: actual daemon verifier accepts valid signed record")

        try rejects("wrong authority") {
            let other = IndependentTrustInputs(
                authority: wrongKey.publicKey,
                installationID: trust.installationID,
                canonicalDigest: trust.canonicalDigest
            )
            _ = try verify(valid, trust: other)
        }

        try rejects("wrong installation identity") {
            let other = IndependentTrustInputs(
                authority: trust.authority,
                installationID: "WRONG_INSTALLATION",
                canonicalDigest: trust.canonicalDigest
            )
            _ = try verify(valid, trust: other)
        }

        try rejects("incorrect digest") {
            let other = IndependentTrustInputs(
                authority: trust.authority,
                installationID: trust.installationID,
                canonicalDigest: Data(repeating: 0, count: 32)
            )
            _ = try verify(valid, trust: other)
        }

        try rejects("tampered signed record") {
            let altered = SignedEnvelope(
                record: ProvisioningRecord(
                    installationID: record.installationID,
                    permittedOperation: "mutate"
                ),
                signatureDER: try JSONDecoder()
                    .decode(SignedEnvelope.self, from: valid)
                    .signatureDER
            )

            _ = try verify(
                JSONEncoder().encode(altered),
                trust: trust
            )
        }

        try rejects("tampered signature") {
            let original = try JSONDecoder().decode(
                SignedEnvelope.self,
                from: valid
            )

            var bytes = original.signatureDER
            bytes[bytes.count - 1] ^= 0x01

            let altered = SignedEnvelope(
                record: original.record,
                signatureDER: bytes
            )

            _ = try verify(
                JSONEncoder().encode(altered),
                trust: trust
            )
        }

        try rejects("malformed configuration") {
            _ = try verify(Data("not-json".utf8), trust: trust)
        }

        try rejects("valid signature for unauthorized operation") {
            let altered = ProvisioningRecord(
                installationID: record.installationID,
                permittedOperation: "mutate"
            )

            _ = try verify(
                fixture(altered, key: key),
                trust: trust
            )
        }

        print("PASS: actual daemon verification logic exercised without XPC")
    }
}
SWIFT

printf '\n=== COMPILE ACTUAL DAEMON VERIFICATION LOGIC ===\n'

xcrun swiftc -parse-as-library "$TMP/Integrated.swift" \
  -o "$TMP/FA01IntegratedTests"

printf '\n=== EXECUTE DISPOSABLE INTEGRATION TESTS ===\n'

"$TMP/FA01IntegratedTests" | tee "$TMP/results.log"

grep -Fxq \
  'FA01_DAEMON_INTEGRATED_VERIFICATION_PASSED' \
  "$TMP/results.log"

test "$(grep -c '^PASS:' "$TMP/results.log")" -eq 9

printf '\n=== INTEGRATION RESULT ===\n'
printf '%s\n' \
  'DAEMON_VERIFIER_POSITIVE_PATH=VERIFIED' \
  'DAEMON_VERIFIER_NEGATIVE_CASES=VERIFIED' \
  'PRODUCTION_DAEMON_SOURCE=UNCHANGED' \
  'DISPOSABLE_FIXTURES=TEMPORARY' \
  'PRODUCTION_TRUST=NOT_PROVISIONED' \
  'XPC_ACTIVATION=NOT_ATTEMPTED' \
  'PRIVILEGED_OPERATIONS=NOT_ATTEMPTED'
