# Ellis Stage 3 — Corridor 17 — FA01 Launch Contract Validation

## Classification

Disposable, unprivileged launch-contract correction checkpoint.

## Verified Baseline

- Starting repository checkpoint: 04c706f4e
- Existing bundled executable path: Contents/MacOS/FA01VerifiedDaemonRuntime
- Existing daemon entry point: requires five caller-supplied arguments
- Existing LaunchDaemon plist: supplies no arguments

## Selected Correction

The selected bundled LaunchDaemon model must not accept a requesting client's authority, installation identifier, or digest pin as trusted inputs.

For the next bounded implementation, use a no-argument daemon entry point with a fixed, independently provisioned trust-source contract.

A no-argument entry point must fail closed until valid independent trust material is established.

Do not embed usable production authority material, signing keys, or digest pins in source code.

## Acceptance Conditions

1. The bundled executable and plist agree on the no-argument launch contract.
2. The executable compiles successfully.
3. The plist passes property-list validation.
4. Unprovisioned startup fails closed before listener activation.
5. Unexpected command-line arguments are rejected.
6. Existing signed-XPC and LaunchAgent artifacts remain unchanged.
7. No privileged operation is performed.
8. No unrelated repository changes are staged.
9. Positive-path cryptographic verification remains separately gated.
10. No operational security or corridor closure is claimed from compilation alone.

## Current Status

- Launch-contract correction: DEFINED
- Launch-contract implementation: NOT YET VERIFIED
- Positive cryptographic verification: NOT TESTED
- Valid configuration startup: NOT TESTED
- XPC client acceptance: NOT TESTED
- Privileged installation: NOT AUTHORIZED
- Daemon registration: NOT AUTHORIZED
- OS-protected configuration: NOT ESTABLISHED
- FA01: OPEN
- Corridor 17: OPEN
- G4: OPEN
- G5: UNSATISFIED
- macOS-enforced trust isolation: INCOMPLETE
