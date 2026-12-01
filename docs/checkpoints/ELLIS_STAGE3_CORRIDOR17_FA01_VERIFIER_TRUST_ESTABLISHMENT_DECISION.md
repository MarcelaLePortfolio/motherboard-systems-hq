# Ellis Stage 3 — Corridor 17 — FA01
## Native Verifier Trust Establishment Decision

STATUS: PROPOSED_ARCHITECTURE
IMPLEMENTATION_AUTHORIZED: NO
TRUST_ANCHOR_ENROLLMENT_AUTHORIZED: NO
LIVE_AUTHENTICATION_AUTHORIZED: NO
SQLITE_INTEGRATION_AUTHORIZED: NO
DEPLOYMENT_AUTHORIZED: NO

FA01: OPEN
G4: OPEN
G5: UNSATISFIED
CORRIDOR_17: OPEN
STAGE_3: OPEN

## 1. Scope

One designated owner, one existing MacBook, and one isolated,
nonproduction Ellis installation.

This checkpoint proposes a trust-establishment architecture.
It does not create, enroll, install, or publish authority.

## 2. Proposed Trust Model

The requesting Ellis application remains outside the
verifier-authority establishment boundary.

A separately controlled native verifier is proposed to
perform authentication and produce integrity-protected
authorization evidence.

The trusted evidence consumer must receive its verifier
trust configuration through an independently controlled
provisioning boundary.

The candidate verifier must not be able to establish its
own authority by presenting a public key, identifier,
signature, or successful authentication claim.

## 3. Signing Identity

The native verifier should have a specifically authorized
code-signing identity.

An identifier-only requirement is insufficient because
an ad-hoc signed executable can satisfy it.

A signing-chain requirement can reject ad-hoc signatures,
but signing-chain validity alone does not establish Ellis
verifier authorization.

The exact signing identity, certificate requirements,
and authorized executable have not been selected.

## 4. Trust Anchor

The proposed consumer trust configuration must bind:

- An explicitly authorized verifier identity.
- An independently approved signing requirement.
- An approved evidence-verification public key or
  equivalent authenticated verifier relationship.
- The intended isolated installation.
- The permitted owner-bootstrap operation.

The anchor must originate outside the requesting Ellis
application and outside candidate-controlled evidence.

No actual key, certificate, or trust anchor is designated
or provisioned by this checkpoint.

## 5. Installation Binding

The installation identifier must be established through
independently controlled installation state.

A caller-supplied installation identifier is only a claim.

The verifier and consumer must independently validate the
installation and operation before granting authority.

## 6. Evidence Boundary

A valid code signature does not establish that the owner
authenticated.

A valid evidence signature does not establish that the
signer was authorized to issue authentication evidence.

Both provenance checks are necessary but not sufficient
without independently established authorization.

Password and fresh Touch ID provenance remain separate,
unverified requirements.

## 7. Fail-Closed Conditions

Reject when:

- The trust anchor is absent or unapproved.
- The signing identity is unknown or mismatched.
- The executable fails its required signature validation.
- The evidence key is unrecognized or substituted.
- Installation or operation binding is missing.
- The account identity is unverified.
- Either required authentication factor is missing.
- Evidence is stale, malformed, substituted, or replayed.
- Authority configuration conflicts with existing state.

Rejection must not enroll credentials, replace trust
anchors, publish authority, or activate production behavior.

## 8. Outstanding Decisions

Before operational implementation:

1. Select the independently controlled provisioning authority.
2. Select the actual verifier signing identity.
3. Define the protected verifier execution boundary.
4. Define authenticated verifier-to-consumer communication.
5. Select evidence-key protection and provisioning.
6. Establish designated owner-to-account binding.
7. Validate fresh password and biometric-only Touch ID.
8. Validate durable single-use consumption separately.
9. Obtain explicit authorization for each restricted step.

## 9. Current Determination

The proposed architecture is not operationally approved.

Existing synthetic signature tests and native code-signing
tests establish limited feasibility only.

No trusted Ellis verifier, owner authentication, or
operational authorization has been established.

FA01 remains open.
G4 and G5 remain unchanged.
