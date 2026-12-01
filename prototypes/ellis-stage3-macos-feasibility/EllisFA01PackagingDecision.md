# Ellis Stage 3 — Corridor 17 — FA01 Packaging Decision

## Decision

Select the SMAppService bundled-LaunchDaemon model for continued design and unprivileged feasibility work.

This is an architectural selection, not installation approval or proof of operational feasibility.

## Evidence

The inspected macOS ServiceManagement SDK establishes that:

- SMAppService manages helpers located inside an application's main bundle.
- The LaunchDaemon plist belongs in Contents/Library/LaunchDaemons.
- BundleProgram can identify an executable relative to the application bundle.
- Applications using SMAppService must be code signed.
- Applications containing LaunchDaemons must be notarized.
- Registered LaunchDaemons require administrator approval before bootstrap.
- /Applications is recommended for boot-time availability.

The disposable FA01 bundle previously passed compilation, plist validation, local signing, and signature verification.

No notarization, registration, privileged execution, or protected configuration was established.

## Selected Packaging Layout

Application:
  /Applications/EllisFA01Feasibility.app

Bundled daemon executable:
  /Applications/EllisFA01Feasibility.app/Contents/MacOS/FA01DaemonProbe

Bundled LaunchDaemon plist:
  /Applications/EllisFA01Feasibility.app/Contents/Library/LaunchDaemons/com.ellis.fa01.feasibility.plist

Proposed independently protected configuration:
  /Library/Application Support/EllisFA01Feasibility

Proposed configuration files:
  configuration.json
  authority.json

LaunchDaemon label:
  com.ellis.fa01.feasibility

The proposed separate executable under /Library/PrivilegedHelperTools is not part of this selected SMAppService layout.

Direct installation into /Library/LaunchDaemons is not part of this selected model.

## Unresolved Security Requirements

The observed /Applications directory is root:admin with mode 775.

Therefore, the parent directory's permissions alone do not establish executable mutation resistance against every administrator-group member.

Before privileged testing, verify the complete application bundle ownership, directory permissions, executable signature, parent-directory protections, and applicable attacker capabilities.

Protected configuration must be provisioned independently of the requesting client.

The requesting client must not control authority material, installation identity, or digest pins.

The service must reject unauthorized peers using operating-system-provided signing identity.

The service must fail closed when required persistent configuration or identity evidence is missing or invalid.

These are acceptance requirements, not verified outcomes.

## Preinstallation Gates

1. Verify the selected bundle structure and executable path.
2. Confirm the LaunchDaemon plist and BundleProgram relationship.
3. Verify code signing and applicable notarization requirements.
4. Verify executable and configuration protection against the defined unprivileged attacker.
5. Define independent authority provisioning.
6. Define exact administrator approval and registration steps.
7. Define restart and fail-closed test procedures.
8. Define exact cleanup and rollback operations.
9. Obtain separate explicit authorization for privileged installation or registration.

Failure of any gate blocks privileged testing.

## Authorization Boundary

No installation, registration, administrator approval, launchctl bootstrap, privileged filesystem mutation, or deployment is authorized by this document.

## Current Status

- Packaging model: SMAppService bundled LaunchDaemon selected for design
- Operational packaging feasibility: unverified
- Notarization: not performed
- Privileged installation: not authorized
- Daemon registration: not authorized
- OS-protected configuration: not established
- Unauthorized mutation resistance: unverified
- Restart behavior: unverified
- Fail-closed identity handling: unverified
- FA01: OPEN
- Corridor 17: OPEN
- G4: OPEN
- G5: UNSATISFIED
- macOS-enforced trust isolation: INCOMPLETE
