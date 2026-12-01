# Ellis Stage 3 — Corridor 17 — FA01 Independent Trust-Source Design

## Classification

DESIGN_ONLY
DISPOSABLE_VALIDATION_AUTHORIZED
PRODUCTION_PROVISIONING_NOT_AUTHORIZED

Baseline: 4ca4b2066

## Evidence

The existing synthetic trust-anchor registry accepts provisioning only when a
record is signed by an independently configured P-256 authority.

The protected synthetic provisioning actor maintains authoritative state only
within its lifetime. Its diagnostic snapshot is not authoritative and does not
restore enrollment after restart.

The FA01 daemon requires three independent trust inputs:

1. Trusted P-256 authority public key.
2. Expected installation identity.
3. SHA-256 digest pin for the canonical provisioning record.

The daemon's IndependentTrustSource.load() currently throws notProvisioned.

The daemon's Verification.load(trust:) already validates the signed record
against these three inputs.

## Architectural invariant

The signed provisioning record must not establish or replace the authority
that verifies it.

The requesting application must not select the trusted authority, expected
installation identity, or canonical digest pin.

No authority may be inferred from a candidate record, client argument,
environment variable, or caller-controlled configuration.

A cryptographically valid signature alone does not establish that the trust
source is independently controlled or OS protected.

## Proposed disposable design

Use an isolated test harness with ephemeral P-256 signing keys and temporary
fixtures.

Supply the authority public key, installation identity, and canonical digest
independently of the candidate signed envelope.

Exercise the existing daemon verification implementation rather than copying
its cryptographic checks into another verifier.

Do not introduce a production trust-loader implementation.

Do not alter the daemon's no-argument launch contract.

Do not use environment variables as production trust authority.

Do not write trust configuration under /Library.

Do not activate the daemon's XPC listener.

## Disposable validation requirements

The next bounded validation must establish:

1. Missing trust inputs fail closed.
2. A correctly signed record is accepted with independently supplied inputs.
3. A candidate record cannot replace the trusted signing authority.
4. An incorrect installation identity is rejected.
5. An incorrect digest pin is rejected.
6. A modified signed record is rejected.
7. A valid signature for an unauthorized operation is rejected.
8. A malformed trust fixture is rejected.
9. A new test process does not inherit authoritative enrollment merely
   because a diagnostic snapshot exists.

Tests must use temporary files and ephemeral keys only.

## Evidence boundaries

The existing daemon-integrated cryptographic tests establish verification
behavior but not independent OS-controlled trust provisioning.

The synthetic provisioning actor establishes an in-process capability model,
not a macOS process-isolation guarantee.

Temporary filesystem permissions are not proof of OS-protected configuration.

No disposable validation result may be reported as production trust isolation.

## Deferred production requirements

- Independent trusted authority provisioning.
- OS-protected configuration and ownership enforcement.
- Daemon runtime positive-path startup.
- Authenticated XPC client acceptance.
- launchd-managed execution.
- Privileged installation and deployment verification.

These require separate authorization and appropriate native evidence.

## Current governance

INDEPENDENT_TRUST_SOURCE_DESIGN=DOCUMENTED
DISPOSABLE_TRUST_SOURCE_VALIDATION=NOT_YET_EXECUTED
PRODUCTION_TRUST=NOT_PROVISIONED
OS_PROTECTED_CONFIGURATION=NOT_ESTABLISHED
XPC_ACTIVATION=NOT_ATTEMPTED
PRIVILEGED_OPERATIONS=NOT_ATTEMPTED

FA01=OPEN
CORRIDOR_17=OPEN
G4=OPEN
G5=UNSATISFIED
MACOS_ENFORCED_TRUST_ISOLATION=INCOMPLETE
