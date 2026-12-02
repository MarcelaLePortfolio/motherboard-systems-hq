#!/bin/bash
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
DIR="$ROOT/prototypes/ellis-stage3-macos-feasibility"
PLIST="$DIR/EllisFA01VerifiedBundledLaunchDaemon.plist"

SDK="$(xcrun --show-sdk-path)"
HEADER="$SDK/System/Library/Frameworks/ServiceManagement.framework/Versions/A/Headers/SMAppService.h"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'PASS: %s\n' "$1"
}

test -f "$HEADER" || fail "SMAppService SDK header unavailable"
test -f "$PLIST" || fail "Verified LaunchDaemon plist unavailable"

grep -q 'daemonServiceWithPlistName' "$HEADER" ||
  fail "Bundled LaunchDaemon API unavailable"

grep -q 'Contents/Library/LaunchDaemons' "$HEADER" ||
  fail "Bundled LaunchDaemon packaging contract unavailable"

grep -q 'BundleProgram launchd plist key' "$HEADER" ||
  fail "Bundle-relative executable support undocumented"

grep -q 'application bundle live in /Applications' "$HEADER" ||
  fail "Expected application-location recommendation unavailable"

pass "SMAppService SDK packaging references verified"

LABEL="$(/usr/libexec/PlistBuddy -c 'Print :Label' "$PLIST")"
PROGRAM="$(/usr/libexec/PlistBuddy -c 'Print :BundleProgram' "$PLIST")"
MACH="$(/usr/libexec/PlistBuddy -c 'Print :MachServices:com.ellis.fa01.feasibility' "$PLIST")"

test "$LABEL" = "com.ellis.fa01.feasibility" ||
  fail "Unexpected LaunchDaemon label"

test "$PROGRAM" = "Contents/MacOS/FA01VerifiedDaemonRuntime" ||
  fail "Unexpected bundled executable path"

test "$MACH" = "true" ||
  fail "Unexpected Mach service configuration"

pass "Verified LaunchDaemon contract preserved"

for CASE in applications dedicated_root_candidate; do
  case "$CASE" in
    applications)
      DEST="$TMP/Applications"
      ;;
    dedicated_root_candidate)
      DEST="$TMP/ProtectedApplications"
      ;;
  esac

  APP="$DEST/EllisFA01Feasibility.app"
  DAEMONS="$APP/Contents/Library/LaunchDaemons"
  EXECUTABLE="$APP/$PROGRAM"

  mkdir -p "$DAEMONS" "$(dirname "$EXECUTABLE")"

  cp "$PLIST" "$DAEMONS/com.ellis.fa01.feasibility.plist"

  printf '#!/bin/sh\nexit 0\n' > "$EXECUTABLE"
  chmod 700 "$EXECUTABLE"

  /usr/bin/plutil -lint \
    "$DAEMONS/com.ellis.fa01.feasibility.plist" >/dev/null ||
    fail "$CASE plist validation failed"

  test -f "$EXECUTABLE" ||
    fail "$CASE executable layout failed"

  test -f "$DAEMONS/com.ellis.fa01.feasibility.plist" ||
    fail "$CASE LaunchDaemon layout failed"

  pass "$CASE disposable bundle layout verified"
done

printf '\nSTATIC_PACKAGING_COMPATIBILITY=PASS\n'
printf 'ALTERNATIVE_LOCATION_RUNTIME_COMPATIBILITY=UNVERIFIED\n'
printf 'BOOT_TIME_AVAILABILITY=UNVERIFIED\n'
printf 'CODE_SIGNING_AND_NOTARIZATION=NOT_TESTED\n'
printf 'OS_ENFORCED_REPLACEMENT_RESISTANCE=NOT_TESTED\n'
printf 'SMAPPSERVICE_REGISTRATION=NOT_ATTEMPTED\n'
printf 'PRIVILEGED_OPERATIONS=NOT_ATTEMPTED\n'
printf 'MACOS_ENFORCED_TRUST_ISOLATION=OPEN\n'
printf 'CORRIDOR_17=OPEN\n'
printf 'STAGE_3=OPEN\n'
