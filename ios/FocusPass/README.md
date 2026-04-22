# FocusPass - Phase 0 iOS Scaffold

This folder contains **Swift source files** for Phase 0 (shell + SwiftData schema + tab navigation). There is no `.xcodeproj` in-repo because Xcode projects are best created on macOS.

## Requirements

- macOS with **Xcode 15+**
- **iOS 17.0+** deployment target (see [docs/MVP_SCOPE_LOCK.md](../../docs/MVP_SCOPE_LOCK.md))
- Apple Developer Program (for Family Controls in Phase 1)

## Create the Xcode project (once)

1. Open Xcode - **File - New - Project**
2. **iOS - App**
3. Product Name: `FocusPass`, Interface: **SwiftUI**, Storage: **SwiftData** (or None; this repo already configures `ModelContainer` in code)
4. Organization Identifier: e.g. `com.yourname`
5. Save outside or beside this repo, then **add the files** from `ios/FocusPass/` below into the app target (drag folders or **Add Files to "FocusPass"...**).

## Files to add to the app target

Add **all** `.swift` files under:

- `App/`
- `Core/`
- `Data/`
- `Design/`
- `Features/`

Remove or replace the default `ContentView.swift` if it duplicates `RootTabView`.

**Entry point:** use `FocusPassApp.swift` as `@main` (delete the template `*App.swift` if it conflicts).

## Capabilities (Phase 1)

Follow [docs/APPLE_FAMILY_CONTROLS_SPIKE.md](../../docs/APPLE_FAMILY_CONTROLS_SPIKE.md) before enabling blocking. Phase 0 runs without Family Controls.

## RunSelect an **iOS 17+ simulator or device**, build and run. You should see four tabs: Home, Tasks, Blocks, Progress.

## What to push to GitHub before moving computers

Include:
- `ios/FocusPass/**/*.swift`
- docs and README files
- your `.xcodeproj` / `.xcworkspace` once created on macOS so other computers can open the same project directly

Do not include:
- `node_modules/`
- `.expo/`
- Xcode generated artifacts (`DerivedData`, `build/`, `*.xcuserdata`, `*.xcuserstate`)
