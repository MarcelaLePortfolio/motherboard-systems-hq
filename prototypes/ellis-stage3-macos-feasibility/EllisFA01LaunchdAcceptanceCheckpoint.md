# Ellis FA01 — Current-Daemon Launchd Acceptance Checkpoint

## Verified baseline

- Branch: `feature/support-source-references-runtime`
- Runtime-test commit: `8668c72c0`
- Execution domain: disposable, unprivileged macOS user-domain launchd service
- Daemon under test: temporary source-adapted copy of the current verified daemon
- Production daemon and configuration: unchanged

## Verified outcomes

The current-daemon disposable XPC acceptance harness completed successfully and was independently rerun against the same repository baseline.

- Temporary signed cryptographic fixtures generated successfully.
- Temporary current-daemon and client binaries compiled and passed code-signature verification.
- Static signing requirements distinguished authorized and unauthorized client identities.
- User-domain launchd service registered and activated the current-daemon listener.
- First authorized client validated successfully.
- Mutation request was denied.
- Unauthorized client was rejected.
- Second authorized client validated successfully after rejection.
- Second mutation request was denied.
- Temporary launchd service was removed.
- Post-test service absence was verified.
- Repository HEAD remained `8668c72c0` during the reproducibility run.

## Scope and limitations

This checkpoint establishes reproducible disposable launchd-managed execution and operational XPC client acceptance/rejection for the temporary current-daemon copy.

It does not establish production macOS-enforced trust isolation, OS-protected configuration, production provisioning, system-domain launchd registration, privileged execution, or deployment.

Unauthorized-client rejection was observed at the client boundary; this checkpoint does not independently establish the precise server-side rejection stage.

## Corridor status

- Disposable current-daemon launchd acceptance: VERIFIED
- Current-daemon runtime reproducibility: VERIFIED
- Production trust isolation: INCOMPLETE
- Production provisioning: NOT ATTEMPTED
- System-domain registration: NOT ATTEMPTED
- Privileged operations: NOT ATTEMPTED
- FA01: OPEN
- Corridor 17: OPEN

Further work requires a separately scoped, evidence-based decision. No production action is authorized by this checkpoint.
