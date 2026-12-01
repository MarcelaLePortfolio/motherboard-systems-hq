# Ellis Stage 3 — Corridor 17 — FA01 Privileged Installation Plan

## Classification

Design and authorization-preparation only.

This document does not authorize privileged installation, daemon registration, administrator approval, service execution, or deployment.

## Verified Baseline

- Repository branch: feature/support-source-references-runtime
- Packaging decision checkpoint: a3b3389a0
- Signed XPC runtime feasibility: previously verified
- ServiceManagement daemon API: compiled
- Disposable application packaging: verified
- Local Apple Development signing: verified
- Developer ID Application signing identity: not found in the inspected keychain
- Notarization: not performed
- Privileged execution: not tested

## Selected Packaging Model

The SMAppService bundled-LaunchDaemon model is selected for continued design and unprivileged feasibility work.

Application bundle:
  /Applications/EllisFA01Feasibility.app

Bundled daemon executable:
  /Applications/EllisFA01Feasibility.app/Contents/MacOS/FA01DaemonProbe

Bundled LaunchDaemon plist:
  /Applications/EllisFA01Feasibility.app/Contents/Library/LaunchDaemons/com.ellis.fa01.feasibility.plist

LaunchDaemon label:
  com.ellis.fa01.feasibility

The executable under /Library/PrivilegedHelperTools proposed in an earlier plan is superseded by the selected bundled model.

Direct installation into /Library/LaunchDaemons is excluded from this model.

Do not combine SMAppService registration with manual legacy LaunchDaemon installation.

## Critical Filesystem Observation

The inspected /Applications directory is root:admin with mode 775.

The current user belongs to the admin group.

Therefore, the parent directory alone does not demonstrate resistance to executable replacement by an administrator-group member.

Before privileged testing, inspect and verify every relevant parent directory, application bundle component, executable, signature, ownership boundary, and applicable attacker capability.

The intended unprivileged attacker must not be able to replace the daemon executable or authoritative configuration.

This protection has not been demonstrated.

## Proposed Protected Configuration

Directory:
  /Library/Application Support/EllisFA01Feasibility

Configuration record:
  /Library/Application Support/EllisFA01Feasibility/configuration.json

Independent authority and record pin:
  /Library/Application Support/EllisFA01Feasibility/authority.json

These paths were observed absent.

The configuration must be provisioned independently of the requesting client.

The requesting client must not select or replace the installation identity, provisioning authority, trusted digest pin, or executable signing policy.

The configuration directory and files must have verified ownership, permissions, and parent-directory protection against the defined unprivileged attacker.

No protected configuration has been created.

## Signing and Notarization Gate

The installed toolchain provides swiftc, codesign, and notarytool.

The inspected keychain contains one valid Apple Development signing identity.

No Developer ID Application signing identity was found.

The selected SMAppService model requires a signed application and notarization for applications containing LaunchDaemons.

Local Apple Development signing does not establish notarization readiness.

Do not submit artifacts for notarization, provision credentials, install certificates, or initiate privileged registration without separately authorized procedures.

Notarization eligibility and the required distribution signing path remain unresolved.

## Operational Service Gate

The existing privileged-daemon feasibility executable only checks SMAppService API availability and exits.

It is not an operational persistent LaunchDaemon.

The separate signed-XPC prototype previously demonstrated authorized access, unauthorized pre-delegate rejection, and application-level mutation denial.

Those results do not demonstrate a privileged daemon using OS-protected persistent configuration.

Before privileged testing, verify an appropriate daemon entry point, Mach service configuration, independent policy loading, and fail-closed startup behavior using disposable unprivileged tests.

## Restart and Recovery Gate

Synthetic restart recovery has demonstrated validation using an independently supplied provisioning authority, installation identifier, and SHA-256 record pin.

The synthetic authority and pin originate from the test harness.

Their durable OS-protected provisioning has not been implemented.

The operational service must fail closed when the authority, pin, signed record, or expected installation identity is missing, malformed, or inconsistent.

Restart recovery, replacement resistance, deletion resistance, and rollback resistance require separate verification.

## Preinstallation Gates

1. Confirm the repository remains at a verified baseline.
2. Confirm the selected application and configuration paths remain absent.
3. Confirm the LaunchDaemon label is not registered.
4. Verify the exact bundled executable and LaunchDaemon plist.
5. Verify the BundleProgram path and Mach service relationship.
6. Verify a functional disposable daemon entry point.
7. Resolve the required signing and notarization path.
8. Verify executable ownership and mutation resistance for the defined attacker.
9. Define independent persistent authority provisioning.
10. Verify configuration ownership and mutation resistance.
11. Define the administrator approval and SMAppService registration sequence.
12. Define restart, identity rejection, and fail-closed acceptance tests.
13. Define exact cleanup and rollback procedures.
14. Obtain separate explicit authorization for privileged actions.

Failure of any gate blocks privileged testing.

## Proposed Acceptance Tests

1. Verify actual daemon execution identity and privilege.
2. Verify executable code-signing identity.
3. Verify authoritative configuration ownership and permissions.
4. Verify authorized XPC client acceptance.
5. Verify unauthorized XPC client rejection before delegate execution.
6. Verify unauthorized configuration mutation denial.
7. Verify unauthorized executable replacement denial.
8. Verify unauthorized configuration deletion and replacement denial.
9. Verify persistence across legitimate daemon restart.
10. Verify fail-closed startup with missing or invalid authority.
11. Verify fail-closed peer identity handling after restart.
12. Verify complete cleanup and restoration of the pretest state.

Tests must distinguish operating-system enforcement from application-level rejection.

## Rollback and Failure Containment

Stop after the first failure that invalidates the selected installation model or safety assumptions.

Do not layer speculative repairs onto a privileged installation.

Never overwrite an existing application, helper, configuration directory, or LaunchDaemon.

Before installation, record the exact created paths and registration state.

Rollback must use the supported SMAppService unregistration mechanism and remove only artifacts created by the explicitly authorized test.

Do not manually remove system LaunchDaemon files as a substitute for supported SMAppService unregistration.

Verify that the disposable daemon is no longer registered or running.

If safe cleanup cannot be established, stop and request explicit authorization for recovery.

Preserve the verified repository checkpoint independently of system cleanup.

## Explicit Authorization Boundary

No privileged operation may occur until packaging, executable identity, signing, notarization, configuration provisioning, acceptance tests, and rollback are independently reviewed.

A separate authorization must identify the exact privileged actions being approved.

Authorization for disposable compilation or local signing does not authorize installation or registration.

## Current Status

- Packaging model: SMAppService bundled LaunchDaemon selected for design
- Installation plan: reconciled with selected model
- Developer ID signing: not available in inspected identities
- Notarization readiness: unverified
- Operational daemon: not implemented
- Privileged installation: not authorized
- Daemon registration: not authorized
- OS-protected configuration: not established
- Unauthorized mutation resistance: unverified
- Operational restart behavior: unverified
- Fail-closed operational identity handling: unverified
- FA01: OPEN
- Corridor 17: OPEN
- G4: OPEN
- G5: UNSATISFIED
- macOS-enforced trust isolation: INCOMPLETE
