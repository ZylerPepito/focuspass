# FocusPass (appblocker)

Documentation and native iOS source for a **local-first, task-gated** focus app.

## Contents

| Path | Purpose |
|------|---------|
| [docs/MVP_SCOPE_LOCK.md](docs/MVP_SCOPE_LOCK.md) | Frozen MVP scope, iOS 17, monetization default |
| [docs/UX_WIREFRAMES_AND_STATE_MACHINE.md](docs/UX_WIREFRAMES_AND_STATE_MACHINE.md) | Low-fi wireframes + gate/unlock state machine |
| [docs/APPLE_FAMILY_CONTROLS_SPIKE.md](docs/APPLE_FAMILY_CONTROLS_SPIKE.md) | On-device Family Controls spike checklist (run on Mac + iPhone) |
| [ios/FocusPass/](ios/FocusPass/) | SwiftUI + SwiftData app sources (open from Xcode on macOS) |

## Next steps

### Native iOS path
1. Complete the **Family Controls spike** on a physical device using the spike doc.
2. Open (or create once) the Xcode project for this codebase and add files under `ios/FocusPass/` per [ios/FocusPass/README.md](ios/FocusPass/README.md).
3. Continue Phase 1: real blocking, gate UI, and task runner wiring.
