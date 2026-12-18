# IMPLEMENTATION_PLAN.md — GUARDIA

## 1. Goal

- **App Name:** GUARDIA (`com.example.guardia`)
- **Problem Statement:** Many people are unsure about their rights or the correct steps related to an online safety checklist. GUARDIA explains online safety and digital rights in plain language and organizes key points, real-world examples, and practical guidance.
- **Outcome:** Users can complete a structured online safety checklist assessment, identify missing actions automatically, and save and manage a prioritized follow-up checklist offline.

---

## 2. Screens & Bottom Navigation

GUARDIA uses a Material 3 `NavigationBar` with **4 primary destinations**:

1. **Overview (`OverviewScreen`)** — Displays overall readiness score, category completion breakdown, top missing high-priority actions, and quick links to start/resume the assessment or review saved follow-ups.
2. **Checklist (`AssessmentScreen`)** — Interactive structured online safety assessment grouped across 4 categories (*Accounts & Passwords*, *Privacy & Sharing*, *Devices & Networks*, *Rights & Reporting*) with `Done` / `Missing` / `N/A` toggles and a plain-language detail sheet ("Why it matters", example, and action steps).
3. **Follow-Up (`FollowUpScreen`)** — Prioritized action checklist populated from identified missing actions and user-added tasks, with `High` / `Medium` / `Low` priority filters, completion toggles, and remove/edit actions.
4. **Guide (`GuideScreen`)** — Searchable plain-language guide covering online safety fundamentals, digital rights, concrete examples (phishing, account compromise, data/takedown requests, public Wi-Fi), and practical step-by-step responses.

**Secondary UI (sheets/dialogs, not separate nav tabs):**
- **Checklist Item Detail Sheet** — Plain-language explanation, example, step-by-step fix, and priority indicator.
- **Appearance & Data Sheet** — Light / Dark / System theme toggle and reset local progress option.

---

## 3. Data Model & Offline-First Persistence

- **Offline-First Architecture:** All checklist items, explanations, examples, and guidance are bundled locally in `lib/data/safety_catalog.dart`. No login, backend, or internet connection is required.
- **Local Persistence (`lib/services/storage_service.dart`):** Uses `shared_preferences` (JSON-encoded strings) to store:
  - Assessment answers (`Map<String, AssessmentAnswer>`)
  - Saved prioritized follow-up items (`List<FollowUpItem>`)
  - Selected `ThemeMode` (`system`, `light`, `dark`)
- **Core Data Models (`lib/models/safety_models.dart`):**
  - `SafetyCategory`: `accounts`, `privacy`, `devices`, `rights`
  - `SafetyPriority`: `high`, `medium`, `low`
  - `AssessmentAnswer`: `unanswered`, `done`, `missing`, `notApplicable`
  - `ChecklistQuestion`: `id`, `title`, `category`, `defaultPriority`, `plainSummary`, `example`, `actionSteps`
  - `FollowUpItem`: `id`, `sourceQuestionId`, `title`, `category`, `priority`, `notes`, `isCompleted`, `createdAtIso`
  - `GuideTopic`: `id`, `title`, `category`, `summary`, `keyPoints`, `example`, `practicalSteps`

---

## 4. Theme & `lib/` File Structure

- **Theme (`lib/theme/app_theme.dart`):** Material 3 (`useMaterial3: true`) with `ColorScheme.fromSeed(seedColor: Color(0xFF0F6D66))` generating harmonious light and dark themes, rounded cards, clear priority status colors, and readable typography.
- **Folder-by-folder `lib/` structure:**

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── theme/
│   └── app_theme.dart
├── models/
│   └── safety_models.dart
├── data/
│   └── safety_catalog.dart
├── services/
│   └── storage_service.dart
├── state/
│   └── guardia_controller.dart
├── screens/
│   ├── overview_screen.dart
│   ├── assessment_screen.dart
│   ├── followup_screen.dart
│   └── guide_screen.dart
└── widgets/
    ├── score_ring.dart
    └── priority_badge.dart
```

---

## 5. Milestones & Screenshots

| Milestone | Scope & Deliverables | Screenshot |
|---|---|---|
| **M1** | Material 3 light/dark theme, 4-tab `NavigationBar` shell, and initial Overview dashboard layout | `assets/screenshots/01-shell-overview.png` |
| **M2** | Structured online safety checklist catalog, category tabs/filters, status toggles, and plain-language detail sheet | `assets/screenshots/02-assessment-checklist.png` |
| **M3** | Readiness score calculation, automatic missing-action detection, and one-tap save into Follow-Up checklist | `assets/screenshots/03-gap-detection.png` |
| **M4** | Prioritized Follow-Up screen (`High`/`Medium`/`Low` sorting & filters, completion checkboxes, custom item add/delete) | `assets/screenshots/04-followup-plan.png` |
| **M5** | Plain-language Rights & Practical Guidance library with topic search, key points, examples, and practical steps | `assets/screenshots/05-rights-guide.png` |
| **M6** | Offline `SharedPreferences` persistence, Light/Dark/System theme switcher, reset flow, and full widget/unit tests | `assets/screenshots/06-persistence-polish.png` |

---

## 6. Verification Plan (Every Milestone)

1. Run `flutter analyze` inside `Source-Code/` -> must report **0 errors**.
2. Run `flutter test` inside `Source-Code/` -> all unit and widget tests must **pass**.
3. Run `flutter run -d chrome --web-port=8080`, verify the new working state visually, and capture the milestone screenshot into `assets/screenshots/NN-short-name.png`.

---

## 7. Risks & Open Questions

- **Python missing on `PATH`:** `update_changelog.py` requires Python; if Python remains unavailable, `CHANGELOG.md` entries will be prepended directly following the exact format in `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md`.
- **`adb` not on `PATH`:** Android SDK `adb.exe` exists at `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`, with no device attached; web (`-d chrome`) handles interactive verification and screenshots, while Step 5 builds release `.apk` and `.aab`.
- **Workspace cleanup:** `test-application/` remains as the original template folder alongside the copied root template files; confirm whether to remove `test-application/` or keep it ignored before committing.
