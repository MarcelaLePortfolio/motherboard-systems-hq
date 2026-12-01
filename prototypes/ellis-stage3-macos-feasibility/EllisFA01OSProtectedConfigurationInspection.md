# Ellis Stage 3 — Corridor 17 — FA01 OS-Protected Configuration Inspection

## Classification

READ_ONLY_FILESYSTEM_EVIDENCE
NO_PROTECTED_CONFIGURATION_CREATED
NO_PRIVILEGED_OPERATIONS

Repository baseline: b77c883b8

## Verified filesystem observations

/Library
- Owner: root
- Group: wheel
- Mode: 755

/Library/Application Support
- Owner: root
- Group: admin
- Mode: 755

The inspected user belongs to the admin group.

Neither inspected parent directory grants group write permission.

The proposed configuration directory is absent:

/Library/Application Support/EllisFA01Feasibility

The proposed signed record is absent:

/Library/Application Support/EllisFA01Feasibility/configuration.json

The proposed independent authority file is absent:

/Library/Application Support/EllisFA01Feasibility/authority.json

## Security interpretation

The existing parent-directory permissions support the proposed
configuration location.

They do not establish protection for configuration files that do
not yet exist.

Membership in the admin group does not itself grant filesystem
write permission where group write access is absent.

Administrator-authorized elevation remains outside the protection
claimed by this threat model.

The current daemon does not load provisioned independent trust
material. Its trust-source loader deliberately fails closed.

No operating-system-enforced configuration protection has been
demonstrated.

## Required future acceptance evidence

1. Independently provision the expected authority, installation
   identity, and canonical digest pin under separately authorized
   procedures.

2. Verify ownership, permissions, symlink handling, and relevant
   parent-directory boundaries for every authoritative file.

3. Verify that an unprivileged same-user process cannot modify,
   replace, delete, or redirect authoritative configuration.

4. Verify that the daemon consumes independently established
   trust material rather than caller-controlled inputs.

5. Verify valid restart recovery and fail-closed behavior with
   missing, malformed, replaced, or inconsistent configuration.

6. Distinguish OS-enforced mutation denial from cryptographic
   verification rejection.

7. Preserve the selected SMAppService bundled-LaunchDaemon
   architecture and its separate authorization requirements.

## Authorization boundary

This inspection does not authorize:

- Production trust provisioning.
- Protected filesystem creation or modification.
- Ownership or permission changes.
- XPC activation.
- SMAppService registration.
- launchctl bootstrap.
- Privileged installation.
- Notarization.
- Deployment.

## Milestone status

OS_PROTECTED_CONFIGURATION_REQUIREMENTS=INSPECTED
OS_PROTECTED_CONFIGURATION=NOT_ESTABLISHED
UNAUTHORIZED_MUTATION_RESISTANCE=NOT_VERIFIED
INDEPENDENT_TRUST_SOURCE_DESIGN=COMPLETED
PRODUCTION_TRUST=NOT_PROVISIONED
PRIVILEGED_OPERATIONS=NOT_ATTEMPTED

FA01=OPEN
CORRIDOR_17=OPEN
G4=OPEN
G5=UNSATISFIED
MACOS_ENFORCED_TRUST_ISOLATION=INCOMPLETE
