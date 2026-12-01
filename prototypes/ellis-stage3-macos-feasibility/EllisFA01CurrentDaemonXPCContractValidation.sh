#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$DIR/EllisFA01VerifiedDaemonRuntime.swift"
PLIST="$DIR/EllisFA01VerifiedBundledLaunchDaemon.plist"

EXPECTED_SERVICE="com.ellis.fa01.feasibility"
EXPECTED_CLIENT="com.ellis.fa01.disposable.client.allowed"

test -f "$SOURCE"
test -f "$PLIST"

printf '\n=== CURRENT DAEMON COMPILATION ===\n'

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

xcrun swiftc -parse-as-library \
  "$SOURCE" \
  -o "$TMP/FA01VerifiedDaemon"

printf 'PASS: current daemon compiles\n'

printf '\n=== MACH SERVICE CONTRACT ===\n'

plutil -lint "$PLIST"

LABEL="$(/usr/libexec/PlistBuddy -c 'Print :Label' "$PLIST")"
MACH_SERVICE="$(/usr/libexec/PlistBuddy -c 'Print :MachServices:com.ellis.fa01.feasibility' "$PLIST")"
BUNDLE_PROGRAM="$(/usr/libexec/PlistBuddy -c 'Print :BundleProgram' "$PLIST")"

test "$LABEL" = "$EXPECTED_SERVICE"
test "$MACH_SERVICE" = "true"
test "$BUNDLE_PROGRAM" = "Contents/MacOS/FA01VerifiedDaemonRuntime"

printf 'PASS: bundled launchd service contract matches\n'

printf '\n=== CURRENT DAEMON AUTHENTICATION CONTRACT ===\n'

python3 - "$SOURCE" "$EXPECTED_SERVICE" "$EXPECTED_CLIENT" << 'PY'
import pathlib
import re
import sys

source = pathlib.Path(sys.argv[1]).read_text()
service = sys.argv[2]
client = sys.argv[3]

checks = {
    "Mach service identity": (
        f'machServiceName: "{service}"' in source
    ),
    "OS code-signing requirement API": (
        "listener.setConnectionCodeSigningRequirement(" in source
    ),
    "Authorized client signing identifier": (
        f'identifier \\"{client}\\"' in source
    ),
    "XPC listener delegate": (
        "NSXPCListenerDelegate" in source
        and "shouldAcceptNewConnection" in source
    ),
    "XPC listener activation": (
        "listener.activate()" in source
    ),
    "Fail-closed trust-source placeholder": (
        bool(re.search(
            r"static func load\(\) throws -> IndependentTrustInputs"
            r"\s*\{\s*throw TrustSourceError\.notProvisioned\s*\}",
            source
        ))
    ),
    "Trust loaded before listener activation": (
        source.find("IndependentTrustSource.load()")
        < source.find("listener.activate()")
    ),
}

for name, passed in checks.items():
    print(f'{"PASS" if passed else "FAIL"}: {name}')

if not all(checks.values()):
    sys.exit(1)
PY

printf '\n=== FAIL-CLOSED STARTUP ===\n'

set +e
"$TMP/FA01VerifiedDaemon" > "$TMP/startup.log" 2>&1
STATUS=$?
set -e

test "$STATUS" -eq 1
grep -Fxq 'FA01_VERIFIED_DAEMON_FAIL_CLOSED' "$TMP/startup.log"

if grep -Fq 'FA01_VERIFIED_DAEMON_LISTENER_ACTIVATED' "$TMP/startup.log"; then
  printf 'FAIL: listener unexpectedly activated\n'
  exit 1
fi

printf 'PASS: unprovisioned daemon fails closed before XPC activation\n'

printf '\n=== AUTHORIZATION BOUNDARY ===\n'

printf '%s\n' \
  'CURRENT_DAEMON_COMPILATION=PASSED' \
  'XPC_AUTHENTICATION_STATIC_CONTRACT=PASSED' \
  'UNPROVISIONED_STARTUP_FAIL_CLOSED=PASSED' \
  'CURRENT_DAEMON_AUTHORIZED_CLIENT_ACCEPTANCE=NOT_TESTED' \
  'CURRENT_DAEMON_UNAUTHORIZED_CLIENT_REJECTION=NOT_TESTED' \
  'XPC_RUNTIME_VALIDATION=BLOCKED_BY_NO_REGISTRATION_AUTHORIZATION' \
  'OS_PROTECTED_CONFIGURATION=NOT_ESTABLISHED' \
  'PRODUCTION_TRUST=NOT_PROVISIONED' \
  'XPC_ACTIVATION=NOT_ATTEMPTED' \
  'LAUNCHD_REGISTRATION=NOT_ATTEMPTED' \
  'PRIVILEGED_OPERATIONS=NOT_ATTEMPTED' \
  'FA01=OPEN' \
  'CORRIDOR_17=OPEN'
