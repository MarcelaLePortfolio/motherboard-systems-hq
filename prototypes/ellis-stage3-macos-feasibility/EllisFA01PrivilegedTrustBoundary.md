# Ellis Stage 3 — Corridor 17 — FA01 Privileged Trust Boundary

## Classification

Design-only checkpoint. No privileged installation, registration, or deployment is authorized.

## Verified Baseline

- Signed XPC runtime controls passed the previously recorded disposable tests.
- ServiceManagement daemon API compilation passed.
- Disposable application-bundle packaging passed.
- LaunchDaemon plist validation passed.
- Local Apple Development signing and strict verification passed.
- Repository checkpoint: 0db863457.

## Proposed Trust Boundary

The proposed boundary separates an unprivileged requesting client from a privileged, independently managed configuration authority.

The privileged service must authenticate connecting clients using operating-system-provided code-signing identity rather than caller-supplied identity claims.

Persistent authority material, installation identity, and configuration digest pins must be provisioned independently of the requesting client.

Configuration storage must reside behind operating-system-enforced ownership and permission boundaries.

The requesting client must not be able to replace authority material, rewrite digest pins, alter installation identity, delete protected configuration, or redirect trusted storage paths.

The privileged service must fail closed when identity, authority, configuration integrity, or required persistent state cannot be verified.

## Threat Model

In scope:

- Unauthorized unprivileged client processes.
- Same-user attempts to mutate protected configuration without elevation.
- Caller-controlled authority substitution.
- Caller-controlled digest-pin substitution.
- Configuration deletion or replacement attempts.
- Service restart with missing, invalid, or inconsistent persistent state.
- Unauthorized XPC peer identity.

Not established by this design:

- Resistance to a compromised root process.
- Resistance to an administrator deliberately granting elevated access.
- Resistance to arbitrary privileged malware.
- Hardware-backed protection.
- Production credential security.
- Notarized distribution or production deployment.

## Required Acceptance Evidence

1. Verify the privileged service's actual operating-system execution identity.
2. Verify the service executable and persistent configuration ownership and permissions.
3. Demonstrate that an authorized signed client reaches the intended service.
4. Demonstrate that an unauthorized signed client is rejected before application delegate execution.
5. Demonstrate that an unprivileged same-user process cannot mutate protected authority material, installation identity, or digest pins.
6. Demonstrate that unauthorized deletion and replacement attempts fail.
7. Demonstrate that a legitimate service restart preserves valid configuration.
8. Demonstrate that missing or invalid configuration fails closed after restart.
9. Demonstrate that unauthorized peer identity fails closed after restart.
10. Verify cleanup, service removal, and restoration of the pretest system state.

Each acceptance result must distinguish operating-system enforcement from application-level validation.

## Installation Authorization Boundary

No installation, registration, launchctl bootstrap, administrator approval, or privileged filesystem mutation may occur without a separate explicit authorization.

Before any privileged test, prepare a concrete installation plan, exact target paths, expected privilege changes, cleanup procedure, and rollback criteria.

## Current Status

- Privileged trust-boundary design: proposed
- Privileged installation: not authorized
- OS-protected configuration: not established
- Unauthorized mutation resistance: unverified
- Restart behavior: unverified
- Fail-closed identity handling: unverified
- FA01: OPEN
- Corridor 17: OPEN
- G4: OPEN
- G5: UNSATISFIED
- macOS-enforced trust isolation: INCOMPLETE
