# FA01 disposable runtime and rollback closeout

**Disposition** — Disposable system-domain smoke testing and rollback verification are complete. The test demonstrated the expected connection behavior for the two signed fixtures under the disposable identifier requirement. Production authentication and operational readiness remain outside this closeout.

**Repository baseline** — `feature/support-source-references-runtime` at `1d05e03b45c533b10a2103ce3169a02899d497ea`. The three FA01 source files remained untracked, and their hashes matched the versions used for the test. No commit or push occurred.

## Runtime evidence

The FA01 job registered in system launchd with `runs = 0` and `state = not running`. The first authorized request started the daemon on demand as PID `98602`. Stdout recorded delegate-entry count `0` before listener activation.

| Attempt | Client result | Delegate-entry evidence |
|---|---|---|
| Initial authorized client | Received `FA01_COMPATIBILITY_PONG` and exited `0` | Count rose from `0` to `1` on PID `98602` |
| Denied client | Received no pong, reported XPC connection error `4097`, and exited `1` | Count remained `1` on PID `98602` |
| Authorized follow-up | Received `FA01_COMPATIBILITY_PONG` and exited `0` | Count rose from `1` to `2` on PID `98602` |

Launchd reported one daemon run throughout the sequence. The denied fixture failed to connect without entering the delegate. The generic XPC error did not independently identify the rejection reason.

## Verified rollback

Bootout removed `system/com.ellis.fa01.smoketest.daemon`. The system launchd listing no longer showed the FA01 job or `com.ellis.fa01.smoketest.mach` endpoint, and PID `98602` no longer existed.

The installed daemon and plist matched their recorded SHA-256 hashes and file identities before guarded removal. Both paths were independently confirmed absent afterward.

| Removed path | Recorded device:inode |
|---|---|
| `/Library/PrivilegedHelperTools/FA01SmokeTestDaemon` | `16777233:64771753` |
| `/Library/LaunchDaemons/com.ellis.fa01.smoketest.daemon.plist` | `16777233:64771754` |

## Retained evidence and custody

| Retained item | Owner | Mode | Device:inode |
|---|---|---|---|
| `/private/var/log/com.ellis.fa01.smoketest.daemon` | `root:wheel` | `700` | `16777233:64771647` |
| `/private/var/log/com.ellis.fa01.smoketest.daemon/stdout.log` | `root:wheel` | `600` | `16777233:64771648` |
| `/private/tmp/fa01-traditional.xFJuynQq` | UID `501` | `700` | `16777233:64770552` |
| `/private/tmp/fa01-traditional.xFJuynQq/bin` | UID `501` | `700` | `16777233:64770553` |

A read-only administrator check confirmed the retained stdout log is a regular file with the recorded metadata. All three retained executable hashes were reverified after rollback. Their signatures were verified against Apple Development certificate SHA-1 fingerprint `45A4067FE22ED8F5FC3F82FAC7A12499AB8E941C` at handoff.

| Retained executable | SHA-256 |
|---|---|
| `AuthorizedClient` | `1250d9723fc74485afcc0b9b3be85dc6907696a9b9a6a4c6d43a1f38a32ec876` |
| `FA01SmokeTestDaemon` | `8807d1b7d9198a4b2568d80deaf06f7d02ad598338b990dd3eda456cd1ef4d11` |
| `UnauthorizedClient` | `c5395b32069e4171f174514a8fcf26c0b510c2f66d090a21f5babcfd2b688b44` |
