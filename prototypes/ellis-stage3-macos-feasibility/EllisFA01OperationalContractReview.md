# Ellis Stage 3 — Corridor 17 — FA01 Operational Contract Review

## Classification

Design-only reconciliation checkpoint.

No operational daemon correction, privileged installation, registration, notarization, or deployment is authorized by this document.

## Verified Baseline

- Branch: feature/support-source-references-runtime
- Repository checkpoint: 16d8f6362
- Disposable daemon compilation: verified
- Missing configuration fail-closed test: verified
- Malformed configuration fail-closed test: verified
- Valid configuration startup: not tested
- XPC client acceptance: not tested

## Finding 1 — Launch Contract Mismatch

The disposable daemon currently requires exactly three command-line arguments:

1. Executable path
2. server
3. Configuration path

The committed bundled LaunchDaemon plist identifies:

- BundleProgram: Contents/MacOS/FA01DaemonProbe
- Mach service: com.ellis.fa01.feasibility

The plist does not supply the required daemon arguments.

The executable currently referenced by BundleProgram is also the earlier ServiceManagement API probe, not the newly implemented disposable daemon runtime.

Therefore, the current bundle cannot be classified as an operational daemon package.

### Required Reconciliation

Before operational testing:

- Select the exact executable to be bundled.
- Define a single startup argument contract.
- Ensure the bundled plist and executable agree.
- Preserve the selected SMAppService bundled-LaunchDaemon architecture.
- Validate the resulting relationship without installation or registration.

## Finding 2 — Configuration Verification Gap

The disposable daemon currently parses:

- installationID
- authorityPublicKey
- configurationDigest

It checks that the installation identifier and authority string are nonempty and that the digest resembles a lowercase SHA-256 hexadecimal value.

It does not establish:

- Cryptographic validity of the authority public key
- Signature verification of an authorized provisioning record
- Digest equality against independently pinned trusted state
- Independent durable authority provisioning
- OS-protected configuration ownership
- Resistance to caller-controlled authority substitution
- Resistance to configuration replacement or rollback

The current validate operation compares the request against the parsed installation identifier.

This is not equivalent to cryptographically verified trust recovery.

### Existing Verified Design Reference

EllisSyntheticRestartSafeTrustRecovery.swift defines a synthetic verification model requiring:

- Independently configured P-256 authority public key
- Expected installation identifier
- Independently pinned SHA-256 digest
- Valid provisioning-record signature
- Matching canonical-record digest

That model is synthetic and does not itself establish OS-protected storage or operational daemon security.

### Required Reconciliation

Before positive-path startup testing:

- Define the exact trusted input contract.
- Keep authority and digest pins independent of requesting clients.
- Verify signatures and canonical-record digests before listener activation.
- Fail closed on missing, invalid, inconsistent, or substituted trust inputs.
- Keep all disposable test material outside protected system locations.

## Finding 3 — Operational Evidence Still Missing

The current results do not demonstrate:

- A functional launchd-managed daemon
- Successful authorized XPC client connection to this daemon
- Unauthorized peer rejection before delegate execution
- Restart-safe operational recovery
- OS-enforced configuration protection
- Privileged execution identity
- Executable replacement resistance
- Administrator-approved registration
- Complete privileged installation rollback

## Recommended Next Scope

Prepare a narrowly scoped, unprivileged implementation that reconciles the daemon executable, startup contract, and independently verified synthetic configuration.

Validate compilation, negative-path startup, positive-path startup, and signed-peer behavior separately.

Do not install, register, bootstrap, notarize, or perform privileged filesystem operations.

Implementation requires separate explicit authorization.

## Status

- Operational launch contract: UNRECONCILED
- Cryptographic configuration verification: NOT ESTABLISHED
- Disposable daemon compilation: VERIFIED
- Missing configuration fail-closed: VERIFIED
- Malformed configuration fail-closed: VERIFIED
- Valid configuration startup: NOT TESTED
- XPC client acceptance: NOT TESTED
- Privileged installation: NOT AUTHORIZED
- Daemon registration: NOT AUTHORIZED
- OS-protected configuration: NOT ESTABLISHED
- FA01: OPEN
- Corridor 17: OPEN
- G4: OPEN
- G5: UNSATISFIED
- macOS-enforced trust isolation: INCOMPLETE
