#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLIST="$DIR/EllisFA01VerifiedBundledLaunchDaemon.plist"
CANDIDATE="/Library/PrivilegedHelperTools/EllisFA01Feasibility.app"
PARENT="/Library/PrivilegedHelperTools"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'PASS: %s\n' "$1"
}

# This probe must never install into or modify the candidate location.
test -d "$PARENT" || fail "Candidate parent absent"
test ! -e "$CANDIDATE" || fail "Candidate target already exists"
test ! -L "$CANDIDATE" || fail "Candidate target is a symlink"

# Inspect observed filesystem properties without modifying them.
for path in /Library "$PARENT"; do
  test ! -L "$path" || fail "Symlinked parent: $path"

  owner="$(stat -f '%Su' "$path")"
  group="$(stat -f '%Sg' "$path")"
  mode="$(stat -f '%Lp' "$path")"

  test "$owner" = root || fail "Unexpected owner: $path"
  test "$group" = wheel || fail "Unexpected group: $path"
  test "$mode" = 755 || fail "Unexpected mode: $path"
done

pass "Candidate parent ownership and mode match observed design"

# Preserve the selected bundled LaunchDaemon contract.
test -f "$PLIST" || fail "Verified plist missing"

read_plist() {
  /usr/libexec/PlistBuddy -c "Print :$1" "$PLIST"
}

test "$(read_plist Label)" = \
  "com.ellis.fa01.feasibility" ||
  fail "LaunchDaemon label mismatch"

test "$(read_plist BundleProgram)" = \
  "Contents/MacOS/FA01VerifiedDaemonRuntime" ||
  fail "BundleProgram mismatch"

test "$(read_plist MachServices:com.ellis.fa01.feasibility)" = \
  true ||
  fail "Mach service mismatch"

test "$(read_plist KeepAlive)" = false ||
  fail "KeepAlive mismatch"

test "$(read_plist RunAtLoad)" = false ||
  fail "RunAtLoad mismatch"

pass "Verified bundled LaunchDaemon contract preserved"

# Construct a disposable, user-owned representation of the candidate.
TMP="$(mktemp -d "${TMPDIR:-/tmp/}ellis-fa01-location.XXXXXXXX")"

cleanup() {
  rm -rf -- "$TMP"
}

trap cleanup EXIT

test -O "$TMP" || fail "Temporary directory is not user-owned"

APP="$TMP/Library/PrivilegedHelperTools/EllisFA01Feasibility.app"
CONTENTS="$APP/Contents"
DAEMON_DIR="$CONTENTS/Library/LaunchDaemons"
EXECUTABLE="$CONTENTS/MacOS/FA01VerifiedDaemonRuntime"
BUNDLED_PLIST="$DAEMON_DIR/com.ellis.fa01.feasibility.plist"

mkdir -p "$DAEMON_DIR" "$CONTENTS/MacOS"

cat > "$EXECUTABLE" << 'DUMMY_EOF'
#!/bin/sh
# Disposable packaging placeholder; never executed.
exit 0
DUMMY_EOF

chmod 755 "$EXECUTABLE"
cp "$PLIST" "$BUNDLED_PLIST"

test -f "$EXECUTABLE" || fail "Disposable executable missing"
test -x "$EXECUTABLE" || fail "Disposable executable not executable"
test -f "$BUNDLED_PLIST" || fail "Disposable plist missing"

plutil -lint "$BUNDLED_PLIST" >/dev/null ||
  fail "Disposable plist invalid"

cmp -s "$PLIST" "$BUNDLED_PLIST" ||
  fail "Disposable plist differs from verified contract"

RELATIVE_EXECUTABLE="$(read_plist BundleProgram)"

test "$CONTENTS/${RELATIVE_EXECUTABLE#Contents/}" = "$EXECUTABLE" ||
  fail "BundleProgram does not resolve within disposable bundle"

pass "Disposable candidate layout and relative executable resolution verified"

# Check the relevant SDK contract without registering a service.
SDK="$(xcrun --sdk macosx --show-sdk-path)"
HEADER="$SDK/System/Library/Frameworks/ServiceManagement.framework/Headers/SMAppService.h"

test -f "$HEADER" || fail "SMAppService SDK header missing"

grep -q 'Contents/Library/LaunchDaemons' "$HEADER" ||
  fail "Bundled LaunchDaemon SDK contract missing"

grep -q 'BundleProgram' "$HEADER" ||
  fail "BundleProgram SDK contract missing"

grep -q 'accessible before' "$HEADER" ||
  fail "Boot-time accessibility requirement missing"

pass "SMAppService SDK packaging requirements located"

printf '\n'
printf 'DISPOSABLE_PROTECTED_LOCATION_PROBE=PASS\n'
printf 'CANDIDATE=%s\n' "$CANDIDATE"
printf 'STATIC_PACKAGING_COMPATIBILITY=PASS\n'
printf 'CANDIDATE_PARENT_METADATA=OBSERVED\n'
printf 'ACL_AND_FLAGS_ENFORCEMENT=NOT_TESTED\n'
printf 'ALTERNATIVE_LOCATION_RUNTIME_COMPATIBILITY=UNVERIFIED\n'
printf 'BOOT_TIME_AVAILABILITY=UNVERIFIED\n'
printf 'CODE_SIGNING_AND_NOTARIZATION=NOT_TESTED\n'
printf 'OS_ENFORCED_REPLACEMENT_RESISTANCE=NOT_TESTED\n'
printf 'SMAPPSERVICE_REGISTRATION=NOT_ATTEMPTED\n'
printf 'INSTALLATION=NOT_ATTEMPTED\n'
printf 'PRIVILEGED_OPERATIONS=NOT_ATTEMPTED\n'
printf 'MACOS_ENFORCED_TRUST_ISOLATION=OPEN\n'
printf 'CORRIDOR_17=OPEN\n'
printf 'STAGE_3=OPEN\n'
