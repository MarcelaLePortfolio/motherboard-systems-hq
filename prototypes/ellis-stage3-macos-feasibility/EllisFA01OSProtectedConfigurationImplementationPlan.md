# Ellis Stage 3 — Corridor 17 — FA01 OS-Protected Configuration Implementation Plan

## 1. Authorization Classification

IMPLEMENTATION_PLANNING_ONLY

Authorized:
- Architecture reconciliation.
- Filesystem protection planning.
- Trust-source implementation planning.
- Threat-model analysis.
- Acceptance-test design.
- Rollback planning.
- Documentation.

Not authorized:
- Production trust provisioning.
- Privileged filesystem creation or modification.
- Ownership or permission changes.
- Production credential generation.
- XPC activation.
- SMAppService registration.
- launchctl bootstrap.
- Privileged installation.
- Notarization.
- Deployment.

This document grants no execution authority.

## 2. Verified Repository Checkpoint

Repository:
motherboard-systems-hq-clean

Branch:
feature/support-source-references-runtime

Planning baseline:
253e42cc1

Previously verified:
- FA01 daemon cryptographic verification.
- Daemon-integrated verification.
- Fail-closed unprovisioned startup.
- LaunchDaemon plist validation.
- Independent trust-source design.
- Proposed filesystem-boundary inspection.

Not verified:
- OS-protected configuration.
- Independent production authority provisioning.
- Protected persistent trust loading.
- Unauthorized filesystem mutation resistance.
- Operational daemon restart recovery.
- Privileged daemon execution.
- Operational XPC authentication.

## 3. Selected Architecture

Preserve the existing SMAppService bundled-LaunchDaemon architecture.

Application:
/Applications/EllisFA01Feasibility.app

Bundled executable:
/Applications/EllisFA01Feasibility.app/Contents/MacOS/FA01DaemonProbe

Bundled LaunchDaemon plist:
/Applications/EllisFA01Feasibility.app/Contents/Library/LaunchDaemons/com.ellis.fa01.feasibility.plist

LaunchDaemon label:
com.ellis.fa01.feasibility

Do not substitute manual installation into /Library/LaunchDaemons.

Do not combine SMAppService registration with legacy manual bootstrap.

## 4. Proposed Configuration Boundary

Directory:
/Library/Application Support/EllisFA01Feasibility

Signed provisioning envelope:
configuration.json

Independent trust authority and digest pin:
authority.json

These paths were absent during the verified inspection.

Observed parent-directory permissions:

/Library
Owner: root
Group: wheel
Mode: 755

/Library/Application Support
Owner: root
Group: admin
Mode: 755

The inspected user belongs to the admin group.

Neither observed parent directory granted group write permission.

These observations do not establish protection for files that do not exist.

## 5. Proposed Ownership Policy

The intended configuration directory and authoritative files must be
owned by a separately authorized privileged provisioning principal.

Candidate ownership:
root:wheel

Candidate directory mode:
0755 or more restrictive, subject to daemon read requirements.

Candidate configuration file mode:
0644 or more restrictive, subject to daemon read requirements.

Candidate authority file mode:
0644 or more restrictive, subject to daemon read requirements.

These are planning candidates, not approved deployment settings.

No private signing key should be stored in the daemon configuration.

The daemon requires only the independently trusted public authority,
installation identity, and canonical digest pin.

Before implementation, determine the actual daemon execution identity,
required read access, and whether tighter file modes are compatible.

All relevant parent directories, symlinks, ACLs, file flags, and
replacement paths require inspection.

Filesystem mode bits alone do not establish the complete boundary.

## 6. Independent Trust Authority

The requesting application must not establish trusted authority.

The signed provisioning envelope must not supply its own authoritative
verification key.

The trusted authority public key, installation identity, and canonical
digest pin must be independently established.

The daemon must reject missing, malformed, inconsistent, or
caller-substituted trust inputs.

The existing IndependentTrustSource.load() remains intentionally
unprovisioned until a separately authorized implementation.

No environment-variable, command-line, or client-supplied authority
substitution is permitted.

No production authority loader is implemented by this plan.

## 7. Protected File Loading Requirements

A future authorized implementation must:

1. Use fixed, independently controlled configuration paths.
2. Reject symlink-based path redirection.
3. Verify expected file types.
4. Verify ownership and permissions before trusting content.
5. Account for parent-directory mutation capabilities.
6. Reject malformed authority and configuration records.
7. Verify the provisioning signature against independent authority.
8. Verify installation identity and permitted operation.
9. Verify the canonical SHA-256 digest pin.
10. Fail closed before XPC listener activation on any required failure.

The design must address time-of-check/time-of-use races.

Path inspection followed by unrestricted reopening is insufficient.

The exact safe-opening strategy requires implementation review.

## 8. Threat Model

In scope:
- Same-user unprivileged processes.
- Unauthorized requesting applications.
- Caller-controlled authority substitution.
- Caller-controlled digest substitution.
- Unauthorized configuration modification.
- Unauthorized configuration deletion.
- Unauthorized configuration replacement.
- Path redirection.
- Restart with missing or invalid persistent state.

Out of scope:
- Compromised root.
- Deliberately elevated administrator actions.
- Arbitrary privileged malware.
- Hardware-backed trust guarantees.
- Production credential compromise.

## 9. Implementation Sequence

Phase A — Contract reconciliation:
- Confirm daemon identity and read requirements.
- Confirm authoritative file formats.
- Confirm installation identity source.
- Confirm digest-pinning semantics.
- Confirm selected SMAppService packaging assumptions.

Phase B — Disposable loader design:
- Specify strict parsing.
- Specify safe file opening.
- Specify ownership and permission validation.
- Specify fail-closed errors.
- Specify caller-independence requirements.

Phase C — Disposable validation design:
- Use temporary files and ephemeral signing keys.
- Verify correct authority acceptance.
- Verify forged authority rejection.
- Verify malformed file rejection.
- Verify installation mismatch rejection.
- Verify digest mismatch rejection.
- Verify symlink redirection rejection.
- Verify unsafe ownership or permissions rejection where testable.
- Verify missing configuration rejection.
- Verify restart behavior without implicit authority recovery.

Phase D — Privileged implementation gate:
- Review actual filesystem paths.
- Review executable identity and signing.
- Review ownership policy.
- Review protected provisioning procedure.
- Review exact mutation-resistance tests.
- Review cleanup and rollback.
- Obtain separate explicit authorization.

Phase D is not authorized by this document.

## 10. Required OS-Enforcement Evidence

The following must be demonstrated separately from cryptographic checks:

- The protected configuration exists with verified ownership.
- An unprivileged same-user process cannot modify it.
- An unprivileged same-user process cannot replace it.
- An unprivileged same-user process cannot delete it.
- An unprivileged same-user process cannot redirect its path.
- Legitimate daemon restart preserves valid trust.
- Invalid or missing configuration fails closed after restart.

Tests must distinguish operating-system denial from application-level
rejection.

A disposable simulation cannot satisfy these production OS-enforcement
requirements.

## 11. Rollback and Failure Containment

Preserve the last verified repository baseline.

Do not overwrite existing system artifacts.

Before any future privileged operation, inventory the exact target paths
and registration state.

Define cleanup for only artifacts created by an authorized test.

Use supported SMAppService unregistration procedures.

Do not manually remove LaunchDaemon files as a substitute for supported
service unregistration.

Stop immediately if an installation safety assumption fails.

Limit attempts to three consecutive failed builds per hypothesis.

If failure evidence does not identify a justified next step, revert to
the last stable implementation checkpoint.

No speculative layered repairs.

## 12. Explicit Future Authorization Gate

Before any protected configuration is created or any privileged
operation occurs, require a separate authorization identifying:

- Exact system paths.
- Exact files to create.
- Exact ownership and permission changes.
- Exact provisioning method.
- Exact executable and signing identity.
- Exact tests.
- Exact rollback procedure.

Planning authorization does not imply implementation authorization.

## 13. Current Status

OS_PROTECTED_CONFIGURATION_IMPLEMENTATION_PLAN=DOCUMENTED
OS_PROTECTED_CONFIGURATION=NOT_ESTABLISHED
INDEPENDENT_TRUST_SOURCE_DESIGN=COMPLETED
PRODUCTION_TRUST=NOT_PROVISIONED
PRIVILEGED_OPERATIONS=NOT_ATTEMPTED
XPC_ACTIVATION=NOT_ATTEMPTED
DEPLOYMENT=NOT_ATTEMPTED

FA01=OPEN
CORRIDOR_17=OPEN
G4=OPEN
G5=UNSATISFIED
MACOS_ENFORCED_TRUST_ISOLATION=INCOMPLETE
