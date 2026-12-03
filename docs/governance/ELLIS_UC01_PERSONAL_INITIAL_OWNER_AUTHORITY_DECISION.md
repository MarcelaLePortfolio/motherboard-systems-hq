# Ellis UC-01 — Personal Initial Owner Authority Governance Decision

Date: 2026-12-03
Status: OWNER_AUTHORIZED_GOVERNANCE_DECISION
Scope: ISOLATED_PERSONAL_USE_NONPRODUCTION_ONLY
Decision: OWNER_ESTABLISHED_FIRST_SETUP
Implementation: NOT_AUTHORIZED
Credential Enrollment: NOT_AUTHORIZED
Trusted-Key Publication: NOT_AUTHORIZED
Production Authority: NOT_GRANTED

## 1. Governing Decision

For an isolated, single-owner, personal-use, nonproduction Ellis
installation, the accountable human owner establishes initial ownership
authority through an explicit first-setup designation.

Independent real-world identity verification and authorization by a
second human administrator are not prerequisites for this bounded
initial ownership designation.

This is an owner-authorized governance decision, not a claim that
technical implementation, independent review, or operational activation
has been completed.

## 2. Initial Setup and Biometric Authentication

The intended first-setup experience is:

1. The installing human explicitly designates themselves as the
   accountable owner of the specific Ellis installation.
2. The installation records that designation as the initial personal-use
   ownership authority.
3. The owner establishes a device-protected cryptographic credential
   using supported operating-system security mechanisms.
4. Biometric authentication authorizes use of that credential.
5. Subsequent administrative requests authenticate against the
   established owner-credential relationship.

Biometric data is not itself the persistent cryptographic credential.

The precise setup protocol, credential-binding mechanism, and technical
enforcement remain subject to the existing technical review gates.

## 3. Persistent Owner Trust

Once successfully established through an authorized and verified
implementation, the owner-credential relationship persists across
ordinary sessions and restarts.

The owner does not need to repeat initial ownership designation,
provide independent real-world identity evidence, or obtain a second
human administrator's approval for routine personal-use authentication.

Persistent ownership recognition does not constitute a standing
authorization for every administrative operation.

Existing requirements for explicit, operation-specific authorization,
fresh authentication, purpose separation, and fail-closed verification
remain applicable.

## 4. FA02 Contract Reconciliation and Precedence

This decision establishes a distinct initial owner-eligibility basis:

OWNER_ATTESTED_NONPRODUCTION

For the expressly bounded personal-use pathway, owner-established
first-setup designation is the accepted governance basis for initial
owner eligibility.

This classification is not:

- Independently verified legal identity.
- Independently reviewed enrollment.
- Independent physical-device-origin corroboration.
- Independent architectural approval.
- APPROVED_NONPRODUCTION.
- Operational credential-enrollment authorization.
- Production authority.

The November 28 B-01 Milestone 11 Session Administrative Authority
Contract requires independently established owner identity and
enrollment provenance in Section 1 and Section 3.

Those provisions remain applicable to the original independently
established enrollment pathway and to any scope outside this expressly
bounded personal-use exception.

For initial owner eligibility within this isolated personal-use
nonproduction pathway only, this later owner-authorized decision
supersedes the requirement for independent real-world owner identity
verification and independently sourced human-owner designation.

The December 1 Sole-Owner Technical Contract Amendment describes this
classification as proposed and requiring a future governance decision.
That governance classification decision is made here.

Earlier proposals and checkpoints remain historical evidence of their
status when written; their prior NOT_ADOPTED or DEFER_PENDING_EVIDENCE
labels must not be treated as a new decision against this later
owner-authorized personal-use governance classification.

This precedence does not waive technical credential-enrollment
verification, authentic installation binding, candidate-independent
bootstrap enforcement, trusted-key publication controls, or any
independent architectural review obligation.

## 5. FA03 — Initial Trust

The authorized first-setup human designation is the governance origin
of personal installation ownership.

A candidate administrative credential must not create authority merely
by presenting its own signature or public key.

The technical design must establish how first-setup authorization is
bound to the intended installation and credential without unauthorized
substitution, replay, or self-publication.

The exact technical trust-anchor mechanism remains unresolved.

Unresolved technical verification must fail closed; it must not be
reclassified as a requirement for independent real-world identity
verification.

## 6. FA04 — Trusted Enforcement

Existing verification, publication-integrity, state-integrity,
authorization-binding, and fail-closed requirements remain in force.

Privileged-host compromise assurance remains a separate unresolved
technical question.

Resolving FA04 must not silently reopen the adopted personal-use
owner-eligibility decision or require an additional human administrator
solely to establish initial personal ownership.

## 7. Preserved Architectural and Governance Boundaries

FA01 architectural selection remains APPROVED_UNCHANGED.

FA01 technical closure remains OPEN.

Existing iPhone issuance authority retains its established purpose.

The iPad OWNER_CONFIRMATION_ONLY credential does not acquire
administrative enrollment, recovery, or session-administration authority.

The proposed MacBook SESSION_ADMINISTRATION_ONLY credential remains
separate and unenrolled.

Ordinary signing retains its existing two owner authorization
interactions.

Applicable independent architectural review, registration-conduct
audit, physical-origin review, and final acceptance remain mandatory
where required by governing contracts.

Independent review of system security is distinct from requiring a
second human to authorize personal ownership.

G4 remains OPEN.
G5 remains UNSATISFIED.
FA03 technical assurance remains UNRESOLVED.
FA04 technical assurance remains UNRESOLVED.
B-01 Milestone 11 remains OPEN.
Corridor 17 remains OPEN.
Stage 3 remains OPEN.

## 8. Deferred Scope

Recovery, stolen-device handling, hardware replacement, and
compromised-credential recovery remain deferred from the current MVP.

This decision does not design or implement those capabilities.

Their deferral does not permit bypassing applicable current fail-closed
behavior, nor does it authorize new administrative grants when
authentication or trust evidence is unavailable.

Deferred features must not be silently promoted into prerequisites
for the current initial-ownership MVP.

## 9. Authorization and Implementation Boundary

The human owner explicitly authorized governance-only reconciliation
on December 3, 2026.

That authorization establishes the personal-use ownership policy
recorded here.

It does not establish independent architectural acceptance, completed
technical assurance, credential eligibility at runtime, or G5
satisfaction.

No implementation, credential enrollment, trusted-key publication,
administrative activation, or production deployment is authorized.

No staging, commit, or push is authorized by this decision.

## 10. Decision Record

PERSONAL_INITIAL_OWNER_AUTHORITY=OWNER_ESTABLISHED_FIRST_SETUP
PERSONAL_INITIAL_OWNER_GOVERNANCE=OWNER_AUTHORIZED
PERSONAL_INITIAL_OWNER_ELIGIBILITY=OWNER_ATTESTED_NONPRODUCTION
INDEPENDENT_REAL_WORLD_IDENTITY_FOR_PERSONAL_FIRST_SETUP=NOT_REQUIRED
SECOND_HUMAN_ADMINISTRATOR_FOR_PERSONAL_FIRST_SETUP=NOT_REQUIRED
FA02_PERSONAL_USE_GOVERNANCE_CLASSIFICATION=ADOPTED
FA02_TECHNICAL_ENROLLMENT_APPROVAL=NOT_GRANTED
FA01_ARCHITECTURAL_SELECTION=APPROVED_UNCHANGED
FA01_TECHNICAL_CLOSURE=OPEN
FA03_TECHNICAL_ASSURANCE=UNRESOLVED
FA04_TECHNICAL_ASSURANCE=UNRESOLVED
G4=OPEN
G5=UNSATISFIED
CORRIDOR_17=OPEN
STAGE_3=OPEN
IMPLEMENTATION=NOT_AUTHORIZED
CREDENTIAL_ENROLLMENT=NOT_AUTHORIZED
TRUSTED_KEY_PUBLICATION=NOT_AUTHORIZED
PRODUCTION_AUTHORITY=NOT_GRANTED
