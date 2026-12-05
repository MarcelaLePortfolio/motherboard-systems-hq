#!/bin/bash
#
# Ellis Stage 3 / Corridor 17 / FA01
#
# Traditional LaunchDaemon isolated signing compatibility harness.
#
# IMPLEMENTATION_STATUS=SOURCE_IMPLEMENTED
# CORRECTION_SCOPE=DISPOSABLE_COMPILER_ARTIFACT_ISOLATION
# EXECUTION_AUTHORIZATION=NOT_GRANTED
# OPERATIONAL_READINESS=NO_GO
#
# This harness prepares disposable signing fixtures only.
# It never installs, registers, bootstraps, or executes a LaunchDaemon.
#
# The original SMAppService architecture remains unchanged.
# Identifier-only matching does not establish production trust.
#
# Creation or correction of this file does not authorize execution.
#

set -euo pipefail

readonly FA01_BASELINE="1d05e03b45c533b10a2103ce3169a02899d497ea"
readonly FA01_BRANCH="feature/support-source-references-runtime"

readonly FA01_SERVICE_LABEL="com.ellis.fa01.smoketest.daemon"
readonly FA01_MACH_SERVICE="com.ellis.fa01.smoketest.mach"

readonly FA01_ALLOWED_CLIENT_IDENTIFIER="com.ellis.fa01.smoketest.client"
readonly FA01_DENIED_CLIENT_IDENTIFIER="com.ellis.fa01.smoketest.client.denied"

readonly FA01_DAEMON_SOURCE="EllisFA01DisposableMachXPCDaemon.swift"
readonly FA01_CLIENT_SOURCE="EllisFA01TraditionalLaunchDaemonClient.swift"
readonly FA01_LAUNCHD_PLIST="EllisFA01TraditionalLaunchDaemon.plist"

readonly FA01_DAEMON_DESTINATION="/Library/PrivilegedHelperTools/FA01SmokeTestDaemon"

readonly FA01_SCRIPT_DIR="$(
    cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P
)"

readonly FA01_REPOSITORY_ROOT="$(
    cd "$FA01_SCRIPT_DIR/../.." && pwd -P
)"

readonly FA01_DAEMON_PATH="$FA01_SCRIPT_DIR/$FA01_DAEMON_SOURCE"
readonly FA01_CLIENT_PATH="$FA01_SCRIPT_DIR/$FA01_CLIENT_SOURCE"
readonly FA01_PLIST_PATH="$FA01_SCRIPT_DIR/$FA01_LAUNCHD_PLIST"

fail() {
    printf 'FA01_BLOCKED: %s\n' "$1" >&2
    exit 1
}

require_file() {
    test -f "$1" || fail "Required file missing: $1"
    test ! -L "$1" || fail "Symbolic link not permitted: $1"
}

contains_literal() {
    local literal="$1"
    local source="$2"

    /usr/bin/grep -F -- "$literal" "$source" >/dev/null
}

verify_approved_closeout() {
    local head="$1"
    local approved="${FA01_APPROVED_CLOSEOUT_COMMIT:-}"
    local parent
    local expected_additions
    local actual_additions
    local file
    local entry
    local prefix="prototypes/ellis-stage3-macos-feasibility"
    local -a reviewed_files=(
        "$FA01_DAEMON_SOURCE"
        EllisFA01DisposableRuntimeAndRollbackCloseout.md
        "$FA01_LAUNCHD_PLIST"
        "$FA01_CLIENT_SOURCE"
        EllisFA01TraditionalLaunchDaemonSigningTests.sh
    )
    local -a git_command=(
        /usr/bin/git --no-replace-objects -C "$FA01_REPOSITORY_ROOT"
    )

    # Supply the full ID only after reviewing the closeout commit.
    [[ "$approved" =~ ^[0-9a-f]{40}$ ]] && test "$head" = "$approved" ||
        fail "Verified repository baseline changed without an approved closeout commit"

    parent="$("${git_command[@]}" rev-list --parents -n 1 "$head")" ||
        fail "Unable to inspect approved closeout commit parent"
    test "$parent" = "$head $FA01_BASELINE" ||
        fail "Approved closeout must have the verified baseline as its sole parent"

    expected_additions="$(
        printf 'A\t%s\n' "${reviewed_files[@]/#/$prefix/}" | LC_ALL=C /usr/bin/sort
    )"
    actual_additions="$(
        "${git_command[@]}" diff-tree --no-commit-id --no-renames \
            --name-status -r "$FA01_BASELINE" "$head" | LC_ALL=C /usr/bin/sort
    )" || fail "Unable to inspect approved closeout commit scope"
    test "$actual_additions" = "$expected_additions" ||
        fail "Approved closeout must contain exactly the five reviewed additions"

    for file in "${reviewed_files[@]}"; do
        require_file "$FA01_SCRIPT_DIR/$file"
        entry="$("${git_command[@]}" ls-tree "$head" -- "$prefix/$file")" ||
            fail "Unable to inspect approved closeout file: $file"
        case "$entry" in
            "100644 blob "*|"100755 blob "*) ;;
            *) fail "Approved closeout file is not a regular Git blob: $file" ;;
        esac
        "${git_command[@]}" cat-file blob "$head:$prefix/$file" |
            /usr/bin/cmp -s - "$FA01_SCRIPT_DIR/$file" ||
            fail "Working copy differs from approved closeout commit: $file"
    done
}

verify_baseline() {
    local branch
    local head

    branch="$(
        /usr/bin/git -C "$FA01_REPOSITORY_ROOT" branch --show-current
    )"

    head="$(
        /usr/bin/git -C "$FA01_REPOSITORY_ROOT" rev-parse HEAD
    )"

    test "$branch" = "$FA01_BRANCH" ||
        fail "Unexpected repository branch"

    if test "$head" != "$FA01_BASELINE"; then
        verify_approved_closeout "$head"
    fi

    require_file "$FA01_DAEMON_PATH"
    require_file "$FA01_CLIENT_PATH"
    require_file "$FA01_PLIST_PATH"
}

verify_contract() {
    local label
    local program
    local mach

    /usr/bin/plutil -lint "$FA01_PLIST_PATH" >/dev/null ||
        fail "LaunchDaemon plist invalid"

    label="$(
        /usr/libexec/PlistBuddy \
            -c 'Print :Label' \
            "$FA01_PLIST_PATH"
    )"

    program="$(
        /usr/libexec/PlistBuddy \
            -c 'Print :Program' \
            "$FA01_PLIST_PATH"
    )"

    mach="$(
        /usr/libexec/PlistBuddy \
            -c "Print :MachServices:$FA01_MACH_SERVICE" \
            "$FA01_PLIST_PATH"
    )"

    test "$label" = "$FA01_SERVICE_LABEL" ||
        fail "LaunchDaemon label mismatch"

    test "$program" = "$FA01_DAEMON_DESTINATION" ||
        fail "LaunchDaemon executable destination mismatch"

    test "$mach" = "true" ||
        fail "LaunchDaemon Mach service mismatch"

    contains_literal "$FA01_MACH_SERVICE" "$FA01_DAEMON_PATH" ||
        fail "Daemon Mach service mismatch"

    contains_literal "$FA01_MACH_SERVICE" "$FA01_CLIENT_PATH" ||
        fail "Client Mach service mismatch"

    contains_literal "$FA01_ALLOWED_CLIENT_IDENTIFIER" \
        "$FA01_DAEMON_PATH" ||
        fail "Daemon client identifier mismatch"

    contains_literal 'options: .privileged' "$FA01_CLIENT_PATH" ||
        fail "Privileged Mach connection option missing"

    contains_literal 'setConnectionCodeSigningRequirement' \
        "$FA01_DAEMON_PATH" ||
        fail "Daemon signing requirement missing"

    contains_literal 'FA01_COMPATIBILITY_PING' "$FA01_DAEMON_PATH" ||
        fail "Daemon request mismatch"

    contains_literal 'FA01_COMPATIBILITY_PING' "$FA01_CLIENT_PATH" ||
        fail "Client request mismatch"

    contains_literal 'FA01_COMPATIBILITY_PONG' "$FA01_DAEMON_PATH" ||
        fail "Daemon response mismatch"

    contains_literal 'FA01_COMPATIBILITY_PONG' "$FA01_CLIENT_PATH" ||
        fail "Client response mismatch"
}

verify_signing_identity() {
    local identity="$1"
    local inventory
    local matches

    case "$identity" in
        *[!0-9A-F]*)
            fail "Signing identity must be an uppercase SHA-1 fingerprint"
            ;;
    esac

    test "${#identity}" -eq 40 ||
        fail "Signing identity fingerprint must contain exactly 40 characters"

    inventory="$(
        /usr/bin/security find-identity -v -p codesigning
    )" || fail "Unable to inspect available signing identities"

    matches="$(
        printf '%s\n' "$inventory" |
            /usr/bin/awk -v requested="$identity" '
                $2 == requested { count++ }
                END { print count + 0 }
            '
    )"

    test "$matches" = "1" ||
        fail "Signing identity fingerprint is unavailable or ambiguous"

    printf 'FA01_SIGNING_IDENTITY=EXACT_FINGERPRINT_MATCH\n'
}

verify_signed_fixture() {
    local executable="$1"
    local identifier="$2"

    /usr/bin/codesign \
        --verify \
        --strict \
        --verbose=2 \
        "$executable" ||
        fail "Executable signature verification failed"

    /usr/bin/codesign \
        --verify \
        --test-requirement="=identifier \"$identifier\"" \
        "$executable" ||
        fail "Executable signing identifier mismatch"
}

prepare_disposable_fixtures() {
    local signing_identity="$1"
    local fixture_mode="${2:-prepare}"
    local temporary_template="${TMPDIR:-/tmp/}fa01-traditional.XXXXXXXX"
    local compiler_identity=""
    local bin_identity=""
    local temporary_directory=""
    local temporary_parent=""
    local temporary_leaf=""
    local temporary_identity=""
    local actual_identity=""
    local expected_owner=""
    local actual_owner=""
    local original_status=0

    verify_baseline
    verify_contract

    test "$(/usr/bin/id -u)" -ne 0 ||
        fail "Fixture preparation must not run as root"

    verify_signing_identity "$signing_identity"

    if test "$fixture_mode" = handoff; then
        temporary_template="/private/tmp/fa01-traditional.XXXXXXXX"
    fi

    temporary_directory="$(
        /usr/bin/mktemp -d \
            "$temporary_template"
    )" || fail "Unable to create disposable working directory"

    temporary_parent="$(/usr/bin/dirname "$temporary_directory")"
    temporary_leaf="$(/usr/bin/basename "$temporary_directory")"
    expected_owner="$(/usr/bin/id -u)"

    case "$temporary_leaf" in
        fa01-traditional.????????)
            ;;
        *)
            fail "Unexpected disposable directory name"
            ;;
    esac

    test -d "$temporary_directory" ||
        fail "Disposable directory missing"

    test ! -L "$temporary_directory" ||
        fail "Disposable directory must not be a symbolic link"

    actual_owner="$(
        /usr/bin/stat -f '%u' "$temporary_directory"
    )" || fail "Unable to inspect disposable directory owner"

    test "$actual_owner" = "$expected_owner" ||
        fail "Disposable directory ownership mismatch"

    /bin/chmod 700 "$temporary_directory" ||
        fail "Unable to restrict disposable directory permissions"

    temporary_identity="$(
        /usr/bin/stat -f '%d:%i' "$temporary_directory"
    )" || fail "Unable to capture disposable directory identity"

    cleanup() {
        original_status=$?
        trap - RETURN
        if test "$fixture_mode" = handoff; then
            trap - EXIT
        fi

        if test -n "$temporary_directory"; then

            if test -L "$temporary_directory"; then
                printf 'FA01_CLEANUP_BLOCKED: directory symlink\n' >&2
                exit 1
            fi

            if test -e "$temporary_directory"; then

                test -d "$temporary_directory" || {
                    printf 'FA01_CLEANUP_BLOCKED: unexpected directory type\n' >&2
                    exit 1
                }

                actual_owner="$(
                    /usr/bin/stat -f '%u' "$temporary_directory"
                )" || {
                    printf 'FA01_CLEANUP_BLOCKED: ownership inspection failed\n' >&2
                    exit 1
                }

                actual_identity="$(
                    /usr/bin/stat -f '%d:%i' "$temporary_directory"
                )" || {
                    printf 'FA01_CLEANUP_BLOCKED: identity inspection failed\n' >&2
                    exit 1
                }

                test "$actual_owner" = "$expected_owner" || {
                    printf 'FA01_CLEANUP_BLOCKED: ownership mismatch\n' >&2
                    exit 1
                }

                test "$actual_identity" = "$temporary_identity" || {
                    printf 'FA01_CLEANUP_BLOCKED: directory identity mismatch\n' >&2
                    exit 1
                }

                test "$(
                    /usr/bin/dirname "$temporary_directory"
                )" = "$temporary_parent" || {
                    printf 'FA01_CLEANUP_BLOCKED: parent mismatch\n' >&2
                    exit 1
                }

                test "$(
                    /usr/bin/basename "$temporary_directory"
                )" = "$temporary_leaf" || {
                    printf 'FA01_CLEANUP_BLOCKED: directory name mismatch\n' >&2
                    exit 1
                }

                case "$temporary_leaf" in
                    fa01-traditional.????????)
                        ;;
                    *)
                        printf 'FA01_CLEANUP_BLOCKED: invalid directory prefix\n' >&2
                        exit 1
                        ;;
                esac

                /bin/rm -rf -- "$temporary_directory" || {
                    printf 'FA01_CLEANUP_BLOCKED: disposable cleanup failed\n' >&2
                    exit 1
                }
            fi
        fi

        exit "$original_status"
    }

    if test "$fixture_mode" = handoff; then
        trap cleanup EXIT
    else
        trap cleanup RETURN
    fi

    /bin/mkdir \
        "$temporary_directory/bin" \
        "$temporary_directory/compiler" \
        "$temporary_directory/compiler/tmp" \
        "$temporary_directory/compiler/cache" \
        "$temporary_directory/compiler/modules" ||
        fail "Unable to establish isolated compiler directories"

    /bin/chmod 700 \
        "$temporary_directory/bin" \
        "$temporary_directory/compiler" \
        "$temporary_directory/compiler/tmp" \
        "$temporary_directory/compiler/cache" \
        "$temporary_directory/compiler/modules" ||
        fail "Unable to restrict compiler directory permissions"

    if test "$fixture_mode" = handoff; then
        compiler_identity="$(/usr/bin/stat -f '%d:%i' "$temporary_directory/compiler")"
        bin_identity="$(/usr/bin/stat -f '%d:%i' "$temporary_directory/bin")"
    fi

    printf '\n=== COMPILE DISPOSABLE FIXTURES ===\n'

    (
        cd "$temporary_directory/compiler"

        export TMPDIR="$temporary_directory/compiler/tmp/"
        export CLANG_MODULE_CACHE_PATH="$temporary_directory/compiler/cache"

        /usr/bin/xcrun swiftc \
            -parse-as-library \
            -module-cache-path "$temporary_directory/compiler/modules" \
            "$FA01_DAEMON_PATH" \
            -o "$temporary_directory/bin/FA01SmokeTestDaemon"

        /usr/bin/xcrun swiftc \
            -parse-as-library \
            -module-cache-path "$temporary_directory/compiler/modules" \
            "$FA01_CLIENT_PATH" \
            -o "$temporary_directory/bin/AuthorizedClient"
    )

    /bin/cp \
        "$temporary_directory/bin/AuthorizedClient" \
        "$temporary_directory/bin/UnauthorizedClient"

    printf '\n=== SIGN DISPOSABLE FIXTURES ===\n'

    /usr/bin/codesign --force \
        --sign "$signing_identity" \
        --identifier "$FA01_SERVICE_LABEL" \
        "$temporary_directory/bin/FA01SmokeTestDaemon"

    /usr/bin/codesign --force \
        --sign "$signing_identity" \
        --identifier "$FA01_ALLOWED_CLIENT_IDENTIFIER" \
        "$temporary_directory/bin/AuthorizedClient"

    /usr/bin/codesign --force \
        --sign "$signing_identity" \
        --identifier "$FA01_DENIED_CLIENT_IDENTIFIER" \
        "$temporary_directory/bin/UnauthorizedClient"

    printf '\n=== VERIFY SIGNING IDENTIFIERS ===\n'

    verify_signed_fixture \
        "$temporary_directory/bin/FA01SmokeTestDaemon" \
        "$FA01_SERVICE_LABEL"

    verify_signed_fixture \
        "$temporary_directory/bin/AuthorizedClient" \
        "$FA01_ALLOWED_CLIENT_IDENTIFIER"

    verify_signed_fixture \
        "$temporary_directory/bin/UnauthorizedClient" \
        "$FA01_DENIED_CLIENT_IDENTIFIER"

    if /usr/bin/codesign --verify \
        --test-requirement="=identifier \"$FA01_ALLOWED_CLIENT_IDENTIFIER\"" \
        "$temporary_directory/bin/UnauthorizedClient" >/dev/null 2>&1; then

        fail "Unauthorized client unexpectedly matched allowed identifier"
    fi

    printf '\n=== DISPOSABLE SIGNING CHECKPOINT ===\n'

    printf '%s\n' \
        "DISPOSABLE_COMPILATION=PASSED" \
        "DISPOSABLE_SIGNATURE_VERIFICATION=PASSED" \
        "ALLOWED_CLIENT_IDENTIFIER=VERIFIED" \
        "DENIED_CLIENT_IDENTIFIER=REJECTED_BY_STATIC_REQUIREMENT" \
        "COMPILER_ARTIFACTS=ISOLATED" \
        "DISPOSABLE_CLEANUP=OWNERSHIP_AND_IDENTITY_GUARDED" \
        "MACOS_RUNTIME_PEER_REJECTION=UNVERIFIED" \
        "SYSTEM_DOMAIN_XPC_COMPATIBILITY=UNVERIFIED" \
        "PRODUCTION_AUTHENTICATION=NOT_ESTABLISHED" \
        "OPERATIONAL_READINESS=NO_GO"

    verify_baseline

    if test "$fixture_mode" = handoff; then
        retain_verified_fixtures
        trap - EXIT
    fi
}

retain_verified_fixtures() {
    local fixture
    local directory
    local expected_identity

    for directory in "$temporary_directory" "$temporary_directory/bin" "$temporary_directory/compiler"; do
        case "$directory" in
            "$temporary_directory") expected_identity="$temporary_identity" ;;
            "$temporary_directory/bin") expected_identity="$bin_identity" ;;
            "$temporary_directory/compiler") expected_identity="$compiler_identity" ;;
        esac

        test -d "$directory" && test ! -L "$directory" ||
            fail "Handoff directory has unexpected type: $directory"
        test "$(/usr/bin/stat -f '%u:%Lp:%d:%i' "$directory")" = \
            "$expected_owner:700:$expected_identity" ||
            fail "Handoff directory ownership, permissions, or identity changed"
    done

    (
        shopt -s dotglob nullglob
        set -- "$temporary_directory"/*
        test "$#" -eq 2 || fail "Unexpected top-level handoff artifacts"
        set -- "$temporary_directory/bin"/*
        test "$#" -eq 3 || fail "Unexpected fixture inventory"
    )

    for fixture in FA01SmokeTestDaemon AuthorizedClient UnauthorizedClient; do
        local executable="$temporary_directory/bin/$fixture"
        require_file "$executable"
        test -x "$executable" ||
            fail "Handoff fixture is not executable: $fixture"
        test "$(/usr/bin/stat -f '%u:%l' "$executable")" = "$expected_owner:1" ||
            fail "Handoff fixture ownership or link count mismatch: $fixture"
    done

    /bin/rm -rf -- "$temporary_directory/compiler" ||
        fail "Unable to remove isolated compiler artifacts"

    printf '%s\n' \
        "FA01_FIXTURE_HANDOFF_DIRECTORY=$temporary_directory/bin" \
        "FA01_FIXTURE_HANDOFF_ROOT_IDENTITY=$temporary_identity" \
        "FA01_FIXTURE_HANDOFF_BIN_IDENTITY=$bin_identity" \
        "FA01_FIXTURE_HANDOFF_OWNER_UID=$expected_owner"
}

print_status() {
    printf '%s\n' \
        "FA01_TRADITIONAL_SIGNING_HARNESS=IMPLEMENTED" \
        "CORRECTION_SCOPE=DISPOSABLE_COMPILER_ARTIFACT_ISOLATION" \
        "DEFAULT_MODE=NON_OPERATIONAL" \
        "COMPILER_ARTIFACT_ISOLATION=PREVIOUS_DISPOSABLE_PREPARATION_PASSED" \
        "OWNED_DIRECTORY_CLEANUP=PREVIOUS_GUARDED_CLEANUP_PASSED" \
        "DISPOSABLE_PREPARATION=SEPARATE_AUTHORIZATION_REQUIRED" \
        "SYSTEM_DOMAIN_INSTALLATION=NOT_IMPLEMENTED" \
        "LAUNCHDAEMON_BOOTSTRAP=NOT_IMPLEMENTED" \
        "PRIVILEGED_SERVICE_EXECUTION=NOT_IMPLEMENTED" \
        "RUNTIME_AUTHENTICATION=UNVERIFIED" \
        "PRODUCTION_AUTHENTICATION=NOT_ESTABLISHED" \
        "OPERATIONAL_READINESS=NO_GO" \
        "FA01=OPEN" \
        "CORRIDOR_17=OPEN" \
        "STAGE_3=OPEN"
}

main() {
    local mode="${1:-status}"

    case "$mode" in
        status)
            test "$#" -le 1 ||
                fail "Unexpected arguments"

            verify_baseline
            verify_contract
            print_status
            ;;

        prepare)
            test "$#" -eq 2 ||
                fail "Usage: harness prepare SIGNING_IDENTITY"

            test "${FA01_DISPOSABLE_PREPARATION_AUTHORIZED:-}" = \
                "FA01_EXPLICIT_DISPOSABLE_PREPARATION_ONLY" ||
                fail "Separate disposable preparation authorization required"

            prepare_disposable_fixtures "$2"
            ;;

        handoff)
            test "$#" -eq 2 ||
                fail "Usage: harness handoff SIGNING_IDENTITY"

            test "${FA01_DISPOSABLE_FIXTURE_HANDOFF_AUTHORIZED:-}" = \
                "FA01_EXPLICIT_DISPOSABLE_FIXTURE_HANDOFF_ONLY" ||
                fail "Separate disposable fixture handoff authorization required"

            prepare_disposable_fixtures "$2" handoff
            ;;

        *)
            fail "Unknown mode; supported modes: status, prepare, handoff"
            ;;
    esac
}

main "$@"
