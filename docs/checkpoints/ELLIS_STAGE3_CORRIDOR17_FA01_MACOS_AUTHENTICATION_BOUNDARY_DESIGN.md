# Ellis Stage 3 — Corridor 17 — FA01
## Isolated MacBook Owner Authentication Boundary

STATUS: DESIGN_ONLY
IMPLEMENTATION_AUTHORIZED: NO
LIVE_AUTHENTICATION_AUTHORIZED: NO
CREDENTIAL_ENROLLMENT_AUTHORIZED: NO
SQLITE_INTEGRATION_AUTHORIZED: NO
PRODUCTION_INTEGRATION_AUTHORIZED: NO
DEPLOYMENT_AUTHORIZED: NO

FA01_TECHNICAL_CLOSURE: OPEN
G4: OPEN
G5: UNSATISFIED
CORRIDOR_17: OPEN
STAGE_3: OPEN

## 1. Purpose

Specify the minimum trusted authentication boundary for Ellis's
initial owner authorization on one existing MacBook.

This document establishes design requirements and unresolved
implementation decisions. It does not establish operational trust,
verify the owner, or authorize credential enrollment.

## 2. Scope

The MVP is limited to:

- One explicitly designated human owner.
- One existing MacBook.
- One isolated, personal-use, nonproduction Ellis installation.
- Initial owner authorization only.
- MacBook password plus fresh Touch ID.
- Installation-specific and operation-specific authorization.
- Single-use bootstrap consumption.
- Fail-closed verification.

The existing G4 and G5 gates remain unchanged.

Replacement-device migration, generalized recovery, multi-device
administration, and expanded compromised-host protections remain
outside this MVP.

## 3. Existing Verified Checkpoints

### SQLite bootstrap verification

Commit:
7dd4ee4e226d383f2c52b6cfd84de1259fe4edb2

Established:

- Atomic SQLite consumption and audit insertion.
- Replay rejection.
- Transaction rollback on audit insertion failure.
- State and installation-binding checks.
- Append-only audit protections.
- Passing isolated regression tests.

Not established:

- Independently authenticated owner identity.
- Trusted provenance of authority or authentication records.
- Cross-process concurrency guarantees.
- Restart durability under actual failure conditions.
- Production readiness.

### macOS simulation

Commit:
9b2365fe36e2eda1c24c796de466f4f4c92fa75d

Established:

- Simulation-only two-factor evidence contract.
- Rejection of missing, stale, substituted, and unverified factors.
- Fifteen passing simulation tests.

Not established:

- Actual password verification.
- Actual Touch ID verification.
- Trusted evidence origin.
- Operational owner authority.

### Native API availability

Commit:
045d0b22639ab12d337728ea2ab5e6a138e5a3b5

Established:

- Relevant macOS native authentication API declarations
  are available to the installed Swift toolchain.
- The noninteractive API probe compiles.

Not established:

- Successful native authentication.
- Proof of two distinct factors.
- Cryptographically verifiable authorization evidence.

## 4. Trust Boundary

The trust boundary must separate:

A. The requesting Ellis application.

B. The MacBook-controlled authentication verifier.

C. The trusted authorization evidence consumer.

D. The SQLite single-use bootstrap state.

The requesting application is not allowed to establish its own
authority by submitting a success flag, selecting a trusted key,
writing an authentication row, or declaring a verifier result valid.

The trusted verifier must be independently established before
its output is accepted as authoritative.

The SQLite consumer must reject evidence whose provenance cannot
be verified against that previously established trust.

## 5. Authentication Requirements

### Password factor

The design requires a separately verified MacBook password factor.

The selected mechanism must:

- Authenticate the intended MacBook account.
- Require a fresh verification event.
- Prevent another authentication method from silently substituting.
- Avoid recording or logging the password.
- Avoid storing a reusable copy of the MacBook password.
- Produce an authenticated result attributable to a trusted verifier.
- Fail closed when these properties cannot be established.

No supported implementation satisfying all these requirements
has yet been selected or demonstrated.

Authorization Services success is not sufficient by itself:
the selected right may be granted through mechanisms other
than a fresh password entry.

SecKeychainUnlock success is not sufficient by itself:
an already-unlocked keychain can produce success without
fresh password verification.

The system.login.console rule must not be repurposed for Ellis.

Direct password handling or account-password verification must
not be introduced without a separate, explicit design review
establishing an appropriate supported macOS mechanism.

### Touch ID factor

The proposed native direction is:

- LocalAuthentication.
- Biometric-only device-owner policy.
- Fresh LAContext per authorization attempt.
- Biometric reuse duration set to zero.
- No acceptance of password or companion-device substitution.
- Failure on cancellation, lockout, unavailability, or error.

This is a design direction, not a demonstrated runtime result.

A successful application-observed callback is not, on its own,
independently verifiable cryptographic evidence.

A future implementation must define how Touch ID authorization
is bound to an authenticated operation or protected key use.

### Combined requirement

Both factors must be independently established for the same
owner-authorization attempt.

A single general device-owner authentication result cannot
satisfy both requirements.

The design must reject:

- Password-only success.
- Touch ID-only success.
- Password fallback substituted for Touch ID.
- Cached or expired authentication.
- Authentication for a different installation.
- Authentication for a different operation.
- Evidence produced by an untrusted caller.
- Authentication results whose factor provenance is ambiguous.

## 6. Installation and Operation Binding

Each authorization attempt must have a verifier-controlled
challenge or equivalent unpredictable operation identifier.

The authorization context must include:

- Installation identifier.
- Authorization identifier.
- Explicit owner-bootstrap operation.
- Challenge identifier or nonce.
- Evidence issuance and expiry information.
- Expected verifier identity or trust anchor.

The verifier must validate the requested context before
producing authorization evidence.

The consumer must verify the same context before consumption.

Identifiers supplied by the requesting application are
claims until checked against independently established
installation and verifier state.

A caller-selected installation identifier must not become
trusted merely because it appears in a signed or stored record.

## 7. Trusted Evidence Provenance

A proposed evidence envelope contains:

- Protocol version.
- Verifier identifier.
- Installation identifier.
- Authorization identifier.
- Operation identifier.
- Challenge or nonce.
- Password-factor result and verification time.
- Touch ID-factor result and verification time.
- Issuance time.
- Expiration time.
- Integrity protection.

These are proposed fields, not an implemented wire format.

The evidence must be authenticated by a verifier whose
identity and authority were established independently of
the requesting application.

The verifier's trusted identity or public key must not be
enrolled solely through the candidate's own assertion.

The consumer must validate:

1. Trusted verifier provenance.
2. Integrity protection.
3. Installation binding.
4. Operation binding.
5. Authorization and challenge binding.
6. Factor-specific authentication results.
7. Freshness and expiration.
8. Revocation or denial state.
9. Single-use consumption eligibility.

No evidence envelope may be accepted merely because its
contents are structurally valid.

## 8. Proposed Sequence

This sequence is a design proposal only.

1. Ellis requests initial owner authorization for its
   isolated installation.

2. The trusted boundary identifies the installation and
   creates an operation-specific challenge.

3. A separately trusted MacBook verifier evaluates the
   password factor through a supported mechanism that has
   not yet been selected.

4. The verifier evaluates fresh Touch ID without accepting
   another factor as a substitute.

5. The verifier binds both results to the same challenge,
   installation, authorization, and operation.

6. The verifier emits integrity-protected evidence using
   independently established verifier authority.

7. The consumer validates the provenance and complete
   authorization context.

8. Only after successful validation may the isolated
   SQLite bootstrap transaction be considered.

9. The transaction consumes the authorization once and
   records the corresponding audit atomically.

10. Any missing or invalid condition results in rejection
    without consumption or authority publication.

Steps 3 through 8 are not implemented by this specification.

## 9. Failure Containment

The design must fail closed on:

- Missing or ambiguous password-factor provenance.
- Missing or ambiguous Touch ID provenance.
- Authentication cancellation or failure.
- Biometric lockout.
- Expired authentication.
- Invalid evidence integrity.
- Unknown verifier identity.
- Untrusted trust-anchor publication.
- Installation or operation mismatch.
- Authorization replay.
- Conflicting authority state.
- Unresolved recovery or emergency denial.
- SQLite transaction or audit failure.

Failure must not trigger silent enrollment, key replacement,
authentication fallback, or production activation.

## 10. Minimum Validation Before FA01 Closure

The following remain required:

A. Select and substantiate a supported, fresh,
   password-specific macOS verification mechanism.

B. Demonstrate actual biometric-only Touch ID behavior
   in an explicitly authorized isolated test.

C. Establish verifier identity and trusted evidence
   provenance independently of the candidate.

D. Demonstrate challenge, installation, operation,
   and authorization binding.

E. Demonstrate fail-closed behavior for substitution,
   stale evidence, missing factors, replay, and errors.

F. Validate the authenticated evidence-to-SQLite boundary
   under separately authorized integration tests.

G. Verify single-use and audit behavior across relevant
   process and persistence boundaries.

H. Obtain the applicable explicit owner approvals
   without bypassing G4 or G5.

Passing simulation tests or native compilation alone
does not satisfy these closure requirements.

## 11. Decision Register

DECIDED:

- One MacBook, one owner, one isolated installation.
- Password plus fresh Touch ID remains the approved goal.
- Two factors must be distinguishable and independently verified.
- General device-owner authentication alone is insufficient.
- Existing SQLite bootstrap consumption remains isolated.
- G4 and G5 remain unchanged.
- No production integration or enrollment is authorized.

UNRESOLVED:

- Supported fresh MacBook password-verification mechanism.
- Trusted verifier execution and identity boundary.
- Secure verifier trust-anchor establishment.
- Cryptographic evidence format and challenge lifecycle.
- Operational binding to the existing SQLite verifier.
- Hardware-level and runtime validation.
- Cross-process and restart verification.

No unresolved item is silently treated as approved.

## 12. Next Authorized Scope

This document authorizes no implementation.

The next proposed activity is a focused architectural
decision on the password-verification mechanism and
independently trusted verifier provenance.

Any live authentication, credential enrollment, native
integration, trust-anchor creation, SQLite integration,
or deployment requires separate explicit authorization.

## 13. Checkpoint

DESIGN_SPECIFICATION: COMPLETE
AUTHENTICATION_IMPLEMENTATION: NOT AUTHORIZED
TRUSTED_EVIDENCE_PROVENANCE: NOT ESTABLISHED
FA01_TECHNICAL_CLOSURE: OPEN
G4: OPEN
G5: UNSATISFIED
CORRIDOR_17: OPEN
STAGE_3: OPEN
