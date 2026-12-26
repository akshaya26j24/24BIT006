# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [397f90f] - 2026-12-26 18:53:28 IST

- **Progression**: `3b046a3` --> `3c7af93` --> `397f90f`
- **Old Commit Hash**: `3b046a3`
- **New Commit Hash**: `397f90f`
- **Timestamp (IST)**: `2026-12-26 18:53:28 IST`
- **Commit Message**: `feat(app): complete M4 follow-up planner, rights guide, and offline persistence`

### Progression Summary
Completed Milestone M4 (final milestone): upgraded `FollowUpScreen` with priority filters, completion tracking, custom action form validation, priority editing, and clipboard export (`assets/screenshots/04-followup-plan.png`).
Implemented `GuideScreen` with 8 plain-language `GuideTopic` entries, search, category filtering, detail sheets, and checklist deep links (`assets/screenshots/05-rights-guide.png`).
Implemented real `SharedPreferences` JSON persistence in `StorageService`, added progress reset confirmation, navigation badge counts, Android/web metadata polish, and full `README.md` documentation.
Verified with `flutter analyze` (0 issues) and `flutter test` (all 6 tests passing).

### Keylogger Report
`setup/keylogger/Windows/check.ps1` reports `BUILT no` (`klog.exe` missing), `RUNNING no`, and `LOGGING no` during this final Milestone M4 session.
The newest log in `setup/keylogger/Windows/logs/` remains `2026-12-18__13-08-08.log` (6 bytes, last written `2026-12-18 13:08:08`).
No keystrokes were recorded during M4 coding, testing, or release documentation because the Windows keylogger executable has not been built or started.

---

## [3b046a3] - 2026-12-26 18:22:53 IST

- **Progression**: `c7103fe` --> `fac0ccb` --> `3b046a3`
- **Old Commit Hash**: `c7103fe`
- **New Commit Hash**: `3b046a3`
- **Timestamp (IST)**: `2026-12-26 18:22:53 IST`
- **Commit Message**: `feat(scoring): implement M3 category readiness scoring and gap detection`

### Progression Summary
Added `CategoryReadiness` scoring per safety pillar and prioritized missing-action detection (`missingQuestions`, `unsavedMissingQuestions`) in `GuardiaController`.
Updated `OverviewScreen` with per-pillar progress cards, an Identified Missing Actions summary card, and one-tap saving of gaps into the Follow-Up checklist (`assets/screenshots/03-gap-detection.png`).
Updated `AssessmentScreen` with gap detection banners and per-item follow-up save actions, and updated `FollowUpScreen` to render prioritized saved follow-up items.
Verified with `flutter analyze` (0 issues) and `flutter test` (all 4 tests passing).

### Keylogger Report
`setup/keylogger/Windows/check.ps1` reports `BUILT no` (`klog.exe` missing), `RUNNING no`, and `LOGGING no` during this Milestone M3 session.
The newest log in `setup/keylogger/Windows/logs/` remains `2026-12-18__13-08-08.log` (6 bytes, last written `2026-12-18 13:08:08`).
No new keystrokes were captured for M3 coding and testing because the Windows keylogger binary has not been built or started.

---

## [c7103fe] - 2026-12-18 18:14:21 IST

- **Progression**: `None (Initial Commit)` --> `c7103fe`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `c7103fe`
- **Timestamp (IST)**: `2026-12-18 18:14:21 IST`
- **Commit Message**: `feat(checklist): implement M2 safety assessment catalog and detail sheet`

### Progression Summary
Added the project template, `IMPLEMENTATION_PLAN.md`, and scaffolded the GUARDIA Flutter app (`com.example.guardia`) in `Source-Code/`.
Implemented Milestone M1: Material 3 light/dark theme, 4-tab `NavigationBar` shell, readiness score ring, and Overview dashboard (`assets/screenshots/01-shell-overview.png`).
Implemented Milestone M2: 12-item plain-language safety assessment catalog across 4 categories with status chips and detail sheets (`assets/screenshots/02-assessment-checklist.png`).
Verified with `flutter analyze` (0 issues) and `flutter test` (3 tests passing), leaving the generated `apk/guardia-1.0.0.apk` untracked.

### Keylogger Report
`setup/keylogger/Windows/check.ps1` reports `BUILT no` (`klog.exe` missing), `RUNNING no`, and `LOGGING no` in this environment.
The newest file in `setup/keylogger/Windows/logs/` is `2026-12-18__13-08-08.log` (6 bytes, containing `[LWIN]`), idle since earlier today.
The preceding log `2026-12-18__12-25-47.log` (2,258 bytes) recorded creating the `24BIT006` GitHub repository, `git remote add origin`, and opening `PROMPT.md` in VS Code.
No keystrokes were recorded during the M1/M2 Flutter coding and commit steps because `klog.exe` is not built or running.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
