# Ellis Stage 3 — Corridor 17 — UC-01
## MVP Scope and Post-MVP Deferral Decision
Date: 2026-12-01

STATUS=OWNER_APPROVED_DESIGN_DIRECTION
IMPLEMENTATION_AUTHORIZED=NO
OPERATIONAL_ENROLLMENT_AUTHORIZED=NO
G4=OPEN
G5=UNSATISFIED
FA01_TECHNICAL_CLOSURE=OPEN
CORRIDOR_17=OPEN
STAGE_3=OPEN

## 1. Owner Decision

The owner approves password plus fresh Touch ID confirmation
as the proposed initial owner-authorization method for Ellis
on the existing MacBook.

The immediate objective is to unblock the isolated personal-use
nonproduction MVP using the minimum technically necessary controls.

Nonessential future threat mitigation must be explicitly documented
and deferred to post-MVP review.

Existing G4 and G5 approval gates remain unchanged.

This decision does not authorize implementation, credential generation,
credential enrollment, trusted-key publication, deployment, or operation.

## 2. Immediate MVP Boundary

The immediate scope is:

- One explicitly designated human owner.
- One existing MacBook.
- One isolated personal-use nonproduction Ellis installation.
- Password plus fresh Touch ID for initial owner confirmation.
- MacBook-verifier-controlled initial trust establishment.
- Candidate-independent administrative credential eligibility.
- Installation-specific and operation-specific authorization.
- Integrity-protected authorization evidence.
- Single-use authorization with replay rejection.
- Fail-closed handling of missing required assurances.

The exact password handling, Touch ID integration, installation
binding, evidence integrity, and verifier mechanisms require
technical selection and verification.

Password knowledge and Touch ID success do not independently
prove installation authenticity or host integrity.

## 3. MVP Security Requirements

The MVP must not permit:

- A candidate credential to authorize its own enrollment.
- An application-controlled authentication success flag to
  establish administrative authority.
- An untrusted caller to publish its own trusted verification key.
- Reuse of consumed bootstrap authorization.
- Silent substitution of installation identity or authorization purpose.
- Acceptance when a required security check is unavailable or fails.

Protections necessary to enforce these boundaries remain in scope.

## 4. Explicit Post-MVP Deferrals

DEFERRAL-01: Migration to a replacement MacBook.
Rationale: Not needed to initialize the existing installation.
Trigger: Planned hardware replacement or installation migration.

DEFERRAL-02: Cross-device installation transfer.
Rationale: Outside the single-installation MVP.
Trigger: Requirement to transfer trusted authority between devices.

DEFERRAL-03: Expanded credential-loss and disaster-recovery workflows.
Rationale: Full recovery automation is not required for first use.
Trigger: Post-MVP recovery planning.
Constraint: Unknown or invalid authority must remain denied.

DEFERRAL-04: Additional protections against privileged-host compromise.
Rationale: A sufficiently privileged compromised host is an
explicitly acknowledged limitation of the proposed MVP model.
Trigger: Expanded deployment, changed threat exposure, or post-MVP
security review.
Constraint: Do not claim host-integrity guarantees that have not
been technically established.

DEFERRAL-05: Generalized multi-installation management.
Rationale: The MVP is restricted to the existing MacBook installation.
Trigger: Additional installation or multi-device administration.

These deferrals do not waive a requirement imposed by G4 or G5.
If a deferred item proves necessary to satisfy either gate, it must
be reconsidered before approval.

## 5. Next Technical Work

Identify the simplest verifiable mechanism for:

1. Establishing and recognizing the existing installation.
2. Confirming the owner's password and fresh Touch ID authorization.
3. Protecting the initial bootstrap authority record.
4. Preventing candidate self-authorization and authorization replay.
5. Enforcing fail-closed behavior at the MacBook verifier.

Avoid expanding the scope to hypothetical future installations
unless a concrete current-MVP dependency requires it.

## 6. Closure and Approval Boundaries

This checkpoint records an owner-approved scope decision only.

It does not establish completed technical verification, satisfy G4
or G5, or close FA01, Corridor 17, or Stage 3.

Any implementation requires separate explicit authorization.
