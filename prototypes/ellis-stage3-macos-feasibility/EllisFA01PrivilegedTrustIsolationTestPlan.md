# Ellis Stage 3 — Corridor 17 — FA01 Privileged Trust-Isolation Test Plan

## 1. Classification and Authorization

Status: PLANNING ONLY

Authorized:
- Architecture and contract reconciliation
- Read-only inspection
- Threat-model and acceptance-test preparation
- Provisioning procedure design
- Rollback and recovery planning
- Documentation

Not authorized:
- Privileged operations or sudo
- Production trust provisioning
- Protected filesystem creation or modification
- Ownership or permission changes
- Application installation
- SMAppService registration
- launchctl bootstrap
- Administrator approval
- Production signing or notarization
- Deployment

This plan grants no execution authority.

## 2. Engineering Baseline

Repository: motherboard-systems-hq-clean
Branch: feature/support-source-references-runtime
Verified HEAD: f305d748b4af643c1a8b0845a99a4ba3350eeeec

Preserve existing uncommitted work, including:
- EllisFA01DisposableProtectedConfigurationLoaderTests.sh
- EllisFA01DisposableLaunchAgent.plist
- EllisFA01SignedXPCRuntime.swift
- All unrelated repository modifications

The disposable configuration loader passed 13 assertions, including
authority-file and configuration-file ownership mismatch rejection.

These results do not establish production OS-enforced isolation.

## 3. Selected Architecture

Service model: SMAppService bundled LaunchDaemon.

Proposed application:
  /Applications/EllisFA01Feasibility.app

Current verified bundled executable:
  Contents/MacOS/FA01VerifiedDaemonRuntime

Bundled LaunchDaemon plist:
  Contents/Library/LaunchDaemons/com.ellis.fa01.feasibility.plist

LaunchDaemon label:
  com.ellis.fa01.feasibility

Mach service:
  com.ellis.fa01.feasibility

The verified plist specifies:
- BundleProgram: Contents/MacOS/FA01VerifiedDaemonRuntime
- KeepAlive: false
- RunAtLoad: false
- MachServices: com.ellis.fa01.feasibility

Historical FA01DaemonProbe references are not the current executable
contract.

Do not substitute manual /Library/LaunchDaemons installation or combine
SMAppService registration with legacy launchctl bootstrap.

## 4. Verified Host Findings

Observed:
- /Applications is root:admin, mode 0775.
- The inspected user belongs to the admin group.
- /Library is root:wheel, mode 0755.
- /Library/Application Support is root:admin, mode 0755.
- /Applications/EllisFA01Feasibility.app was absent.
- /Library/Application Support/EllisFA01Feasibility was absent.
- System service registration was not observed.

Consequences:
- The application executable's mutation resistance is unproven.
- No protected configuration exists.
- No production authority has been provisioned.
- No privileged daemon execution has been demonstrated.

The application installation boundary must be evaluated against the
defined attacker, including the observed admin-group write capability.

## 5. Proposed Persistent Configuration

Directory:
  /Library/Application Support/EllisFA01Feasibility

Signed provisioning envelope:
  /Library/Application Support/EllisFA01Feasibility/configuration.json

Independent trust material:
  /Library/Application Support/EllisFA01Feasibility/authority.json

Candidate ownership:
  root:wheel

Candidate directory mode:
  0755 or more restrictive

Candidate file mode:
  0644 or more restrictive

These are unapproved candidates, not installation instructions.

The final policy must be determined from the actual daemon execution
identity and required read access.

No signing private key belongs in the daemon configuration.

## 6. Independent Authority Requirements

The authority public key, installation identity, and canonical SHA-256
record digest must be established independently of the requesting client
and the candidate signed envelope.

The client must not select or replace these trust inputs.

No trust authority may be derived from:
- Client arguments
- Environment variables
- Candidate provisioning records
- Caller-controlled configuration

The current IndependentTrustSource.load() deliberately throws
notProvisioned.

Preserve this fail-closed implementation until a separate production
implementation authorization is granted.

## 7. Protected Loading Requirements

A future authorized implementation must:
1. Use fixed configuration paths.
2. Reject symlink redirection.
3. Validate file types and ownership.
4. Validate permissions and link counts.
5. Account for parent-directory replacement capabilities.
6. Inspect relevant ACLs and filesystem flags.
7. Address time-of-check/time-of-use races.
8. Reject malformed or inconsistent authority material.
9. Verify the signed provisioning envelope.
10. Verify installation identity and permitted operation.
11. Verify the canonical digest pin.
12. Fail closed before XPC listener activation on any required failure.

The disposable loader's successful tests are supporting design evidence,
not proof that the production filesystem boundary is protected.

## 8. Executable Identity and Signing Gate

Before privileged testing:
- Verify the exact bundled executable and plist relationship.
- Determine the actual daemon execution identity.
- Verify the application and daemon signing identities.
- Resolve the Developer ID signing and notarization path.
- Verify executable ownership and replacement resistance.
- Define the permitted XPC client signing policy.
- Replace no production signing policy under planning authorization.

The current XPC signing requirement uses a disposable client identifier.
It is not approved as a production identity policy.

Developer ID signing availability and notarization readiness remain
unverified.

## 9. Future OS-Enforcement Acceptance Tests

All tests below require a separate execution authorization.

A. Configuration protection:
- Verify directory and file ownership, modes, ACLs, and flags.
- Demonstrate OS denial of unauthorized file modification.
- Demonstrate OS denial of unauthorized file replacement.
- Demonstrate OS denial of unauthorized file deletion.
- Demonstrate resistance to unauthorized path redirection.

B. Executable protection:
- Verify installed application and executable ownership.
- Demonstrate resistance to executable replacement by the defined attacker.
- Evaluate the observed /Applications admin-group write boundary.

C. Independent trust:
- Reject missing authority material.
- Reject substituted authority material.
- Reject installation identity mismatch.
- Reject digest mismatch.
- Reject malformed configuration.
- Reject unauthorized operations.
- Reject forged signatures.

D. Operational service:
- Verify actual daemon execution identity.
- Verify valid signed-client acceptance.
- Verify unauthorized-client rejection.
- Determine the server-side rejection stage.
- Verify unauthorized mutation denial.
- Verify listener activation only after successful trust validation.

E. Restart:
- Verify legitimate restart retains valid trust.
- Verify missing or invalid persistent trust fails closed.
- Verify unauthorized client identity remains rejected after restart.

Each result must distinguish OS-enforced denial from application-level
validation.

## 10. Pre-Execution Safety Gates

Before any privileged test:
1. Reverify repository HEAD and worktree preservation.
2. Inventory all intended system paths.
3. Confirm target paths are absent or stop.
4. Confirm service registration state.
5. Verify exact executable and signing identities.
6. Resolve administrator-group executable mutation risk.
7. Approve ownership and permissions.
8. Approve independent authority provisioning.
9. Approve exact acceptance-test procedures.
10. Approve rollback and cleanup.
11. Obtain separate explicit privileged-execution authorization.

Failure of any required gate blocks execution.

## 11. Rollback and Failure Containment

Preserve the last known stable repository baseline.

Do not overwrite existing applications, helpers, configuration, or
LaunchDaemon artifacts.

Record every artifact created by any future authorized test.

Use supported SMAppService unregistration procedures.

Do not manually remove LaunchDaemon files as a substitute for supported
service unregistration.

Remove only artifacts created by the authorized test.

Verify the service is no longer registered or running.

Stop immediately if safety assumptions fail.

Limit consecutive failed builds to three per hypothesis.

If failure evidence does not justify the next action, revert to the
stable checkpoint rather than layering speculative fixes.

If safe cleanup cannot be established, stop and request explicit
recovery authorization.

## 12. Separate Execution Authorization Gate

A future authorization request must identify:
- Exact system paths
- Exact files to create
- Ownership and permission changes
- Provisioning method
- Executable and signing identity
- Service registration procedure
- Acceptance tests
- Rollback procedure

This document does not satisfy that authorization gate.

## 13. Current Status

DISPOSABLE_LOADER_OWNERSHIP_HARDENING=VALIDATED
DISPOSABLE_LOADER_ASSERTIONS=13_PASSED
TRUST_ISOLATION_TEST_PLAN=PREPARED
PRODUCTION_TRUST=NOT_PROVISIONED
OS_PROTECTED_CONFIGURATION=NOT_ESTABLISHED
PRIVILEGED_OPERATIONS=NOT_AUTHORIZED
INSTALLATION=NOT_AUTHORIZED
REGISTRATION=NOT_AUTHORIZED
DEPLOYMENT=NOT_AUTHORIZED
MACOS_ENFORCED_TRUST_ISOLATION=OPEN
CORRIDOR_17=OPEN
STAGE_3=OPEN
