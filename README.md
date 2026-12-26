# GUARDIA — Online Safety Checklist & Digital Rights App

**GUARDIA** is an offline-first Flutter mobile and web application designed to help users understand their digital rights and practical online safety steps in plain language, complete a structured self-assessment, detect missing protections, and save a prioritized follow-up checklist.

---

## Objectives

- **Plain-Language Guidance:** Explain online safety topics and digital rights clearly using key points, real-world examples, and step-by-step actions.
- **Structured Assessment:** Organize 12 practical safety checks across 4 pillars (*Accounts & Passwords*, *Privacy & Sharing*, *Devices & Networks*, *Rights & Reporting*).
- **Gap Analysis & Follow-Up Plan:** Calculate overall and per-pillar readiness scores, identify missing actions, and save a prioritized (`High` / `Medium` / `Low`) follow-up checklist offline.

---

## Implemented Features

1. **Overview & Category Readiness Dashboard (`OverviewScreen`)**
   - Circular readiness score ring (`0%–100%`) plus `Done`, `Missing`, and `Follow-ups` counters.
   - Per-pillar readiness progress cards with tap-to-filter navigation into the checklist.
   - Automatic **Identified Missing Actions** summary card with one-tap gap saving and clipboard summary export.

2. **Structured Safety Checklist (`AssessmentScreen`)**
   - 12 curated checklist items across 4 categories with `Done`, `Missing`, and `N/A` toggles.
   - Category filter chips, assessment progress bar, missing-action banner, and per-item **Details** bottom sheet (*Why it matters*, *Real-world example*, *Practical steps*).

3. **Prioritized Follow-Up Plan (`FollowUpScreen`)**
   - Auto-populated from detected checklist gaps plus user-created custom actions (`+ Add Action` form with validation).
   - Priority filtering (`All`, `High`, `Medium`, `Low`), `Open only` filter, completion checkboxes, priority editing, delete/clear completed actions, and clipboard export (`Copy Plan`).

4. **Rights & Practical Guide (`GuideScreen`)**
   - 8 plain-language educational topics covering data access/deletion rights, phishing & OTP scams, breach response, passphrases, 2FA, social privacy, app permissions, and device/Wi-Fi safety.
   - Live search, category filtering, detail sheets (*Key Points*, *Practical Example*, *What You Can Do*), and quick links to related checklist items.

5. **Offline Persistence, Themes & Controls**
   - Local persistence via `shared_preferences` (assessment answers, follow-up items, theme preference).
   - Material 3 light, dark, and system theme switching, plus confirmation-guarded progress reset.

---

## Tech Stack

- **Framework:** Flutter `3.35.4` (`stable`), Dart `3.9.2`
- **UI:** Material 3 (`useMaterial3: true`, `ColorScheme.fromSeed`)
- **Local Storage:** `shared_preferences` (`^2.5.5`)
- **Testing:** `flutter_test` (unit + widget tests with mocked `SharedPreferences`)

---

## Repository Structure

```text
worldrecord/
├── Source-Code/                   # Flutter application (Android + Web)
│   ├── lib/
│   │   ├── main.dart              # Entry point & async controller initialization
│   │   ├── app.dart               # MaterialApp, 4-tab NavigationBar shell & menu
│   │   ├── theme/app_theme.dart   # Material 3 light/dark theme configuration
│   │   ├── models/safety_models.dart
│   │   ├── data/safety_catalog.dart
│   │   ├── services/storage_service.dart
│   │   ├── state/guardia_controller.dart
│   │   ├── screens/
│   │   │   ├── overview_screen.dart
│   │   │   ├── assessment_screen.dart
│   │   │   ├── followup_screen.dart
│   │   │   └── guide_screen.dart
│   │   └── widgets/
│   │       ├── score_ring.dart
│   │       └── priority_badge.dart
│   ├── test/widget_test.dart      # Unit & widget test suite
│   └── pubspec.yaml
├── assets/screenshots/            # Development screenshots (01–05)
├── apk/                           # Release APK output folder
├── setup/                         # Commit changelog skill, AGENTS.md, keylogger scripts
├── IMPLEMENTATION_PLAN.md
├── CHANGELOG.md
└── README.md
```

---

## Setup & Execution

All Flutter commands run inside `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
```

### Build Release APK

```powershell
cd Source-Code
flutter build apk --release
```

The release APK is generated at `Source-Code\build\app\outputs\flutter-apk\app-release.apk` and copied to `apk\guardia-1.0.0.apk`.
