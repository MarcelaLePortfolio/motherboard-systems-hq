# FA01 Signed-XPC Runtime Checkpoint

## Verified outcomes

- Disposable Swift server/client binaries compiled successfully.
- Three disposable Apple Development code signatures verified.
- All three binaries used TeamIdentifier C5XT9UVNSS.
- The server, authorized client, and unauthorized client had distinct signing identifiers.
- launchd registered and launched the disposable Mach service.
- Authorized client validation succeeded.
- Authorized client's configuration mutation request was denied.
- Unauthorized client reported connection rejection.
- Both original client tests returned exit code 0.
- A subsequent positive-negative-positive control sequence passed.
- The authorized client succeeded before and after the unauthorized-client rejection.
- The unauthorized client reported rejection between the two successful authorized-client executions.
- All three controlled client executions returned exit code 0.
- The server remained running after the negative control, with one launch and no recorded exit.
- A subsequent diagnostic run repeated the positive-negative-positive sequence successfully.
- The diagnostic server printed FA01_SERVER_LISTENER_ACTIVATED.
- The diagnostic macOS unified-log query showed launchd spawning the disposable service.
- Temporary launchd service cleanup was verified.
- Static code-signing requirement verification passed for the authorized client and server.
- Static code-signing requirement verification rejected the mismatched client and the authorized client tested against the server requirement.
- Both expected static requirement failures produced explicit codesign requirement-mismatch diagnostics.
- Repository baseline and staging checks passed.
- No production integration or deployment occurred.

## Evidence limitations

- The positive-negative-positive sequence strengthens evidence for identity-based rejection but does not independently isolate the exact OS-level rejection cause.
- Both clients used the same signing team but different signing identifiers.
- The unauthorized-client implementation classifies XPC errors and connection invalidation as rejection; it does not distinguish all underlying causes.
- The diagnostic log excerpt showed launchd service activity but did not expose an explicit code-signing requirement failure or identity-mismatch rejection.
- Static codesign requirement checks demonstrate that the identities are distinguishable under the specified requirements; they do not independently prove the cause of runtime XPC rejection.
- The exact OS-level runtime rejection cause therefore remains unverified.
- Mutation denial was implemented in service logic, not demonstrated through OS-protected configuration.
- Persistent configuration protection, unauthorized filesystem mutation resistance, restart behavior, and fail-closed identity handling remain unverified.
- These results do not establish production readiness.

## Current state

FA01: OPEN
Corridor 17: OPEN
G4: OPEN
G5: UNSATISFIED
macOS-enforced trust isolation: INCOMPLETE

## Next investigation

Use the verified static signing-requirement results as a control for a runtime diagnostic that distinguishes identity mismatch from generic XPC connection failure.

Do not repeat the same broad unified-log query as proof of runtime enforcement.

After runtime identity enforcement is established, investigate independently protected configuration, unauthorized mutation resistance, restart behavior, and fail-closed identity handling.

Do not advance governance gates based on this checkpoint alone.
