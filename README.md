# Vetri Tamil Nadu Super App

Independent UI-only Flutter concept for a citizen services super app in Tamil Nadu (`vetri_tn_super_app`, `v0.1.0+1`).

> **Disclaimer:** This is an unofficial UI/UX prototype powered by in-memory demo data with no backend. It is **not** affiliated with, endorsed by, or connected to TVK or the Government of Tamil Nadu. Theme colors (`#791E2D`, `#5A1421`, `#F4C430`) are concept choices, not verified official hex codes.

## Implemented Features

- **Authentication ([`lib/auth.dart`](lib/auth.dart)):**
  - `+91` 10-digit mobile number sign-in with 6-digit OTP verification (demo accepts any 6 digits except `000000`) and a 30-second resend timer.
  - Simulated one-tap DigiLocker sign-in.
- **Navigation & Home ([`lib/tabs.dart`](lib/tabs.dart), [`lib/ui.dart`](lib/ui.dart)):**
  - 4-tab floating pill bottom navigation bar (`Home`, `Services`, `Track`, `Profile`) with light/dark theme support, system-bar inset handling, and live English/Tamil updates.
  - Home dashboard with active application progress card, 8 quick-access service shortcuts, Citizen Card and Right to Service cards, recent activity, unread notification badge, and an offline-simulation state.
- **Services Directory & Search ([`lib/data.dart`](lib/data.dart), [`lib/tabs.dart`](lib/tabs.dart), [`lib/flows.dart`](lib/flows.dart)):**
  - 15 demo services across *Announced*, *Campaign plan*, and *Concept* categories (Birth certificate, Ration card, Licence renewal, Land records, Pension, Welfare enrolment, Citizen Card, Grievances, Community cert., Income cert., Patta / Chitta, Electricity bill, Water bill, Property tax, Education aid).
  - Services tab skeleton loader and pull-to-refresh; bilingual English/Tamil service search with empty-state fallback.
- **Application, Tracking & Grievance Flows ([`lib/flows.dart`](lib/flows.dart)):**
  - 4-step application wizard (*Your details*, *Upload documents* with draft saving, simulated *Pay fee* screen for ₹120 via UPI/Card/Net banking, and *Review & submit*).
  - Application tracker (`All`, `In review`, `Approved`, `Drafts`) with draft resumption, 4-stage timeline (*Submitted*, *Under review*, *Approved*, *Certificate ready*), and a demo *Advance status* action.
  - Grievance filing (`GRV-xxxx`) with category dropdown, details validation, simulated attachment toggle, and escalation path preview.
- **Citizen Card, Documents, Notifications & Settings ([`lib/flows.dart`](lib/flows.dart)):**
  - Citizen Privilege Card concept view with 4 matched schemes.
  - Documents vault with simulated DigiLocker document fetch (`Community certificate`).
  - Notifications view grouped into *Today* and *Earlier* with *Mark all read*.
  - Bilingual **English / தமிழ்** switcher, dark mode toggle, text scale slider (`90%`–`120%`), push/biometric switches (UI state only), and offline-mode simulation.

## Tech Stack

- **Framework:** Flutter `3.50.1` (Material 3, system fonts for identical offline rendering)
- **Language:** Dart (`>=3.3.0 <4.0.0`, tested on Dart `3.14.0`)
- **Android Build:** Gradle Kotlin DSL (`android/build.gradle.kts`, `com.example.vetri_tn_super_app`)
- **Dependencies:** `flutter` SDK only (`flutter_test` for widget tests; no third-party runtime packages)

## Prerequisites

- Flutter SDK (`3.33+` / `3.50.1` stable channel)
- Android SDK & JDK 17 (for building or running Android APKs)

## Installation & Usage

```bash
git clone https://github.com/nfsprogramming/TN-VETRI-SUPER-APP.git
cd TN-VETRI-SUPER-APP
flutter pub get
flutter run
```

To add scaffolding for non-Android targets (iOS, Web, Desktop):

```bash
flutter create . --project-name vetri_tn_super_app --platforms=ios,web,windows,macos,linux
```

## Project Structure

```text
.
├── .github/workflows/
│   └── build-apk.yml         # CI/CD workflow for analysis, tests, and release APK builds
├── android/                  # Android Gradle Kotlin DSL project scaffolding
├── lib/
│   ├── main.dart             # App entry point (Root), MaterialApp & theme setup
│   ├── data.dart             # Demo models, service catalog, AppState, Tamil translations
│   ├── ui.dart               # Shared palette extension, buttons, cards, scaffold helpers
│   ├── auth.dart             # Mobile number login and 6-digit OTP verification
│   ├── tabs.dart             # Shell, floating NavBar, Home, Services, MyApps, Profile tabs
│   └── flows.dart            # Search, service detail, 4-step apply, track, grievance, settings
├── test/
│   └── widget_test.dart      # Login smoke test and NavBar layout/inset/Tamil widget tests
├── analysis_options.yaml     # Analyzer excludes for build/ and android/
├── pubspec.yaml              # Package manifest (version 0.1.0+1)
└── LICENSE                   # MIT License
```

## Testing & Analysis

```bash
dart analyze
flutter analyze --no-fatal-infos
flutter test
```

## Build & Download

Build a release Android APK locally:

```bash
flutter build apk --release
```

The compiled APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

Prebuilt release APKs are published on the [GitHub Releases](https://github.com/nfsprogramming/TN-VETRI-SUPER-APP/releases) page.

## Limitations

- **No backend or persistence:** In-memory state (`AppState`) resets on restart; OTP, DigiLocker, file attachments, and payments are simulated.
- **Android packaging defaults:** Only `android/` is checked in; `applicationId` is `com.example.vetri_tn_super_app` and release builds use the debug signing config in `android/app/build.gradle.kts`.
- **Material deprecation infos:** Imports of `package:flutter/material.dart` emit analyzer `info` notices on Flutter 3.47+ (retained to avoid adding an external `material_ui` dependency).

## Contributing

Issues and pull requests are welcome. Please run `dart analyze` and `flutter test` before opening a pull request.

## License

Licensed under the [MIT License](LICENSE) © 2026 Nifras (`nfsprogramming`).
