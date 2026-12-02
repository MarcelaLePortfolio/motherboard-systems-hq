# Ellis Stage 3 — Corridor 17
## UC-01 FA01 — Initial Authority Establishment Proposal

Date: 2026-12-01
Classification: DOCUMENTATION_ONLY_ARCHITECTURAL_PROPOSAL
Scope: ISOLATED_PERSONAL_USE_NONPRODUCTION_ONLY
Status: PREPARED_FOR_REVIEW_NOT_APPROVED
Owner Authorization: DOCUMENTATION_PREPARATION_ONLY

Implementation Authorization: NOT_GRANTED
Credential Enrollment: NOT_AUTHORIZED
Trusted-Key Publication: NOT_AUTHORIZED
Bootstrap Execution: NOT_AUTHORIZED
Deployment: NOT_AUTHORIZED
Operational Authority: NOT_ESTABLISHED
Independent Architectural Approval: NOT_GRANTED
Production Authority: NOT_GRANTED

## 1. Purpose

Define a bounded candidate procedure for establishing the initial authority
required before the first administrative credential can become eligible.

This proposal addresses FA01 only.

It does not establish a trust anchor, approve enrollment, authorize an
initial owner designation, or resolve FA02 through FA04.

## 2. Governing Authority and Precedence

The November 23 sole-owner nonproduction governance adoption permits
separately authorized bounded internal development.

The November 30 UC-01 personal-first governance amendment conditionally
permits sole-owner registration administration within expressly authorized
isolated personal-use nonproduction.

Neither decision establishes operational registration authority.

Existing technical requirements remain applicable unless a properly
authorized and approved amendment expressly changes them.

The November 28 session administrative authority contract and December 1
technical contract amendment remain proposals, not approved operational
authority.

This document does not supersede any governing source.

Binding source applicability and precedence remain subject to formal
source-level adjudication.

## 3. Immutable Operating Doctrine

Preserve:

- Engineering Baseline Protocol.
- Evidence-first and scope-first discipline.
- Collaboration by default.
- Explicit authorization before execution.
- Stable baseline and unrelated-file preservation.
- Recovery-first and rollback discipline.
- Failure containment and the three-failed-hypothesis rule.
- No speculative implementation changes.
- Applicable DR checkpoint requirements.
- Independent review and acceptance wherever required.

Documentation preparation is not execution authorization.

## 4. Immutable Architectural Invariants

Preserve:

- Exclusive, explicit, bounded human authority.
- No candidate-credential self-authorization.
- No signer-controlled trusted-key publication.
- Verifier-controlled registration eligibility and publication.
- Separate administrative and signing credential purposes.
- Fresh, operation-specific authorization.
- Durable single-use authorization consumption.
- Replay and duplicate rejection.
- Atomic protected state transitions.
- Fail-closed unresolved authority.
- Revocation and recovery restrictions.
- Independent physical-origin corroboration where required.
- Independent architectural review and final acceptance where required.
- No automatic production authority.

The established ordinary signing workflow retains exactly two owner
authorization interactions. Bootstrap administration is a separate workflow.

## 5. Current System State

The FA01–FA04 architectural decision package is prepared but not approved.

The proposed installation-bound bootstrap record is an evidence carrier,
not an independently established trust anchor.

The initial authority source and its verification mechanism remain
unresolved.

Synthetic verification and disposable runtime acceptance evidence do not
establish initial bootstrap authority or an operational trusted boundary.

FA01_ARCHITECTURAL_SELECTION=APPROVED_FOR_OWNER_ATTESTED_NONPRODUCTION
FA01_FIRST_USE_REFINEMENT=APPROVED
FA01_TECHNICAL_CLOSURE=OPEN
FA02=UNRESOLVED
FA03=UNRESOLVED
FA04=UNRESOLVED

G4=OPEN
G5=UNSATISFIED
ALL_A1_A9_CONDITIONS=OPEN

CORRIDOR_17=OPEN
STAGE_3=OPEN

## 6. Candidate Initial Authority Model

PROPOSED_MODEL=OWNER_AUTHORIZED_INSTALLATION_BOOTSTRAP_RECORD

Retain the installation-specific bootstrap record as the proposed evidence
structure.

The record must not derive authority from:

- Its own contents.
- The candidate administrative credential.
- The candidate iPad signing credential.
- An application-controlled assertion.
- Possession of a device alone.
- A local authentication success result alone.
- An untrusted caller-provided verification key.

A separately approved authority-establishment procedure must establish
why the verifier may recognize the initial authorization source.

No particular root-of-trust mechanism is selected or approved here.

## 7. Candidate Authority Establishment Sequence

The following sequence is proposed for architectural review only.

### Step 1 — Establish Governing Authority

Identify the exact governing provision authorizing initial bootstrap
within the isolated personal-use nonproduction scope.

Record its issuing authority, adoption evidence, effective scope,
precedence, and retained restrictions.

If governing authority cannot be verified, deny bootstrap.

### Step 2 — Establish Installation Identity

Identify the intended installation and its isolation boundary.

Specify how the installation identity is created, protected,
authenticated, and prevented from being silently reassigned.

Installation identity requirements remain subject to FA06.

### Step 3 — Establish the Independent Initial Trust Basis

Identify a legitimate authority source that exists independently
of every credential or trusted state created by bootstrap.

Specify the provenance and integrity protection of the verification
material used to authenticate that authority.

The authority chain must terminate at a defensible, independently
established basis rather than a candidate-controlled assertion.

Until that basis is approved and available, deny bootstrap.

### Step 4 — Establish Initial Owner Eligibility

Evaluate the proposed accountable-owner designation against the
approved initial authority basis.

Fresh local authentication may support operation-specific evidence,
but cannot independently prove initial owner eligibility.

Competing, ambiguous, or contradictory owner claims must fail closed.

Initial owner eligibility remains subject to FA02.

### Step 5 — Bind the Authorization

Bind the proposed authorization to:

1. Exact installation identity.
2. Accountable-owner designation.
3. Isolated personal-use nonproduction scope.
4. Exact bootstrap operation.
5. Authorization identifier.
6. Authority-source reference.
7. Creation and expiration conditions.
8. Fresh authentication evidence reference.
9. Candidate credential identity, where applicable.
10. Integrity-protected canonical parameters.
11. Single-use consumption state.
12. Durable audit evidence.

These are proposed evidence requirements, not proof that authority exists.

### Step 6 — Independently Verify Authority

The MacBook verifier must evaluate the established authority source
before considering the candidate administrative credential eligible.

The candidate credential must not supply the trust basis for its own
eligibility.

Unresolved provenance, substituted verification material, stale
authorization, or conflicting state must produce denial.

This verification remains subject to FA03 and FA04.

### Step 7 — Enforce Single-Use Acceptance

Any future approved implementation must prevent replay, duplicate
acceptance, partial publication, and authorization reuse.

Successful authorization consumption and protected state changes
must preserve the governing atomicity requirements.

No such implementation is authorized by this proposal.

### Step 8 — Preserve Registration Separation

Successful bootstrap verification must not automatically authorize
iPad signing-key registration or trusted-key publication.

All applicable B-01 registration approvals and verifier-controlled
publication requirements remain independently enforceable.

### Step 9 — Preserve Revocation and Recovery

Credential loss, installation reset, corrupted state, or revoked
authority must not silently recreate bootstrap authority.

Recovery must use a separately authorized, noncircular procedure.

Emergency trust denial must remain denial-only.

## 8. Trusted Computing Boundary Dependency

The proposed MacBook verifier cannot be treated as trusted merely
because it runs locally.

Before operational authority can be considered, FA04 must define:

- Trusted verifier code and protected state.
- Untrusted callers and inputs.
- Authentication-result integrity.
- Verification-key provenance and substitution protection.
- Installation and authorization parameter integrity.
- Durable state, replay, and rollback protections.
- Administrator-level and root-level compromise assumptions.
- Detection, recovery, and residual-risk acceptance.

These requirements are not satisfied by this document.

## 9. Assurance and Independent Review

OWNER_ATTESTED_NONPRODUCTION may describe a proposed lower-assurance
personal-use pathway only if its applicable technical contract is
separately approved.

Owner attestation must not be represented as independent identity
verification, independent physical-origin corroboration, independent
architectural approval, or formal final acceptance.

Independent human review remains mandatory wherever required by
the applicable governing contracts.

No independent reviewer is appointed by this proposal.

## 10. Outstanding Architectural Decisions

FA01-D1: Identify the legitimate initial authority source.

FA01-D2: Establish its issuing authority and governing approval basis.

FA01-D3: Define independent verification-key provenance.

FA01-D4: Define installation-specific authority binding.

FA01-D5: Define protection against substitution and unauthorized modification.

FA01-D6: Define first-acceptance auditability and single-use enforcement.

FA01-D7: Define revocation, withdrawal, and noncircular recovery.

FA01-D8: The approved architectural assurance classification is
OWNER_ATTESTED_NONPRODUCTION for isolated personal-use nonproduction only.
Its limitations remain binding: no independently verified human identity,
independent enrollment provenance, independent architectural review, or
operational approval is implied. Technical enforcement remains unresolved.

FA01-D9: Resolve governing technical-contract precedence and review requirements.

FA01-D10: Preserve the recorded FA01 first-use architectural selection
approved in the committed December 1 reconciliation. Separately determine
and obtain any further architectural review or approval required by governing
contracts before implementation; no technical or operational approval is granted.

The architectural selection and assurance classification recorded in
FA01-D8 and FA01-D10 are already approved for the narrowly bounded
owner-attested personal-use pathway. They are not reopened by this proposal.
All remaining technical, provenance, verification, source-precedence,
review, and authorization dependencies remain open.

## 11. Required Review Evidence

Any subsequent approval determination must identify:

- Exact governing source path and provision.
- Source classification and issuing authority.
- Adoption and approval evidence.
- Effective scope and applicability.
- Supersession and precedence evidence.
- Relevant FA01 requirement mapping.
- Independent authority-source provenance.
- Verification-key provenance.
- Contradictions and unresolved dependencies.
- Technical verification evidence where required.
- Independent architectural review evidence where required.
- Residual risks and limitations.
- Explicit approval disposition.

A proposed mechanism cannot establish its own approval.

## 12. Rejection and Failure Conditions

Deny or withhold bootstrap when:

- Initial authority is missing, ambiguous, or unapproved.
- Owner eligibility cannot be established.
- The authority chain depends on the candidate credential.
- Verification material is candidate-controlled or untrusted.
- Installation identity or scope is inconsistent.
- Authentication evidence is stale, fabricated, or insufficient.
- Authorization has expired, been revoked, or already been consumed.
- Protected state is conflicting, rolled back, or unverifiable.
- The verifier integrity boundary is insufficiently established.
- A required independent review or approval is absent.

Unresolved authority must fail closed.

## 13. Decision Disposition

FA01_INITIAL_AUTHORITY_PROPOSAL=PREPARED_FOR_REVIEW
FA01_ARCHITECTURAL_SELECTION=APPROVED_FOR_OWNER_ATTESTED_NONPRODUCTION
FA01_FIRST_USE_REFINEMENT=APPROVED
FA01_INITIAL_AUTHORITY_SOURCE=UNRESOLVED
FA01_INITIAL_TRUST_ANCHOR=NOT_ESTABLISHED
FA01_TECHNICAL_APPROVAL=NOT_GRANTED

FA02_INITIAL_OWNER_ELIGIBILITY=UNRESOLVED
FA03_NONCIRCULAR_BOOTSTRAP=UNRESOLVED
FA04_TRUSTED_COMPUTING_BOUNDARY=UNRESOLVED

CREDENTIAL_ENROLLMENT=NOT_AUTHORIZED
TRUSTED_KEY_PUBLICATION=NOT_AUTHORIZED
BOOTSTRAP_EXECUTION=NOT_AUTHORIZED
IMPLEMENTATION=NOT_AUTHORIZED
DEPLOYMENT=NOT_AUTHORIZED
OPERATIONAL_AUTHORITY=NOT_ESTABLISHED
PRODUCTION_AUTHORITY=NOT_GRANTED

G4=OPEN
G5=UNSATISFIED
CORRIDOR_17=OPEN
STAGE_3=OPEN

## 14. Authorization Boundary

The owner authorized documentation-only preparation of this bounded
FA01 proposal.

This authorization does not permit implementation, code modification,
credential generation, enrollment, trusted-key publication, runtime
testing, physical-device testing, deployment, or activation.

Repository staging, committing, and pushing require separate explicit
authorization.

No corridor or stage closure is claimed.
