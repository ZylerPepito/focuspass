# Apple Family Controls / Screen Time Spike Guide

**Purpose:** Run a minimal on-device spike before committing to full blocking UX.  
**Environment:** Physical iPhone, macOS with Xcode, Apple Developer Program.  
**Note:** This repo was prepared on Windows; **you must run the spike on a Mac with Xcode**. The steps below are the checklist and failure-state documentation to complete during that spike.

---

## 1. Preconditions

- [ ] Paid Apple Developer account
- [ ] Xcode 15+ (match your iOS 17 deployment target from [MVP_SCOPE_LOCK.md](MVP_SCOPE_LOCK.md))
- [ ] Test iPhone on iOS 17+
- [ ] New Xcode project OR the scaffold in `ios/FocusPass` imported into an Xcode app target

---

## 2. Capabilities and entitlements

1. In Xcode: Target - Signing & Capabilities - **+ Capability**
2. Add **Family Controls** (and follow any entitlement request flow in the Apple Developer portal if prompted).
3. Confirm `FamilyControls.framework`, `ManagedSettings.framework`, `DeviceActivity.framework` are linked as needed for your spike.

**Spike outcome to record:** Paste entitlement identifiers and whether the portal shows "Approved" for Family Controls.

---

## 3. Info.plist / privacy strings (minimum)

Document the final keys you ship after the spike:

| Key / usage | Example purpose |
|-------------|-----------------|
| `NSFamilyControlsUsageDescription` | Explain why the app needs Screen Time / Family Controls access |
| `NSCameraUsageDescription` | Movement task rep counting |
| `NSUserNotificationsUsageDescription` | Optional reminders |

**Spike task:** Write final user-facing strings (supportive tone) and note localization plan (English-only MVP is OK).

---

## 4. Spike scope (minimal)

**Goal:** Prove you can:

1. Request authorization for Family Controls.
2. Present the system app picker (`FamilyActivityPicker`) and persist a selection token (as allowed by API).
3. Apply a simple shield / block to at least one chosen app category or app token.
4. Observe behavior when user opens a blocked app (shield UI, deep link to your app if applicable).

**Non-goals for spike:** Full task runner, unlock windows, or polish.

---

## 5. Suggested spike flow (for engineer)

1. Create blank SwiftUI app target `FocusPassSpike`.
2. On first launch, button: **Request authorization** - call `AuthorizationCenter.shared.requestAuthorization(for: .individual)`.
3. On success, show **Pick apps** - present `FamilyActivityPicker` bound to your `FamilyActivitySelection`.
4. On save, apply `ManagedSettingsStore` shield to `ApplicationToken` / `CategoryToken` set (per current Apple sample patterns).
5. Document: exact API calls, store lifecycle, and whether shields persist across app kill.

---

## 6. Failure states and UX (document results)

Fill this table during the device test:

| Scenario | Expected | Actual | UX copy / next action |
|----------|----------|--------|------------------------|
| User taps Don't Allow on Family Controls | No blocking | | Explain value + deep link Settings |
| Authorization revoked later in Settings | Blocks stop or error | | Banner in Home: "Re-enable Screen Time access" |
| iOS version below deployment target | App not installable | | Store / TestFlight minimum OS clear |
| Simulator only | Family Controls limited / unavailable | | Always test on device |
| Shield shown but user force-quits FocusPass | Behavior | | Define: unlock token persistence rules |
| Screen Time parental / MDM conflicts | | | Note for support doc |

---

## 7. Gate integration notes (for Phase 1)

- The **gate UI** may be: your app opened via custom URL / scene, in-app full-screen when user returns from shield, or extension-based - **confirm the pattern you will use** during spike and link Apple's current guidance.
- Record whether **DeviceActivityMonitor** extension is required for your schedule design or if MVP uses only in-app session toggles.

---

## 8. Sign-off

| Check | Owner | Date |
|-------|-------|------|
| Authorization works on device | | |
| Picker persists selection | | |
| Shield applies to test app | | |
| Failure states documented | | |

When signed off, proceed to **Phase 0 scaffold** completion in Xcode (merge `ios/FocusPass` sources into the real target) and **Phase 1** blocking core.
