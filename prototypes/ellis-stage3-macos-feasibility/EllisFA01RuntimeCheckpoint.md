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
- The installed Apple Foundation SDK documents that NSXPCListener rejects peers failing its configured code-signing requirement before consulting the listener delegate.
- A disposable instrumented server was compiled and signed using the original server signing identity.
- The instrumented server recorded one delegate entry after the first authorized-client request.
- The unauthorized client reported rejection, and the delegate-entry count remained one.
- A subsequent authorized-client request succeeded and increased the delegate-entry count to two.
- The instrumented service remained running with one launch and no recorded exit.
- Instrumented service cleanup was verified.
- The instrumented test did not modify repository files.
- Repository baseline and staging checks passed.
- No production integration or deployment occurred.

## Evidence limitations

- Both clients used the same signing team but different signing identifiers.
- The unauthorized-client implementation classifies XPC errors and connection invalidation as rejection; it does not distinguish all underlying causes.
- The earlier unified-log excerpt showed launchd service activity but did not expose an explicit code-signing requirement failure.
- Static codesign requirement checks demonstrate that the identities are distinguishable under the specified requirements.
- The instrumented runtime test demonstrated authorized delegate entry, unauthorized rejection before delegate entry, and authorized recovery.
- Together with the documented NSXPCListener contract, these observations provide strong evidence consistent with macOS-enforced pre-delegate identity rejection.
- The test did not independently capture an explicit OS-generated identity-mismatch diagnostic.
- The test did not perform a differential runtime control that changes only the listener's signing requirement.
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

Preserve the successful instrumented runtime result as evidence of pre-delegate rejection.

If stronger causal isolation is required, perform a differential runtime control that changes only the listener's code-signing requirement while preserving the client binary and service configuration.

Investigate independently protected configuration, unauthorized filesystem mutation resistance, restart behavior, and fail-closed identity handling.

Do not advance governance gates based on this checkpoint alone.
