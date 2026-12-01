# Ellis Stage 3 — Corridor 17 — FA01
## MacBook Password, Touch ID, and Trusted Verifier Design Refinement

STATUS: DESIGN_ONLY
PARENT_SPECIFICATION: ELLIS_STAGE3_CORRIDOR17_FA01_MACOS_AUTHENTICATION_BOUNDARY_DESIGN.md

IMPLEMENTATION_AUTHORIZED: NO
LIVE_AUTHENTICATION_AUTHORIZED: NO
PASSWORD_COLLECTION_AUTHORIZED: NO
CREDENTIAL_ENROLLMENT_AUTHORIZED: NO
TRUST_ANCHOR_PUBLICATION_AUTHORIZED: NO
SQLITE_INTEGRATION_AUTHORIZED: NO
PRODUCTION_INTEGRATION_AUTHORIZED: NO
DEPLOYMENT_AUTHORIZED: NO

FA01_TECHNICAL_CLOSURE: OPEN
G4: OPEN
G5: UNSATISFIED
CORRIDOR_17: OPEN
STAGE_3: OPEN

## 1. Purpose

Refine the previously approved FA01 authentication boundary
without implementing or activating any authentication mechanism.

The refinement evaluates two candidate macOS mechanisms:

1. Open Directory password verification.
2. LocalAuthentication biometric-only Touch ID verification.

It also defines the minimum account identity, password-handling,
verifier-provenance, and authorization-binding requirements.

This document supplements the parent specification. It does
not supersede its operating constraints or approval gates.

## 2. Verified API Evidence

The installed macOS SDK exposes:

ODRecord.verifyPassword(_:error:)

The Open Directory declaration describes verification of a
supplied password against the selected directory record.

The installed SDK also exposes:

LAPolicy.deviceOwnerAuthenticationWithBiometrics

The LocalAuthentication declaration distinguishes biometric-only
authentication from general device-owner authentication.

The general device-owner policy can accept either biometrics
or the account password. It cannot independently establish
that both factors were verified.

The SDK investigation was read-only.

No password was submitted.
No authentication was invoked.
No account record was modified.
No trusted authority was established.

API availability does not establish runtime suitability,
account compatibility, or security of an eventual integration.

## 3. Candidate Password Mechanism

CANDIDATE: Open Directory ODRecord.verifyPassword

CLASSIFICATION: TECHNICALLY PLAUSIBLE, NOT OPERATIONALLY APPROVED

The candidate mechanism requires a supplied password and
an explicitly selected account record.

A successful result may establish that the supplied password
is valid for that record, subject to the directory provider's
actual semantics and the runtime environment.

It does not independently establish:

- That the selected record belongs to the designated owner.
- That the record corresponds to the intended local account.
- That the caller is an independently trusted verifier.
- That the password was entered through a trusted UI.
- That the verifier is uncompromised.
- That the verification is bound to an Ellis operation.
- That the verification result is independently authenticated.
- That the account is necessarily local rather than network-backed.
- That the password remains valid for a particular future action.

The password mechanism remains a candidate until those
requirements are addressed and tested separately.

## 4. Password Handling Boundary

The requesting Ellis application must not receive, retain,
log, serialize, or persist the MacBook password.

If Open Directory is selected for implementation, the
password must be entered directly into a separately
trusted native verifier through an explicitly reviewed
credential-entry boundary.

The verifier must:

- Identify the requested account before verification.
- Avoid accepting a caller-selected account as trusted.
- Request the password only for the specific owner action.
- Never use command-line arguments for password transport.
- Never use environment variables for password transport.
- Never write passwords to files or application logs.
- Never place passwords in evidence envelopes.
- Never retain reusable password copies.
- Avoid sending passwords through Ellis application IPC.
- Minimize plaintext lifetime in process memory.
- Avoid unnecessary immutable-string copies where possible.
- Clear controllable temporary buffers when practical.
- Discard password material immediately after verification.
- Fail closed on cancellation or verification failure.

Open Directory's NSString-based interface limits guarantees
about complete plaintext erasure from process memory.

Consequently, an implementation must not claim perfect
memory zeroization or OS-managed password entry merely
because the password is not persisted.

A secure native entry interface and process isolation
require separate design review.

## 5. Account Identity Binding

The verifier must distinguish three different identities:

1. The designated human owner.
2. The macOS account being authenticated.
3. The isolated Ellis installation receiving authorization.

These identities are not interchangeable.

The macOS account must be selected from independently
established verifier configuration, not from an untrusted
request parameter alone.

The design must bind the selected directory record to
the expected local account identity using verified
record attributes and account-source information.

A display name or username string alone is insufficient
to establish the designated owner.

The design must determine and validate:

- The intended account's stable local identity.
- The relevant directory node or record source.
- The relationship between the account and the owner.
- The current account's eligibility for owner authorization.
- The behavior when account identifiers or record sources change.
- The behavior when a network directory is unavailable.
- The behavior when the account is disabled or removed.

An operating-system account identifier is evidence about
an account, not automatic proof of human ownership.

The initial owner-to-account designation remains a
separate trust-establishment decision.

No account is designated by this document.

## 6. Candidate Touch ID Mechanism

CANDIDATE: LocalAuthentication biometric-only policy

CLASSIFICATION: TECHNICALLY PLAUSIBLE, NOT RUNTIME-VERIFIED

The proposed native verifier must use:

- A fresh LAContext for each authorization attempt.
- The biometric-only device-owner policy.
- Biometric reuse duration set to zero.
- Explicit cancellation and error handling.
- Rejection of fallback as a substitute for Touch ID.
- Rejection of companion-device authentication.
- Rejection of cached, expired, or ambiguous results.

The general device-owner authentication policy must not
be used as evidence that both factors succeeded.

A successful biometric-only callback may establish that
the operating system accepted an enrolled biometric
for the relevant local authentication context.

It does not independently identify which human fingerprint
was used or prove that the designated owner was the person
who authenticated.

The relationship between permitted biometric enrollment
and the designated owner must therefore be established
and constrained separately.

A successful callback is also not a portable cryptographic
attestation of Touch ID provenance.

If cryptographic proof is required, the design must bind
the operation to an appropriate protected key operation
under separately established verifier authority.

No such key is created or enrolled here.

## 7. Two-Factor Attempt Binding

The password and Touch ID results must belong to one
explicit owner-authorization attempt.

The attempt must have:

- A verifier-controlled challenge or unpredictable nonce.
- An independently verified installation identifier.
- A specific authorization identifier.
- An explicit owner-bootstrap operation identifier.
- A defined start time and expiration.
- A designated account identity.
- A trusted verifier identity.

The verifier must reject:

- A password result from another attempt.
- A Touch ID result from another attempt.
- Results for different accounts or installations.
- Expired or future-dated factor evidence.
- Missing or substituted factors.
- Caller-supplied claims of factor success.
- Reused challenges.
- A change of operation during authentication.

The native verifier must evaluate both factors under
one coherent authorization context.

No reusable authentication success token may be accepted
as a substitute for fresh factor verification.

## 8. Trusted Verifier Provenance

The requesting Ellis process is outside the authority
establishment boundary.

It must not be able to:

- Declare itself the trusted verifier.
- Publish its own key as trusted.
- Replace the verifier's trust anchor.
- Write authoritative authentication results.
- Convert simulation results into trusted evidence.
- Change the installation identity during verification.

The proposed trust model requires a separately established
native verifier identity and a consumer-pinned trust anchor
or equivalent independently controlled trust relationship.

Before implementation, the design must select how the
verifier is identified and authenticated.

Possible implementation properties to evaluate include:

- Signed native verifier code.
- Explicit verification of signing identity.
- A restricted native process boundary.
- Authenticated local interprocess communication.
- A protected evidence-signing key.
- A trust anchor provisioned outside the candidate's control.
- Verification of installation and operation context.

These are design candidates, not selected implementation
requirements or claims of current protection.

Code signing alone does not prove the owner authenticated.

A protected signing key alone does not prove both factors
were freshly verified.

A caller-provided public key must never become trusted
solely because it verifies the caller's own evidence.

The verifier's authority must precede acceptance of
its authentication evidence.

## 9. Evidence Provenance and Integrity

The eventual trusted evidence must identify:

- Evidence format version.
- Trusted verifier identity.
- Installation identifier.
- Authorization identifier.
- Owner-bootstrap operation.
- Challenge or nonce.
- Verified account identity.
- Password-factor verification result and time.
- Touch ID-factor verification result and time.
- Evidence issuance and expiration times.
- Integrity protection.

The consumer must validate provenance and context
before accepting any factor-success claims.

A valid signature over untrusted claims is insufficient
unless the signing identity was independently authorized
to make those claims.

The evidence must be rejected if its verifier identity,
installation, account, authorization, operation, freshness,
or integrity cannot be established.

Evidence verification must not silently create trust.

## 10. Relationship to Existing SQLite Bootstrap

The existing isolated SQLite verifier provides
transactional consumption and auditing.

It does not establish authentication provenance.

The proposed authentication verifier must remain separate
from the SQLite consumer until a future integration
is explicitly authorized.

An eventual integration must demonstrate that:

1. Evidence provenance is verified independently.
2. The designated account and owner are bound correctly.
3. Both factors are fresh and independently verified.
4. The installation and operation match.
5. Authorization remains eligible for consumption.
6. Consumption and audit occur atomically.
7. Replay and concurrent attempts cannot produce
   duplicate successful authorization.
8. Failure cannot publish authority or enroll credentials.

This document does not connect these components.

## 11. Minimum MVP Failure Policy

Reject without side effects when:

- Password verification fails or is canceled.
- Touch ID verification fails or is canceled.
- Touch ID is unavailable or locked out.
- Password entry occurs outside the trusted boundary.
- The directory record cannot be verified.
- Account identity is ambiguous.
- The account is not the designated owner account.
- Authentication results belong to different attempts.
- Evidence is stale, substituted, or replayed.
- The verifier identity is unknown.
- The trust anchor is missing or untrusted.
- The installation or operation does not match.
- Recovery or emergency-denial state is unresolved.
- SQLite consumption or audit cannot complete.

No failure may cause silent credential enrollment,
automatic trust-anchor replacement, fallback to a
weaker authentication policy, or production activation.

## 12. Minimum Validation Plan

The following remain pending and require separate approval.

A. Confirm Open Directory behavior for the actual
   intended local account configuration.

B. Review the native password-entry boundary and
   plaintext-memory handling constraints.

C. Verify account record selection and stable identity
   binding without relying on caller assertions.

D. Validate biometric-only Touch ID behavior with
   fresh authentication and no password substitution.

E. Select the verifier identity and trust-establishment
   mechanism.

F. Demonstrate evidence integrity and binding to the
   challenge, installation, authorization, and operation.

G. Demonstrate rejection of untrusted verifier evidence.

H. Validate the evidence-to-SQLite boundary through
   separately authorized integration tests.

I. Validate cross-process consumption and relevant
   restart or persistence failure behavior.

J. Preserve the G4 and G5 authorization gates.

No test in this plan is authorized to run merely
because it is listed here.

## 13. Decision Register

DECIDED:

- Open Directory is the candidate password-verification API.
- Biometric-only LocalAuthentication is the candidate
  Touch ID verification API.
- General device-owner authentication is insufficient
  as proof of both factors.
- The requesting Ellis application must not handle
  the MacBook password.
- The trusted verifier must be established independently.
- Account, installation, operation, and challenge binding
  are mandatory.
- Simulation and API compilation are not operational proof.
- G4 and G5 remain unchanged.

UNRESOLVED:

- Native password-entry implementation.
- Practical password-memory exposure limitations.
- Open Directory behavior for the intended account.
- Designated owner-to-account trust establishment.
- Biometric enrollment ownership assumptions.
- Native verifier process and signing identity.
- Independent trust-anchor establishment.
- Authenticated evidence transport and format.
- Actual runtime verification.
- SQLite integration and process-boundary validation.

No unresolved decision is silently approved.

## 14. Scope and Authorization

This is a design-only refinement.

It does not authorize:

- Native implementation.
- Live authentication.
- Password collection.
- Credential enrollment.
- Trust-anchor creation or publication.
- SQLite integration.
- Production integration.
- Deployment.
- Advancement through G4 or G5.

Any such activity requires separate explicit authorization.

## 15. Checkpoint

PASSWORD_API_DISCOVERY: CLOSED
TOUCH_ID_API_DISCOVERY: CLOSED
AUTHENTICATION_MECHANISM_DESIGN_REFINEMENT: COMPLETE

PASSWORD_RUNTIME_VERIFICATION: NOT PERFORMED
TOUCH_ID_RUNTIME_VERIFICATION: NOT PERFORMED
TRUSTED_VERIFIER_PROVENANCE: NOT ESTABLISHED
OWNER_AUTHORITY: NOT ESTABLISHED

FA01_TECHNICAL_CLOSURE: OPEN
G4: OPEN
G5: UNSATISFIED
CORRIDOR_17: OPEN
STAGE_3: OPEN
