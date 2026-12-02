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

## 13. Privileged Acceptance-Test Specification

### 13.1 Classification and Baseline

This section defines acceptance criteria for a future, separately
authorized privileged test. It does not authorize implementation,
installation, registration, administrator approval, signing,
notarization, provisioning, privileged operations, or deployment.

Published design checkpoint:
- Repository: motherboard-systems-hq-clean
- Branch: feature/support-source-references-runtime
- Baseline: 6382b3627
- Architecture: SMAppService bundled LaunchDaemon
- Executable: Contents/MacOS/FA01VerifiedDaemonRuntime
- LaunchDaemon label: com.ellis.fa01.feasibility
- Mach service: com.ellis.fa01.feasibility

The historical engineering baseline in Section 2 is retained as
historical evidence. The published checkpoint above governs this
documentation update.

The existing fail-closed production implementation and disposable
client signing requirement must remain unchanged until separately
authorized implementation work.

### 13.2 Gate A — Protected Installation Boundary

Candidate application location:
  /Library/PrivilegedHelperTools/EllisFA01Feasibility.app

This is a design candidate, not an approved installation location.

The previously proposed /Applications location is not an accepted
protection boundary based solely on its observed ownership and mode:
root:admin, 0775, with the inspected user belonging to admin.

Before execution, the acceptance procedure must identify:
- Exact application and executable paths
- Every relevant parent directory
- Owner, group, mode, ACLs, flags, and symlink state
- Directory replacement and rename capabilities
- Hard-link and path-redirection risks where applicable
- Defined attacker identity and effective group membership
- Actual daemon execution identity
- Exact proposed ownership and permission policy

PASS requires demonstrated resistance to unauthorized modification,
rename, deletion, replacement, and path redirection throughout the
relevant executable and bundle path.

FAIL occurs if the defined attacker can replace or redirect any
authoritative executable component.

Metadata inspection alone is not an OS-enforcement PASS.

### 13.3 Gate B — Signing and Notarization

Required evidence:
- Approved distribution signing identity
- Verified signatures of the application and nested executable
- Consistent designated requirements and expected Team ID
- Successful notarization for the selected application bundle
- Applicable notarization ticket and assessment evidence
- Verified signing requirements for permitted XPC clients

The previously observed Apple Development identity does not establish
Developer ID distribution readiness.

PASS requires independently verified signing and notarization
evidence for the exact tested artifact.

FAIL occurs on missing, invalid, inconsistent, or unapproved signing
or notarization evidence.

No certificate installation, credential provisioning, signing, or
notarization is authorized by this document.

### 13.4 Gate C — SMAppService Runtime Compatibility

The selected model remains a bundled LaunchDaemon registered through
SMAppService. Manual installation into /Library/LaunchDaemons and
legacy launchctl bootstrap are excluded.

Future authorized evidence must establish:
- The exact installed application location
- The bundled LaunchDaemon plist and BundleProgram relationship
- Successful SMAppService registration
- Required administrator approval
- Actual daemon launch and execution identity
- Expected Mach service availability
- Correct behavior after reboot and before user login, where required
- Supported unregistration and post-unregistration service state

Registration, approval, activation, and boot-time availability must
be recorded as separate observations.

PASS requires successful operation from the selected location across
the approved lifecycle, including required boot-time behavior.

FAIL occurs if the selected location cannot satisfy the lifecycle.

Disposable bundle construction and SDK-header inspection establish
static packaging compatibility only. They cannot satisfy this gate.

### 13.5 Gate D — Independent Persistent Trust

The trusted authority public key, installation identity, and
canonical SHA-256 record digest must be established independently
of the requesting client and signed provisioning envelope.

Candidate persistent paths:
  /Library/Application Support/EllisFA01Feasibility/configuration.json
  /Library/Application Support/EllisFA01Feasibility/authority.json

Required future evidence:
- Approved independent provisioning principal and method
- Fixed, protected trust-material paths
- Verified ownership, permissions, ACLs, flags, and parent paths
- Verified authority public key and installation identity
- Verified canonical digest pin
- Valid signed-envelope acceptance
- Missing-authority rejection
- Substituted-authority rejection
- Installation-identity mismatch rejection
- Digest mismatch rejection
- Malformed-record and forged-signature rejection
- Unauthorized-operation rejection
- Fail-closed behavior before XPC listener activation
- Persistence of valid trust after restart
- Continued rejection of invalid trust after restart

PASS requires independently provisioned trust and successful
positive and negative acceptance tests.

FAIL occurs if caller-controlled data can establish or replace
authoritative trust, or if invalid trust permits listener activation.

IndependentTrustSource.load() must remain fail-closed until a
separately authorized production implementation.

### 13.6 Gate E — OS-Enforced Replacement Resistance

The future acceptance procedure must define the unprivileged
attacker's identity, groups, filesystem capabilities, and attempted
mutations before execution.

Test targets must include:
- Application bundle and enclosing directories
- Bundled daemon executable
- Bundled LaunchDaemon plist
- Protected configuration record
- Independent authority material
- Relevant parent-directory replacement paths

Record each attempted mutation, its exact target, process identity,
operating-system result, and post-attempt integrity verification.

PASS requires demonstrated OS-level denial of unauthorized mutation
and replacement under the defined attacker model.

FAIL occurs if any required protected target can be altered,
replaced, removed, or redirected by the attacker.

Application-level rejection, signature validation, and filesystem
metadata inspection are not substitutes for OS-enforced denial.

### 13.7 Gate F — Rollback and Recovery

Before any future execution:
- Inventory every intended system path and existing artifact
- Stop if a target is already present without an approved plan
- Record service registration and running state
- Define exact test-created artifacts and their ownership
- Approve supported SMAppService unregistration
- Approve cleanup limited to test-created artifacts
- Define recovery for interrupted registration or cleanup
- Define post-cleanup integrity and service-state checks

PASS requires verified unregistration, service termination,
authorized artifact cleanup, and preservation of preexisting state.

FAIL occurs if cleanup is incomplete, unauthorized artifacts are
affected, or the original state cannot be verified.

Do not substitute manual LaunchDaemon deletion for supported
SMAppService unregistration.

If safe rollback cannot be established, stop and obtain separate
recovery authorization.

### 13.8 Evidence and Decision Record

For every gate, the future test record must include:
- Gate identifier and exact acceptance criterion
- Authorized test scope and execution identity
- Baseline commit and relevant artifact hashes
- Exact paths and expected preconditions
- Commands or procedures approved before execution
- Observed result and supporting evidence
- PASS, FAIL, BLOCKED, or NOT_TESTED classification
- Cleanup outcome and remaining artifacts

Do not report a gate as PASS from assumptions, static packaging
tests, or evidence belonging to another gate.

All mandatory gates must PASS before macOS-enforced trust isolation
can be considered established.

### 13.9 Mandatory Stop Conditions

Stop immediately if:
- The repository baseline or worktree preservation check fails
- A target path or service registration unexpectedly exists
- The signing identity or notarization evidence is inadequate
- The defined attacker or ownership boundary is unresolved
- Independent provisioning authority is not approved
- An OS-level protection assumption fails
- A procedure requires an unapproved privileged action
- Rollback safety cannot be established
- Failure evidence does not support the next action

Preserve the three-consecutive-failed-builds-per-hypothesis rule.
Revert to the last known stable baseline when required rather than
layering speculative fixes.

A future privileged-execution authorization must separately identify
all exact paths, identities, provisioning steps, registration steps,
acceptance procedures, rollback actions, and recovery boundaries.

### 13.10 Design-Only Outcome

STATIC_PROTECTED_LOCATION_PROBE=PASSED
ALTERNATIVE_LOCATION_RUNTIME_COMPATIBILITY=UNVERIFIED
SIGNING_AND_NOTARIZATION=UNRESOLVED
INDEPENDENT_PERSISTENT_TRUST=NOT_PROVISIONED
OS_ENFORCED_REPLACEMENT_RESISTANCE=NOT_ESTABLISHED
PRIVILEGED_ACCEPTANCE_TESTS=NOT_AUTHORIZED
MACOS_ENFORCED_TRUST_ISOLATION=OPEN
CORRIDOR_17=OPEN
STAGE_3=OPEN

---

## 14. Current Status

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
