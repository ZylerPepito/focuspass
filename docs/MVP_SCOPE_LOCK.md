# MVP Scope Lock — FocusPass (Working Title)

**Status:** Frozen for Phase 0–1 implementation.  
**Last updated:** 2026-04-13

## Decisions locked

| Decision | Choice | Rationale |
|----------|--------|-----------|
| **Minimum iOS** | **iOS 17.0** | Aligns with current Screen Time / Family Controls patterns used by similar apps; reduces API fragmentation in docs and QA. |
| **Accounts / sync** | **None (local-only)** | Fastest path to MVP; matches pre-build plan. |
| **Monetization (v1)** | **Free MVP, no IAP** | Prove core gate + task loop before subscriptions; simplifies App Store v1 and review. |
| **Brand / bundle** | **FocusPass** (working) | Final name can change before App Store; engineering uses placeholder `FocusPass`. |

## MVP in scope

- **Block profiles:** Pick apps/categories; rules: always-on, scheduled, or session-based (session-based can be “manual start/stop” in MVP if scheduling is phased).
- **Gate loop:** Blocked open → gate UI → task runner → time-limited unlock → expiry → re-gate.
- **Task types (5):**
  1. Reading — scroll to end + minimum dwell time; fallback: wait timer.
  2. Writing — minimum characters (+ optional min time); fallback: wait timer.
  3. Breathe / rest — countdown timer; no extra fallback beyond app-level emergency path.
  4. Flashcards — user-defined sets; complete set or score threshold.
  5. Movement — camera-assisted rep estimate + **always** offer wait-timer fallback (and low-confidence path).
- **Custom tasks:** Title, type, duration/target knobs (subset of type-specific config).
- **Emergency / friction:** Wait timer; override with confirmation + reason → `OverrideEvent` logged.
- **Progress (light):** Daily completions, streak, rough “time regained” estimate.
- **Settings:** Appearance (light/dark/system), haptics/sounds, per-type strictness where applicable.

## Explicitly out of MVP (backlog)

- Cloud sync, accounts, social / leaderboards.
- Cross-device blocking (e.g. Mac) unless later phase.
- “Perfect” anti-cheat; honesty + friction only.
- Third-party analytics SDKs (optional on-device event log only).
- IAP / subscriptions (revisit after beta).

## Success metrics (beta)

- First block profile configured in **under 60 seconds** (motivated user).
- Every task type: start → complete → unlock → expiry → re-gate without dead ends.
- Movement: fallback path always available if detector fails or user declines camera.

## Change control

Any change to minimum iOS, monetization, or account model requires updating this file and re-estimating Phase 1–3.
