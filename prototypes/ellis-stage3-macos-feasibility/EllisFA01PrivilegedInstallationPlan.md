# Ellis Stage 3 — Corridor 17 — FA01 Privileged Installation Plan

## Classification

Design and authorization-preparation only.

This document does not authorize privileged installation, daemon registration, administrator approval, service execution, or deployment.

## Verified Baseline

- Repository branch: feature/support-source-references-runtime
- Verified checkpoint: d432867f5
- Signed XPC runtime feasibility: previously verified
- ServiceManagement daemon API: compiled
- Disposable app packaging: verified
- Local Apple Development signing: verified
- Notarization: not performed
- Privileged execution: not tested

## Critical Filesystem Observation

The inspected /Applications directory is owned by root:admin and has mode 775.

Therefore, installing an application directly beneath /Applications does not, by itself, demonstrate resistance to modification by members of the admin group.

The proposed test must verify the actual executable, configuration, and every relevant parent directory against the intended attacker capabilities.

## Proposed Disposable Installation Layout

All paths are proposed and must be verified absent before installation.

Application bundle:
  /Applications/EllisFA01Feasibility.app

Protected service executable:
  /Library/PrivilegedHelperTools/com.ellis.fa01.feasibility

Protected configuration directory:
  /Library/Application Support/EllisFA01Feasibility

Protected configuration record:
  /Library/Application Support/EllisFA01Feasibility/configuration.json

Protected authority and digest pin:
  /Library/Application Support/EllisFA01Feasibility/authority.json

LaunchDaemon label:
  com.ellis.fa01.feasibility

The application bundle is not automatically a protected execution boundary because of the observed /Applications permissions.

The executable's final location, ownership, signature, parent-directory permissions, and launchd configuration must be verified before the proposed design can be accepted.

The protected configuration directory must be root-owned and inaccessible for mutation by the unprivileged requesting client.

No configuration authority or digest pin may be accepted from an untrusted requesting client.

## Packaging Decision Required

SMAppService requires a signed application bundle containing a LaunchDaemon plist and requires notarization for applications containing LaunchDaemons.

Its registration and administrator-approval workflow must not be confused with direct legacy LaunchDaemon installation.

The existing disposable packaging probe does not establish that a separate executable under /Library/PrivilegedHelperTools is compatible with the proposed SMAppService bundle configuration.

Choose and verify one supported packaging and installation model before attempting privileged testing.

Do not combine SMAppService registration with manually installed LaunchDaemon files without a separately reviewed justification.

## Preinstallation Gates

1. Confirm the repository remains at the verified baseline.
2. Confirm all proposed target paths are absent.
3. Confirm no conflicting launchd label is registered.
4. Confirm the exact executable and plist contents.
5. Verify local signing and any required notarization.
6. Verify that the chosen packaging model is supported.
7. Define the authority-provisioning procedure independently of the requesting client.
8. Define expected owner, group, permissions, and parent-directory protections.
9. Define a test-specific administrator authorization boundary.
10. Define a complete cleanup and rollback procedure.

Failure of any gate blocks installation.

## Proposed Acceptance Tests

1. Verify actual daemon execution identity.
2. Verify signed executable identity.
3. Verify persistent configuration ownership and permissions.
4. Verify authorized XPC client acceptance.
5. Verify unauthorized XPC client rejection before delegate execution.
6. Verify unauthorized same-user configuration mutation denial.
7. Verify unauthorized deletion and replacement denial.
8. Verify configuration persistence across legitimate service restart.
9. Verify fail-closed behavior for missing or invalid configuration.
10. Verify fail-closed peer identity handling after restart.
11. Verify service removal and complete restoration of the pretest state.

Tests must distinguish operating-system enforcement from application-level checks.

## Rollback and Failure Containment

Stop after the first failure that invalidates the installation model or safety assumptions.

Do not attempt speculative repairs to a privileged installation.

Never overwrite an existing application, helper, configuration directory, or LaunchDaemon.

Before installation, record the exact created paths and registration state.

Rollback must stop the disposable service, unregister it through the supported mechanism, remove only artifacts created by the authorized test, and verify that no service remains registered.

Rollback must not delete or modify unrelated system files.

If cleanup cannot be safely established, stop and request explicit authorization for the proposed recovery action.

Preserve the verified repository checkpoint independently of privileged system cleanup.

## Explicit Authorization Boundary

No privileged operation may occur until the packaging model, exact target paths, signing requirements, configuration authority, acceptance tests, and rollback procedure are independently reviewed.

A separate authorization must identify the privileged actions being approved.

Authorization to build disposable artifacts does not authorize installation or registration.

## Current Status

- Installation plan: proposed
- Packaging model: unresolved
- Notarization: not performed
- Privileged installation: not authorized
- Daemon registration: not authorized
- OS-protected configuration: not established
- Unauthorized mutation resistance: unverified
- Restart behavior: unverified
- Fail-closed identity handling: unverified
- FA01: OPEN
- Corridor 17: OPEN
- G4: OPEN
- G5: UNSATISFIED
- macOS-enforced trust isolation: INCOMPLETE
