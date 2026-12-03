# Ellis UC-01 — Personal Owner Authority Source of Truth

Date: 2026-12-03
Status: OWNER_AUTHORIZED_GOVERNANCE_RECONCILIATION
Scope: ISOLATED_SINGLE_OWNER_PERSONAL_USE_NONPRODUCTION
Implementation Authorization: NOT_GRANTED
Credential Enrollment: NOT_AUTHORIZED
Trusted-Key Publication: NOT_AUTHORIZED

## 1. Settled Ownership Decision

The accountable human owner establishes initial ownership authority
during first setup of an isolated personal-use nonproduction Ellis
installation.

Independent real-world identity verification is not required.

Approval, delegation, or identity verification by a second human
administrator is not required.

The applicable initial owner-eligibility classification is:

OWNER_ATTESTED_NONPRODUCTION

This is an adopted personal-use governance classification, not an
independently verified identity classification or operational
credential-enrollment approval.

## 2. Intended Authentication Model

The owner explicitly designates themselves during first setup.

The intended implementation uses operating-system-supported biometric
authentication to authorize a device-protected cryptographic credential.

After authorized enrollment and technical verification, Ellis retains
the owner-credential relationship across ordinary sessions and restarts.

Routine authentication does not repeat initial owner designation.

Persistent credential recognition does not create standing permission
for individual administrative operations.

Fresh authorization, purpose separation, operation-specific evidence,
and applicable fail-closed controls remain required.

## 3. Governing Source Precedence

The owner-authorized December 3 decision recorded in:

docs/governance/ELLIS_UC01_PERSONAL_INITIAL_OWNER_AUTHORITY_DECISION.md

is the controlling owner-authorized governance decision for the bounded
personal-use initial owner-eligibility question.

For that question only, it takes precedence over conflicting earlier
proposal language requiring independently established real-world owner
identity or a second human administrator.

The November 28 Session Administrative Authority Contract retains its
independent-provenance pathway for other applicable classifications.

Its independent human identity-provenance language does not override
the expressly adopted personal-use initial owner-eligibility exception.

The November 30 Personal-First Governance Source Amendment remains
authoritative for its other governance conditions.

The December 1 Sole-Owner Technical Contract Amendment remains a
historical technical proposal. Its statement that a future governance
decision is required for the personal-use classification is satisfied
at the governance-policy level by the December 3 owner decision.

The December 3 FA02 Eligibility Evidence Contract Amendment Proposal
remains historical evidence of the previously unresolved alternatives.
Its earlier DEFER_PENDING_EVIDENCE disposition is not a later rejection
of the adopted personal-use ownership policy.

This precedence is limited to the initial human-owner eligibility
question and does not supersede technical enrollment prerequisites.

## 4. Prohibition on Reopening Settled Policy

Future FA02, FA03, FA04, G4, G5, and Corridor 17 reviews must treat
owner-established initial personal ownership as an adopted governance
input within the specified scope.

An older conflicting proposal is not sufficient evidence to reopen
that ownership-policy decision.

A technical finding may identify an unresolved implementation or
security requirement, but must classify that finding separately.

A technical finding must not silently convert into a requirement for
independent real-world identity verification or a second human
administrator.

Changing the settled ownership policy requires a new explicit owner
governance decision identifying the proposed change and its basis.

## 5. Preserved Security Requirements

The approved FA01 architectural selection remains unchanged.

Candidate credentials must not independently manufacture authority.

Initial authorization must be bound to the intended installation.

Trusted-key publication remains verifier-controlled.

Credential-purpose separation remains mandatory.

Applicable independent architectural review remains mandatory.

Independent architectural review is distinct from independent human
identity verification.

Existing G4, G5, A1-A9, B-01 through B-03, and fail-closed
requirements remain applicable.

No runtime eligibility, enrollment, trusted-key publication, or
administrative activation is authorized by this record.

## 6. Deferred Scope

Recovery, stolen-device handling, hardware replacement, and
compromised-credential recovery remain deferred from the MVP.

Their deferral does not authorize bypassing current fail-closed
requirements.

They must not be silently introduced as prerequisites to the
settled personal-use initial-ownership policy.

## 7. Current Status

PERSONAL_OWNER_POLICY=SETTLED
INITIAL_OWNER_AUTHORITY=OWNER_ESTABLISHED_FIRST_SETUP
PERSONAL_OWNER_ELIGIBILITY=OWNER_ATTESTED_NONPRODUCTION
SECOND_HUMAN_IDENTITY_APPROVAL=NOT_REQUIRED
INDEPENDENT_REAL_WORLD_IDENTITY_PROOFING=NOT_REQUIRED
FA01_ARCHITECTURAL_SELECTION=APPROVED_UNCHANGED
FA01_TECHNICAL_CLOSURE=OPEN
FA02_TECHNICAL_ENROLLMENT=NOT_APPROVED
FA03=UNRESOLVED
FA04=UNRESOLVED
G4=OPEN
G5=UNSATISFIED
B01_MILESTONE11=OPEN
CORRIDOR17=OPEN
STAGE3=OPEN
IMPLEMENTATION=NOT_AUTHORIZED
GIT_STAGE_COMMIT_PUSH=NOT_AUTHORIZED
