# UX Wireframes (Low-Fi) + Gate / Unlock State Machine

**Product:** FocusPass (working title)  
**Purpose:** Screen inventory and behavioral spec before high-fidelity UI.

---

## 1. Information architecture

**Tab bar (4):** Home | Tasks | Blocks | Progress  
**Modal / full-screen flows:** Onboarding (first launch), Gate, Task runner, Emergency / fallback.

---

## 2. Wireframe checklist (ASCII)

### Onboarding - Screen A: Value

```
+------------------------------------------+
|  [illustration slot]                     |
|  Less mindless scrolling                 |
|  Short line of support copy              |
|                    [ Continue ]          |
+------------------------------------------+
```

### Onboarding - Screen B: How it works

```
+------------------------------------------+
|  How FocusPass works                     |
|  1. Pick apps to gate                    |
|  2. Choose a micro-task                  |
|  3. Earn a short unlock                  |
|                    [ Continue ]          |
+------------------------------------------+
```

### Onboarding - Screen C: Permissions explainer

```
+------------------------------------------+
|  Screen Time access                      |
|  We use Apple's tools to pause           |
|  distracting apps.                       |
|  [ Learn more ]                          |
|       [ Authorize Screen Time ]          |
|  Camera (optional) for movement tasks    |
+------------------------------------------+
```

### Onboarding - Screen D: Quick setup wizard

```
+------------------------------------------+
|  Quick setup                             |
|  Step 1/3: Pick apps                   |
|  [ App picker ... ]                      |
|  Step 2/3: Default tasks               |
|  [ Task pack chips ]                     |
|  Step 3/3: Unlock length               |
|  ( ) 5m  (*) 10m  ( ) 15m                |
| [ Finish ]                 |
+------------------------------------------+
```

### Home

```
+------------------------------------------+
| FocusPass                    [ Settings ]|
| +--------------------------------------+ |
| | Focus: On  Profile: Social           | |
| | [ Start session ]                    | |
| +--------------------------------------+ |
| Today: 3 tasks Streak: 5               |
| Next: Evening block 6:00 PM              |
| [ Continue last task ]                   |
+------------------------------------------+
| [ Home ] [ Tasks ] [ Blocks ] [ Progress ]|
+------------------------------------------+
```

### Tasks

```
+------------------------------------------+
| Tasks                                    |
| Built-in                                 |
|  Reading, Writing, Breath, Flashcards... |
| My tasks                                 |
|  [ + New custom task ]                   |
| Flashcard sets                           |
|  [ + New set ]                           |
+------------------------------------------+
```

### Blocks (list)

```
+------------------------------------------+
| Blocks                                   |
| [ + New profile ]                        |
| +--------------------------------------+ |
| | Social - Always on                   | |
| | Apps: IG, TikTok, ...                | |
| +--------------------------------------+ |
+------------------------------------------+
```

### Block profile editor

```
+------------------------------------------+
| Edit profile                             |
| Name [________________]                  |
| Apps / categories [ Pick ]               |
| Rule: Always / Schedule / Session        |
| Default tasks [ Assign ]                 |
| Unlock duration [ 10 min ]               |
| [ Save ]                                 |
+------------------------------------------+
```

### Gate (blocked attempt)

```
+------------------------------------------+
| Paused - Instagram                       |
| Complete a quick task to unlock          |
| for 10 min.                              |
| Task: Read (2 min)                       |
| [ Start task ]                           |
| [ I need help - Fallback ]               |
+------------------------------------------+
```

### Task runner - Reading

```
+------------------------------------------+
| Reading                                  |
| [ passage scroll area ]                  |
| progress [=====> ]                    |
| [ Done - disabled until rules pass ]     |
+------------------------------------------+
```

### Success + unlock countdown

```
+------------------------------------------+
| Nice work                                |
| Unlocked for 10:00                       |
| [ Open Instagram ]                       |
| (countdown / Live Activity slot)         |
+------------------------------------------+
```

### Fallback - low confidence / detector

```
+------------------------------------------+
| Can't verify reps                        |
| Use a short wait instead?                |
| [ Wait 3 min ]    [ Try again ]          |
+------------------------------------------+
```

### Override (friction)

```
+------------------------------------------+
| Skip task?                               |
| This may affect your streak today.       |
| Reason: [ picker ]                       |
| [ Cancel ]              [ Confirm ]      |
+------------------------------------------+
```

### Progress

```
+------------------------------------------+
| Progress                                 |
| Streak - calendar strip                  |
| This week - tasks by type                |
| Milestones (light)                       |
+------------------------------------------+
```

### Settings

```
+------------------------------------------+
| Settings                                 |
| Appearance                               |
| Haptics / sounds                         |
| Task strictness                          |
| About / privacy                          |
+------------------------------------------+
```

---

## 3. Gate to Unlock state machine

**States**

| State ID | Description |
|----------|-------------|
| `idle` | No active gate; user in main app or background. |
| `gatePresented` | User attempted blocked app; gate UI shown. |
| `taskRunning` | User in task runner (subtype per task). |
| `taskCompleted` | Validation passed; preparing unlock token. |
| `unlockActive` | Time-limited access; countdown running. |
| `unlockExpired` | Window ended; blocking effective again. |
| `fallbackTimer` | User on wait-timer path instead of primary validation. |
| `overridePending` | User initiated skip; confirmation sheet up. |
| `overrideApplied` | Override logged; return to `idle` or limited unlock per product rule. |

**Events**

- `E_blockedAppOpen` - from `idle` / `unlockExpired`: if no valid unlock token then `gatePresented`
- `E_startTask` - `taskRunning`
- `E_taskSuccess` - `taskCompleted` then emit unlock then `unlockActive`
- `E_taskFailLowConfidence` - `fallbackTimer` then `unlockActive` after timer OR retry
- `E_userRequestOverride` - `overridePending`
- `E_overrideConfirm` - `overrideApplied` (log `OverrideEvent`) - policy: short unlock or `idle`
- `E_unlockTickEnd` - `unlockExpired`
- `E_dismissGate` (without completing) - remain blocked or `idle` per iOS behavior (document in spike)

**Invariants**

1. No state may leave user stuck with no action (always Cancel, Fallback, or Confirm).
2. `unlockActive` must store: `profileId`, `expiresAt`, `grantedBy` (task type or fallback/override).
3. On app relaunch, rehydrate from persistence: if `now < expiresAt` then `unlockActive`, else `unlockExpired`.

**Mermaid**

```mermaid
stateDiagram-v2
    [*] --> idle
    idle --> gatePresented: blockedAppOpen_noToken
    gatePresented --> taskRunning: startTask
    taskRunning --> taskCompleted: validateOK
    taskCompleted --> unlockActive: grantWindow
    taskRunning --> fallbackTimer: lowConfidence_or_userChoice
    fallbackTimer --> unlockActive: timerDone_grantWindow
    gatePresented --> overridePending: requestOverride
    overridePending --> overrideApplied: confirmOverride
    overrideApplied --> idle: policyDone
    unlockActive --> unlockExpired: windowExpired
    unlockExpired --> idle: userInMainApp
    gatePresented --> idle: dismiss_onlyIfAllowed
```

---

## 4. Copy principles

- Supportive, non-shaming.
- One clear explanation for Screen Time permission.
- Fallback copy never implies failure of the user ("Let's use a timer instead").
