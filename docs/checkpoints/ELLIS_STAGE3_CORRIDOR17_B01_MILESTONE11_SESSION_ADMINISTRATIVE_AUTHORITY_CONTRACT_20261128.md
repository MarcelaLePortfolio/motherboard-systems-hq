# Ellis Stage 3 — Corridor 17
## B-01 Milestone 11 — Session Administrative Authority Contract

Date: 2026-11-28
Contract ID: ELLIS-B01-M11-SAA-V1
Classification: PROPOSED_NONPRODUCTION_DESIGN
Status: REVIEW_READY_PROPOSAL_NOT_APPROVED
Implementation Authorization: NOT_GRANTED
Production Authority: NOT_GRANTED
Independent Architectural Approval: NOT_GRANTED

## 1. Purpose and Authority

This document proposes a bounded session administrative authority mechanism for Ellis B-01 Milestone 11.

It is a documentation-only design proposal. It does not establish an operational administrative credential, authorize enrollment, approve authentication, create executable authority, or authorize deployment.

The sole human owner is the proposed administrative actor for bounded internal nonproduction session management.

Human authority remains exclusive, explicit, nondelegable, and nonautomatable.

A credential may authenticate a particular human decision only after its enrollment, identity binding, purpose, and eligibility have been independently established.

Credential possession or signature validity alone must never establish a standing administrative grant.

## 2. Governing Invariants

All administrative authority must remain:

- Human-controlled.
- Explicitly authorized.
- Session-scoped.
- Single-purpose.
- Time-limited.
- Revocable.
- Auditable.
- Nonreusable.
- Subject to fresh confirmation for each administrative operation.

Automation must not grant itself authority, infer approval, execute autonomously, preserve approval across sessions, or restore revoked authority.

Uncertainty must fail closed.

Recovery-first requirements take precedence over automation recommendations.

The existing governing contracts and architectural invariants remain authoritative. This proposal does not supersede them.

## 3. Proposed Administrative Credential

A separate MacBook-local administrative signing credential is proposed.

Purpose: SESSION_ADMINISTRATION_ONLY

Proposed technical characteristics:

- Secure Enclave-generated, nonexportable P-256 private key.
- Public-key registration controlled by the MacBook verifier.
- Independently established owner identity and enrollment provenance.
- Fresh biometric authorization for each administrative signature.
- No silent password fallback.
- Explicit credential status, validity, revocation, and replacement controls.

Secure Enclave capability and platform API availability do not establish enrollment, actual biometric protection, operational usability, device provenance, or owner identity.

The exact platform access-control policy and its runtime behavior require independent review and later authorized verification.

No credential is enrolled or approved by this document.

## 4. Credential Purpose Separation

The existing iPad owner-confirmation credential retains its exclusive OWNER_CONFIRMATION_ONLY purpose.

It must not be reused for:

- Session opening.
- Session revocation.
- Session closure.
- Administrative credential enrollment.
- Administrative credential recovery.
- Emergency authority restoration.

Existing isolated department-credential issuance, rotation, and revocation mechanisms are reference material only.

They do not establish session administrative authority or durable single-use authorization consumption.

## 5. Proposed Session Administrative Operations

### SESSION_OPENED

Permitted predecessor: no existing session with the proposed immutable identity.

Proposed result: ACTIVE.

Requires fresh owner authorization binding the exact session identity, nonproduction purpose, permitted scope, intended effect, and expiration.

Opening must not confer production authority or bypass the ordinary signing workflow.

### SESSION_REVOKED

Permitted predecessor: eligible ACTIVE session.

Proposed result: REVOKED.

Requires fresh owner authorization identifying the exact session and revocation effect, with a reason and independently verifiable evidence.

Committed revocation must immediately withdraw associated trusted-key eligibility.

### SESSION_CLOSED

Permitted predecessor: eligible ACTIVE session.

Proposed result: CLOSED.

Requires fresh owner authorization identifying the exact session and closure effect.

Committed closure must immediately withdraw associated trusted-key eligibility.

### SESSION_EXPIRED

Permitted predecessor: ACTIVE session whose authorized expiration has been reached.

Proposed result: EXPIRED.

Expiration enforces a previously authorized boundary and requires no new administrative grant.

Current-time eligibility must fail closed at or after expiration even when an expiration ledger event has not yet been recorded.

EXPIRED, REVOKED, and CLOSED are terminal states.

No terminal session may be reopened, assigned a replacement meaning, or restored to ACTIVE under the same immutable identity.

Final transition precedence and concurrent terminal-event treatment remain subject to review.

## 6. Proposed Authorization Evidence

Each administrative authorization must bind:

1. Contract domain and schema version.
2. Exact administrative operation.
3. Immutable session identity.
4. Administrative credential identity.
5. Registered public-key fingerprint.
6. Exact nonproduction purpose and permitted scope.
7. Intended state transition and effect.
8. Applicable session and authorization expiration.
9. Verifier-controlled single-use challenge identity and nonce.
10. Fresh human decision reference.
11. Applicable administrative reason.
12. Canonical signed payload digest.
13. Cryptographic signature and verification evidence.

No caller-provided identity, timestamp, credential claim, historical audit record, or signature alone establishes authority.

Canonical serialization, signing format, nonce generation, evidence retention, and precise verification algorithms remain unresolved review conditions.

## 7. Verification and Single-Use Consumption

The MacBook verifier must independently establish:

- Authorized administrative actor.
- Current credential eligibility.
- Valid credential purpose.
- Valid cryptographic evidence.
- Fresh, unconsumed challenge.
- Exact operation and session bindings.
- Permitted scope and effect.
- Authoritative current session state.
- Authoritative time and expiration.
- Absence of replay, conflicts, or revocation.

Advance cryptographic verification is provisional.

All mutable eligibility conditions must be revalidated at the authoritative transaction boundary.

Successful authorization consumption, session-state transition, and matching shared-ledger event must be atomic.

Failed or ambiguous operations must not produce a successful transition or reusable authorization.

Exact durable consumption and concurrency mechanics remain subject to independent review.

## 8. Shared-Ledger and Trusted-Key Boundaries

Session lifecycle events must preserve the authoritative session identity, applicable previous and resulting states, event identity, sequence, and canonical evidence.

Session-only events must not fabricate candidate-registration, authorization-decision, manifest, or candidate-key bindings.

Registration approval, trusted-key publication, session revocation, and session closure must serialize against the same MacBook-controlled authoritative state.

Historical publication evidence remains immutable.

Trusted-key resolution must independently confirm current session eligibility, current registration eligibility, scope, expiration, and original publication bindings.

Cached ACTIVE state, historical publication existence, or signature validity cannot independently extend trust.

## 9. Emergency Trust Denial

A separate, credential-independent emergency trust-denial design is required to satisfy the governing immediate human-revocation guarantee when the ordinary administrative credential is unavailable.

Such a mechanism must be denial-only.

It must not:

- Open sessions.
- Grant authority.
- Restore trust.
- Issue credentials.
- Renew sessions.
- Bypass owner authorization.
- Reactivate terminal states.

The authorized initiator, human authentication boundary, enforcement point, durable state representation, audit evidence, and recovery behavior are unresolved.

No emergency trust-denial mechanism is approved or represented as implemented.

## 10. Credential Loss and Recovery

Credential loss, biometric enrollment changes, unavailable hardware, ambiguous identity, invalid signatures, clock uncertainty, or inconsistent authoritative state must fail closed for new administrative grants.

Credential recovery requires a separately authorized and independently reviewed bootstrap procedure.

Recovery must not:

- Reuse consumed authorization.
- Reactivate terminal sessions.
- Restore revoked trust.
- Treat historical publication as current authority.
- Silently replace the credential.
- Bypass independent verification.

Recovery identity proof, replacement enrollment, old-key invalidation, rotation evidence, and recovery audit requirements remain unresolved.

Emergency denial and credential recovery are distinct mechanisms.

## 11. Ordinary Signing Workflow Preservation

Ordinary signing retains exactly two owner authorization interactions:

1. First owner authorization of the exact proposed action.
2. Second owner confirmation of the exact action and identified candidate iPad key.

Administrative enrollment and session-management procedures are separate workflows.

They must not be silently introduced as a third ordinary signing interaction.

The proposed MacBook administrative credential does not alter the iPad owner-confirmation credential's purpose.

## 12. Independent Review Requirements

Before any implementation authorization, independent review must resolve:

1. Owner identity binding and administrative credential bootstrap.
2. Secure Enclave and biometric enforcement semantics.
3. Credential registration, revocation, rotation, and validity.
4. Canonical authorization evidence and signature verification.
5. Fresh human confirmation and durable single-use consumption.
6. Session lifecycle transitions and terminal-state precedence.
7. Transaction concurrency, rollback, and ledger integrity.
8. Authoritative time, clock rollback, and recovery.
9. Credential-independent emergency trust denial.
10. Credential-loss recovery and replacement authorization.
11. Persistent-database crash consistency and resolver behavior.
12. Applicable physical-device corroboration, B-02/B-03 acceptance, and G5 restrictions.

Independent review must not be inferred from sole-owner assessment, preparation of this document, or prior isolated test results.

## 13. Disposition

ADMINISTRATIVE_ACTOR=SOLE_HUMAN_OWNER_PROPOSED
ADMINISTRATIVE_CREDENTIAL=SEPARATE_MACBOOK_LOCAL_CREDENTIAL_PROPOSED
ADMINISTRATIVE_CREDENTIAL_PURPOSE=SESSION_ADMINISTRATION_ONLY
SESSION_OPENING_AUTHORITY=PROPOSED_NOT_APPROVED
SESSION_REVOCATION_AUTHORITY=PROPOSED_NOT_APPROVED
SESSION_CLOSURE_AUTHORITY=PROPOSED_NOT_APPROVED
SINGLE_USE_AUTHORIZATION=REQUIRED_NOT_IMPLEMENTED
EMERGENCY_TRUST_DENIAL=UNRESOLVED
CREDENTIAL_RECOVERY=UNRESOLVED
IPAD_OWNER_CONFIRMATION_PURPOSE=UNCHANGED
ORDINARY_SIGNING_OWNER_INTERACTIONS=EXACTLY_TWO
INDEPENDENT_ARCHITECTURAL_REVIEW=NOT_COMPLETED
INDEPENDENT_ARCHITECTURAL_APPROVAL=NOT_GRANTED
IMPLEMENTATION_AUTHORIZATION=NOT_GRANTED
PRODUCTION_AUTHORITY=NOT_GRANTED
G5=UNSATISFIED
B01=9_OF_12
MILESTONE_11=OPEN
CORRIDOR_17=OPEN

## 14. Source Boundaries

This proposal must be reviewed alongside:

- PHASE79_AUTHORITY_MODEL_CONTRACT_20260316.md
- ELLIS_STAGE3_CORRIDOR17_SOLE_OWNER_NONPRODUCTION_DEVELOPMENT_GOVERNANCE_ADOPTION_20261123.md
- ELLIS_STAGE3_CORRIDOR17_B01_MILESTONE11_REGISTRATION_AUDIT_SCHEMA_PROPOSAL_20261124.md
- Existing Ellis owner-confirmation and isolated administrative authority contracts.

The existing Milestone 11 registration and audit schema proposal remains separate and unchanged.

This document records a proposed administrative authority design, not an approved security mechanism or permission to implement it.


## Subsequent Owner-Authorized Governance Precedence — 2026-12-03

A subsequent owner-authorized governance decision establishes
OWNER_ESTABLISHED_FIRST_SETUP and adopts OWNER_ATTESTED_NONPRODUCTION
for isolated single-owner personal-use nonproduction initial
owner eligibility.

Controlling source-of-truth reconciliation:

docs/governance/ELLIS_UC01_PERSONAL_OWNER_AUTHORITY_SOURCE_OF_TRUTH.md

The corresponding owner-authorized decision is:

docs/governance/ELLIS_UC01_PERSONAL_INITIAL_OWNER_AUTHORITY_DECISION.md

For this bounded initial ownership question, independent real-world
identity proofing and a second human administrator are not required.

Earlier conflicting identity-provenance requirements remain applicable
to their original pathways but do not supersede this specific
personal-use ownership exception.

This appendix records governance-policy precedence only. It does not
authorize credential enrollment, implementation, trusted-key
publication, operational activation, or production deployment.

Independent architectural review, technical trust verification,
candidate-independent bootstrap enforcement, credential-purpose
separation, and fail-closed requirements remain applicable.

FA01 technical closure remains OPEN.
FA02 technical enrollment approval remains NOT_GRANTED.
FA03 and FA04 remain UNRESOLVED.
G4 remains OPEN.
G5 remains UNSATISFIED.
Corridor 17 remains OPEN.

Recovery, stolen-device handling, hardware replacement, and
compromised-credential recovery remain deferred from the MVP.
