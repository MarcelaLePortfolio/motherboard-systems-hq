#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$DIR/EllisFA01VerifiedDaemonRuntime.swift"
CLIENT_SOURCE="$DIR/EllisFA01SignedXPCRuntime.swift"

SERVICE="com.ellis.fa01.feasibility"
SIGNING_IDENTITY="45A4067FE22ED8F5FC3F82FAC7A12499AB8E941C"

TMP="$(mktemp -d)"
REGISTERED=0

cleanup() {
    local status=$?
    trap - EXIT

    if test "$REGISTERED" -eq 1; then
        launchctl bootout "gui/$(id -u)/$SERVICE" || status=1
    fi

    if launchctl print "gui/$(id -u)/$SERVICE" >/dev/null 2>&1; then
        printf 'FAIL: temporary service remains registered\n' >&2
        status=1
    else
        rm -rf "$TMP"
    fi

    exit "$status"
}

trap cleanup EXIT

test -f "$SOURCE"
test -f "$CLIENT_SOURCE"

if launchctl print "gui/$(id -u)/$SERVICE" >/dev/null 2>&1; then
    printf 'BLOCKED: service already registered\n' >&2
    exit 1
fi

printf '\n=== GENERATE DISPOSABLE CRYPTOGRAPHIC FIXTURES ===\n'

cat > "$TMP/GenerateFixtures.swift" << 'SWIFT'
import Foundation
import CryptoKit

struct Record: Codable {
    let installationID: String
    let permittedOperation: String
}

struct Envelope: Codable {
    let record: Record
    let signatureDER: Data
}

struct Authority: Codable {
    let publicKey: Data
    let installationID: String
    let canonicalDigest: Data
}

let directory = URL(fileURLWithPath: CommandLine.arguments[1])
let key = P256.Signing.PrivateKey()

let record = Record(
    installationID: "FA01_DISPOSABLE_INTEGRATION",
    permittedOperation: "validate"
)

let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys]

let canonical = try encoder.encode(record)
let signature = try key.signature(for: canonical)

let envelope = Envelope(
    record: record,
    signatureDER: signature.derRepresentation
)

let authority = Authority(
    publicKey: key.publicKey.rawRepresentation,
    installationID: record.installationID,
    canonicalDigest: Data(SHA256.hash(data: canonical))
)

try JSONEncoder().encode(envelope).write(
    to: directory.appendingPathComponent("configuration.json")
)

try JSONEncoder().encode(authority).write(
    to: directory.appendingPathComponent("authority.json")
)

print("PASS: disposable signed fixtures generated")
SWIFT

xcrun swiftc "$TMP/GenerateFixtures.swift" -o "$TMP/GenerateFixtures"
"$TMP/GenerateFixtures" "$TMP"

printf '\n=== ADAPT TEMPORARY CURRENT DAEMON COPY ===\n'

python3 - "$SOURCE" "$TMP" << 'PY'
from pathlib import Path
import sys

source = Path(sys.argv[1]).read_text()
directory = Path(sys.argv[2])

old_loader = """static func load() throws -> IndependentTrustInputs {
        throw TrustSourceError.notProvisioned
    }"""

new_loader = """static func load() throws -> IndependentTrustInputs {
        struct Authority: Codable {
            let publicKey: Data
            let installationID: String
            let canonicalDigest: Data
        }

        let data = try Data(
            contentsOf: URL(fileURLWithPath: %s)
        )

        let authority = try JSONDecoder().decode(
            Authority.self,
            from: data
        )

        return IndependentTrustInputs(
            authority: try P256.Signing.PublicKey(
                rawRepresentation: authority.publicKey
            ),
            installationID: authority.installationID,
            canonicalDigest: authority.canonicalDigest
        )
    }""" % repr(str(directory / "authority.json")).replace("'", '"')

old_path = (
    '"/Library/Application Support/'
    'EllisFA01Feasibility/configuration.json"'
)

new_path = repr(str(directory / "configuration.json")).replace("'", '"')

assert source.count(old_loader) == 1
assert source.count(old_path) == 1

source = source.replace(old_loader, new_loader)
source = source.replace(old_path, new_path)

Path(directory / "VerifiedDaemon.swift").write_text(source)
PY

printf '\n=== ADAPT TEMPORARY CLIENT COPY ===\n'

python3 - "$CLIENT_SOURCE" "$TMP" << 'PY'
from pathlib import Path
import sys

source = Path(sys.argv[1]).read_text()
directory = Path(sys.argv[2])

replacements = {
    'com.ellis.fa01.disposable.xpc':
        'com.ellis.fa01.feasibility',
    'FA01_DISPOSABLE_CONFIGURATION':
        'FA01_DISPOSABLE_INTEGRATION',
    'com.ellis.fa01.disposable.server':
        'com.ellis.fa01.disposable.verified.server',
}

for old, new in replacements.items():
    assert old in source
    source = source.replace(old, new)

Path(directory / "Client.swift").write_text(source)
PY

printf '\n=== COMPILE TEMPORARY BINARIES ===\n'

xcrun swiftc -parse-as-library \
    "$TMP/VerifiedDaemon.swift" \
    -o "$TMP/VerifiedDaemon"

xcrun swiftc -parse-as-library \
    "$TMP/Client.swift" \
    -o "$TMP/AuthorizedClient"

cp "$TMP/AuthorizedClient" "$TMP/UnauthorizedClient"

printf '\n=== SIGN TEMPORARY BINARIES ===\n'

codesign --force --sign "$SIGNING_IDENTITY" \
    --identifier "com.ellis.fa01.disposable.verified.server" \
    "$TMP/VerifiedDaemon"

codesign --force --sign "$SIGNING_IDENTITY" \
    --identifier "com.ellis.fa01.disposable.client.allowed" \
    "$TMP/AuthorizedClient"

codesign --force --sign "$SIGNING_IDENTITY" \
    --identifier "com.ellis.fa01.disposable.client.denied" \
    "$TMP/UnauthorizedClient"

for BINARY in \
    "$TMP/VerifiedDaemon" \
    "$TMP/AuthorizedClient" \
    "$TMP/UnauthorizedClient"
do
    codesign --verify --strict --verbose=2 "$BINARY"
done

printf '\n=== STATIC SIGNING REQUIREMENT CONTROLS ===\n'

codesign --verify \
    --test-requirement='=identifier "com.ellis.fa01.disposable.client.allowed"' \
    "$TMP/AuthorizedClient"

if codesign --verify \
    --test-requirement='=identifier "com.ellis.fa01.disposable.client.allowed"' \
    "$TMP/UnauthorizedClient"
then
    printf 'FAIL: unauthorized signing identity unexpectedly accepted\n'
    exit 1
fi

printf 'PASS: authorized and unauthorized identities distinguishable\n'

printf '\n=== TEMPORARY LAUNCH AGENT ===\n'

python3 - "$TMP" "$SERVICE" << 'PY'
from pathlib import Path
import plistlib
import sys

directory = Path(sys.argv[1])
service = sys.argv[2]

agent = {
    "Label": service,
    "ProgramArguments": [str(directory / "VerifiedDaemon")],
    "MachServices": {service: True},
    "RunAtLoad": False,
    "KeepAlive": False,
    "StandardOutPath": str(directory / "server.stdout"),
    "StandardErrorPath": str(directory / "server.stderr"),
}

with (directory / "LaunchAgent.plist").open("wb") as output:
    plistlib.dump(agent, output)
PY

plutil -lint "$TMP/LaunchAgent.plist"

printf '\n=== TEMPORARY USER-DOMAIN XPC ACCEPTANCE TEST ===\n'

launchctl bootstrap "gui/$(id -u)" "$TMP/LaunchAgent.plist"
REGISTERED=1

launchctl kickstart "gui/$(id -u)/$SERVICE"

printf '\n=== AUTHORIZED CLIENT: FIRST PASS ===\n'
"$TMP/AuthorizedClient" client

printf '\n=== UNAUTHORIZED CLIENT: REJECTION ===\n'
"$TMP/UnauthorizedClient" unauthorized-client

printf '\n=== AUTHORIZED CLIENT: RECOVERY ===\n'
"$TMP/AuthorizedClient" client

printf '\n=== VERIFY CURRENT DAEMON ACTIVATION ===\n'
grep -F 'FA01_VERIFIED_DAEMON_LISTENER_ACTIVATED' "$TMP/server.stdout"

printf '\n=== TEMPORARY SERVICE CLEANUP ===\n'
launchctl bootout "gui/$(id -u)/$SERVICE"
REGISTERED=0

if launchctl print "gui/$(id -u)/$SERVICE" >/dev/null 2>&1; then
    printf 'FAIL: service remains registered\n' >&2
    exit 1
fi

printf 'PASS: temporary service removed\n'

printf '\n=== OPERATIONAL CHECKPOINT ===\n'
printf '%s\n' \
    'DISPOSABLE_FIXTURES=GENERATED' \
    'CURRENT_DAEMON_TEMPORARY_COPY=COMPILED' \
    'AUTHORIZED_CLIENT=ACCEPTED_TWICE' \
    'UNAUTHORIZED_CLIENT=REJECTED' \
    'MUTATION_REQUEST=DENIED' \
    'CURRENT_DAEMON_LISTENER=ACTIVATED' \
    'TEMPORARY_USER_DOMAIN_SERVICE=CLEANED_UP' \
    'PRODUCTION_PROVISIONING=NOT_ATTEMPTED' \
    'PRIVILEGED_OPERATIONS=NOT_ATTEMPTED' \
    'MACOS_ENFORCED_TRUST_ISOLATION=INCOMPLETE' \
    'FA01=OPEN' \
    'CORRIDOR_17=OPEN'

exit 0

printf '\n=== PRE-REGISTRATION CHECKPOINT ===\n'

printf '%s\n' \
    'DISPOSABLE_FIXTURES=GENERATED' \
    'CURRENT_DAEMON_TEMPORARY_COPY=COMPILED' \
    'AUTHORIZED_CLIENT=SIGNED' \
    'UNAUTHORIZED_CLIENT=SIGNED' \
    'STATIC_IDENTITY_CONTROLS=PASSED' \
    'USER_DOMAIN_REGISTRATION=NOT_ATTEMPTED' \
    'OPERATIONAL_XPC_ACCEPTANCE=NOT_TESTED' \
    'PRODUCTION_PROVISIONING=NOT_ATTEMPTED' \
    'PRIVILEGED_OPERATIONS=NOT_ATTEMPTED' \
    'FA01=OPEN' \
    'CORRIDOR_17=OPEN'
