# Ellis Stage 3 — Corridor 17
## UC-01 Sole-Owner Technical Contract Amendment

Date: 2026-12-01
Classification: DOCUMENTATION_ONLY_TECHNICAL_CONTRACT_PROPOSAL
Scope: ISOLATED_PERSONAL_USE_NONPRODUCTION_ONLY
Status: PREPARED_FOR_TECHNICAL_REVIEW_NOT_APPROVED
Owner Authorization: DOCUMENTATION_PREPARATION_ONLY
Implementation Authorization: NOT_GRANTED
Credential Enrollment: NOT_AUTHORIZED
Trusted-Key Publication: NOT_AUTHORIZED
Production Authority: NOT_GRANTED

## 1. Purpose

Define a proposed technical contract for the previously adopted sole-owner personal-use nonproduction governance pathway.

The objective is to reconcile the November 30 personal-first governance decision with the existing B-01 registration requirements and the November 28 session administrative authority contract.

This amendment is a proposed technical specification, not an adopted operational exception.

## 2. Governing Sources

This proposal is subordinate to the applicable architectural invariants and security requirements established by:

- The November 18 B-01 through B-03 architectural condition resolution plan.
- The November 23 sole-owner nonproduction development governance adoption.
- The November 28 B-01 Milestone 11 session administrative authority contract.
- The November 29 UC-01 conditional nonproduction governance adoption.
- The November 29 UC-01 source-level reconciliation review-ready draft.
- The November 30 UC-01 personal-first governance source amendment.
- The November 30 UC-01 documentation-only source-level reconciliation record.

Existing independently reviewed registration procedures remain unchanged.

No provision of this proposal silently supersedes a governing technical requirement.

## 3. Proposed Assurance Classification

A separate classification is proposed:

OWNER_ATTESTED_NONPRODUCTION

This classification applies exclusively to an eligible isolated personal-use nonproduction installation.

It must remain distinguishable from:

APPROVED_NONPRODUCTION

The latter continues to require its existing independently reviewed registration procedure.

Owner attestation must never be represented as independent identity verification, independent physical-device corroboration, independent architectural approval, or formal B-03 acceptance.

Promotion between classifications requires satisfaction of the destination classification's governing requirements.

## 4. Sole-Owner Authority

The accountable human owner may authorize bounded personal-use nonproduction administrative actions without delegation from a second human administrator, subject to applicable technical prerequisites.

Each security-sensitive authorization must identify:

1. The accountable human owner.
2. The specific installation.
3. The requested administrative operation.
4. The affected credential, registration, or session.
5. The permitted scope and expiration.
6. The authorization evidence.
7. The resulting decision and audit record.

Owner authority must not be inferred from device possession, a valid signature, an existing account, or a previously published key alone.

The MacBook verifier remains responsible for enforcing eligibility and trust decisions.

The iPad signer must not independently authorize its own enrollment or promote its own evidence into trusted registration.

## 5. Initial Trust Establishment

Initial trust establishment must not depend on a credential whose eligibility is established solely by that same credential.

A future approved bootstrap procedure must define:

- How the installation is identified and isolated.
- How the accountable owner is designated.
- How the initial administrative authority is established.
- What evidence supports the designation.
- How that evidence is bound to the installation.
- How the verifier obtains and validates the initial authority record.
- How bootstrap authorization is consumed and prevented from being replayed.
- How contradictory or missing bootstrap evidence causes denial.
- How bootstrap authority is withdrawn or replaced.

The precise initial trust anchor and its verification procedure remain unresolved.

Until those details are separately approved, owner designation does not establish operational credential eligibility.

## 6. Administrative Credential Eligibility

The proposed administrative credential is separate from the iPad owner-confirmation credential.

Its intended purpose is bounded session administration through the MacBook verifier.

The November 28 contract's independently established owner identity and enrollment-provenance requirements remain applicable to its existing pathway.

For the proposed lower-assurance personal-use pathway, a future approved amendment must explicitly specify alternative eligibility evidence and its limitations.

The proposed eligibility record must bind:

- Installation identity.
- Accountable owner designation.
- Administrative credential public key.
- Credential purpose and permitted operations.
- Applicable assurance classification.
- Effective time and expiration.
- Revocation and replacement status.
- Supporting authorization evidence.

Secure Enclave possession, biometric authentication, or cryptographic signature validity alone must not establish administrative authority.

Credential generation, enrollment, activation, and publication remain unauthorized.

## 7. Verifier-Controlled Trust

The verifier must control registration acceptance and trusted-key publication.

No signer may publish its own key as trusted.

No candidate evidence may automatically establish trust.

A proposed registration decision must be evaluated against the applicable installation, owner authorization, credential eligibility, assurance classification, session state, expiration, and revocation requirements.

Missing, contradictory, expired, revoked, or otherwise ineligible authority must fail closed.

Owner-attested registrations must remain segregated from independently reviewed registration records and production trust stores.

## 8. Session and Authorization Lifecycle

Any future approved implementation must preserve:

- Explicit human authorization for security-sensitive operations.
- The existing two ordinary owner-signing interactions.
- Distinct verifier and signer responsibilities.
- Session-specific authorization scope.
- Fresh authorization evidence.
- Single-use consumption.
- Replay and duplicate rejection.
- Durable, atomic state transitions.
- Expiration and immediate revocation enforcement.
- Auditable acceptance and denial records.

No cached ACTIVE status, historical key publication, or previously valid signature may extend authority beyond its current eligibility.

## 9. Recovery and Emergency Trust Denial

Credential-loss recovery must not silently replace an administrative credential or create a new trust grant.

A future approved recovery procedure must establish:

- Replacement authorization eligibility.
- Old-credential invalidation.
- New-credential binding.
- Rotation evidence.
- Replay prevention.
- Recovery audit requirements.
- Fail-closed behavior under uncertainty.

A credential-independent emergency trust-denial mechanism remains required.

That mechanism must be denial-only and must not create new enrollment, registration, signing, or administrative authority.

The precise recovery and emergency-denial mechanisms remain unresolved.

## 10. Physical-Origin and Acceptance Boundaries

Owner observation may be recorded as owner-supplied evidence.

It does not establish independent physical-device corroboration.

B-02 physical-origin requirements remain applicable wherever governing contracts require them.

B-03 mandatory acceptance requirements remain unchanged.

Owner assessment must be classified OWNER_ASSESSED.

Independent acceptance must not be claimed without genuine independent review where required.

## 11. Review and Approval Boundary

Ordinary bounded personal-use nonproduction development does not automatically require a second human reviewer for every development action.

This distinction does not waive independent review expressly required by governing technical contracts for architectural approval, registration acceptance, physical-origin corroboration, or final acceptance.

The present document does not complete those reviews.

Any operational adoption of the proposed lower-assurance registration pathway requires separate explicit approval of its technical contract and satisfaction of applicable prerequisites.

## 12. Proposed Contract Disposition

UC01_SOLE_OWNER_TECHNICAL_CONTRACT_DOCUMENT=PREPARED
UC01_TECHNICAL_CONTRACT_APPROVAL=NOT_GRANTED
UC01_TECHNICAL_CONTRACT_RECONCILIATION=PROPOSED_NOT_APPROVED
UC01_INITIAL_TRUST_BOOTSTRAP=UNRESOLVED
UC01_ADMINISTRATIVE_CREDENTIAL_ELIGIBILITY=UNRESOLVED
UC01_RECOVERY_PROCEDURE=UNRESOLVED
UC01_EMERGENCY_TRUST_DENIAL=UNRESOLVED
UC01_OWNER_ATTESTED_REGISTRATION=NOT_AUTHORIZED

G4=OPEN
G5=UNSATISFIED
ALL_A1_A9_CONDITIONS=OPEN
B01_MILESTONE11=OPEN
B02=OPEN
B03=OPEN
CORRIDOR_17=OPEN
STAGE_3=OPEN

## 13. Explicitly Withheld Authority

This documentation-only preparation does not authorize:

- Adoption of this proposal as a governing operational contract.
- Implementation or runtime modification.
- Credential generation or enrollment.
- Trusted-key publication.
- Physical-device testing.
- Recovery activation.
- Deployment or production use.
- Staging, commit, or push.
- Architectural condition, milestone, corridor, or phase closure.

Final disposition:

TECHNICAL_CONTRACT_AMENDMENT_PREPARED
TECHNICAL_APPROVAL_WITHHELD
OPERATIONAL_AUTHORITY_WITHHELD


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
