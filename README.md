<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green" alt="Platform" />
  <img src="https://img.shields.io/badge/i18n-EN%20%7C%20ES-blue" alt="i18n" />
</p>

<h1 align="center">ReadyBlock</h1>
<p align="center"><strong>Community Emergency Preparedness &mdash; Mobile App</strong></p>
<p align="center">
  Companion Flutter app for the <a href="https://readyblock-hatch.web.app">ReadyBlock web platform</a>.<br/>
  Empowers neighborhoods to prepare for, respond to, and recover from emergencies &mdash; block by block.
</p>
<p align="center">
  <a href="https://www.youtube.com/shorts/cMQAAtAUSHQ">Video Walkthrough</a> &nbsp;&middot;&nbsp;
  <a href="https://readyblock-hatch.web.app">Live Web App</a> &nbsp;&middot;&nbsp;
  <a href="https://github.com/SirPsycho828/ReadyBlock">Web App Repo</a>
</p>

---

## Context

ReadyBlock was born from Hurricane Helene, which knocked out power, water, and cell service across Asheville, NC for two weeks in September 2024. This Flutter mobile app was built during a **24-hour hackathon** as part of the [HatchThis](https://hatchthis.io) startup incubator, extending the [React web app](https://github.com/SirPsycho828/ReadyBlock) to native mobile with full feature parity.

Both apps share the same Firebase backend, Firestore security rules, and Cloud Functions.

---

## Demo

<p align="center">
  <a href="https://www.youtube.com/shorts/cMQAAtAUSHQ">
    <img src="https://img.youtube.com/vi/cMQAAtAUSHQ/0.jpg" alt="ReadyBlock Walkthrough" width="240" />
    <br/>
    <strong>Watch the walkthrough on YouTube Shorts</strong>
  </a>
</p>

---

## Screenshots

<table>
  <tr>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-05.webp" alt="Blue Sky resident dashboard with readiness score and quick actions" width="200" />
      <br />
      <sub><b>Resident Home</b></sub>
    </td>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-06.webp" alt="Neighborhood map with boundary polygon and rally point markers" width="200" />
      <br />
      <sub><b>Map &mdash; Rally Points</b></sub>
    </td>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-09.webp" alt="Storm mode dashboard with active event and I'm Okay button" width="200" />
      <br />
      <sub><b>Storm Mode</b></sub>
    </td>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-25.webp" alt="I'm Okay safety check-in with countdown timer" width="200" />
      <br />
      <sub><b>I'm Okay Check-In</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-17.webp" alt="Captain Dashboard with welfare status and emergency controls" width="200" />
      <br />
      <sub><b>Captain Dashboard</b></sub>
    </td>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-18.webp" alt="Members list with welfare check statuses" width="200" />
      <br />
      <sub><b>Members &mdash; Welfare</b></sub>
    </td>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-20.webp" alt="City admin dashboard with city-wide stats and map" width="200" />
      <br />
      <sub><b>City Admin</b></sub>
    </td>
    <td align="center">
      <img src="https://readyblock-hatch.web.app/pitch/images/slide-22.webp" alt="City neighborhoods list with detail panel" width="200" />
      <br />
      <sub><b>Neighborhoods</b></sub>
    </td>
  </tr>
</table>

> Screenshots are from the [web app](https://github.com/SirPsycho828/ReadyBlock) &mdash; the Flutter app implements the same screens and features with native mobile navigation.

---

## Overview

ReadyBlock connects households within a neighborhood into a real-time preparedness network. Residents register their household, log emergency resources and skills, designate rally points, and can instantly notify loved ones they're safe with the **"I'm Okay"** feature.

This Flutter app provides full mobile parity with the React web app, sharing the same Firebase backend and Firestore security rules.

## Features

<table>
  <tr>
    <td width="50%">
      <strong>Dashboard</strong><br/>
      Block readiness score, setup progress tracker, neighborhood stats, and resource inventory at a glance.
    </td>
    <td width="50%">
      <strong>Interactive Map</strong><br/>
      OpenStreetMap-powered neighborhood view with household pins, boundary polygon, and rally point markers.
    </td>
  </tr>
  <tr>
    <td>
      <strong>I'm Okay</strong><br/>
      One-tap safety check-in with countdown timer. Queues SMS/email to designated contacts &mdash; works offline.
    </td>
    <td>
      <strong>Profile Management</strong><br/>
      Household info, emergency contacts, shareable resources, and skills/certifications &mdash; all synced to Firestore.
    </td>
  </tr>
  <tr>
    <td>
      <strong>Bilingual (EN/ES)</strong><br/>
      Full English and Spanish support with persistent locale preference. Every screen translates in real-time.
    </td>
    <td>
      <strong>Privacy Controls</strong><br/>
      Granular sharing scope (coordinator only, neighbors, or private) for sensitive medical and mobility data.
    </td>
  </tr>
  <tr>
    <td>
      <strong>Dark Mode</strong><br/>
      Custom "Storm" dark theme alongside "Blue Sky" light mode, with system-auto detection.
    </td>
    <td>
      <strong>Role-Based UI</strong><br/>
      Adaptive navigation for residents, coordinators (block captains), and city/county admins.
    </td>
  </tr>
</table>

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.41 / Dart 3.11 |
| State Management | Provider + ChangeNotifier |
| Backend | Firebase Auth, Cloud Firestore, Cloud Functions |
| Maps | flutter_map 7.0 + OpenStreetMap tiles |
| Typography | Google Fonts (DM Serif Display, DM Sans) |
| Persistence | SharedPreferences (theme, locale) |
| i18n | Custom `LocaleProvider` with translation maps |

## Architecture

```
lib/
├── main.dart                    # App entry, Firebase init, MultiProvider setup
├── firebase_options.dart        # FlutterFire config (auto-generated)
│
├── models/                      # Immutable data classes with Firestore serialization
│   ├── app_user.dart            # User model with role hierarchy
│   ├── household.dart           # Household, EmergencyContact, Resource, Skill
│   ├── neighborhood.dart        # Neighborhood with boundary, rally points
│   ├── rally_point.dart         # Rally point with supplies list
│   ├── emergency_event.dart     # Emergency event model
│   └── welfare_check.dart       # Welfare check-in model
│
├── services/                    # Firestore CRUD + stream abstractions
│   ├── auth_service.dart        # Firebase Auth wrapper
│   ├── household_service.dart   # Households, contacts, resources, skills
│   ├── neighborhood_service.dart
│   ├── emergency_service.dart
│   └── welfare_service.dart
│
├── providers/                   # ChangeNotifier state management
│   ├── auth_provider.dart       # Auth state + user session
│   ├── household_provider.dart  # Household data + neighborhood resources
│   ├── neighborhood_provider.dart
│   ├── welfare_provider.dart
│   ├── emergency_provider.dart
│   ├── theme_provider.dart      # ThemeMode persistence
│   └── locale_provider.dart     # EN/ES locale with SharedPreferences
│
├── screens/
│   ├── auth/
│   │   └── login_screen.dart    # Sign in / sign up with gradient background
│   ├── shell/
│   │   ├── app_shell.dart       # Role-based navigation shell
│   │   ├── bottom_tab_bar.dart  # Custom animated tab bar
│   │   └── top_nav_bar.dart     # Admin top navigation
│   ├── resident/
│   │   ├── dashboard_screen.dart  # Home with readiness, progress, stats
│   │   ├── map_screen.dart        # Leaflet map with boundary + pins
│   │   ├── profile_screen.dart    # Household profile CRUD
│   │   ├── settings_screen.dart   # Theme, language, privacy controls
│   │   ├── plans_screen.dart      # Emergency action plans
│   │   ├── im_okay_screen.dart    # Safety check-in flow
│   │   └── im_alive_screen.dart   # Placeholder for future feature
│   ├── coordinator/               # Block captain views
│   │   ├── dashboard_screen.dart
│   │   ├── members_screen.dart
│   │   ├── welfare_screen.dart
│   │   ├── emergency_mode_screen.dart
│   │   └── drill_screen.dart
│   └── admin/                     # City/county admin views
│       ├── overview_screen.dart
│       └── neighborhoods_screen.dart
│
├── widgets/                     # Shared UI components + theme definitions
│   ├── readyblock_theme.dart    # ReadyBlockColors + light/dark ThemeData
│   ├── status_badge.dart
│   ├── stat_card.dart
│   ├── section_header.dart
│   ├── emergency_banner.dart
│   └── rally_point_card.dart
│
└── l10n/
    └── translations.dart        # EN + ES translation maps (~200 keys each)
```

## Security Model

This app shares Firestore security rules with the web platform:

- **Authentication** &mdash; Firebase Auth required for all operations
- **Household isolation** &mdash; Users can only read/write their own household data
- **Neighborhood scoping** &mdash; Resource and skill queries require `neighborhoodId` filter matching the user's assigned neighborhood
- **Sensitive data** &mdash; Medical/mobility info stored in a `sensitive` subcollection with owner-only access
- **Role hierarchy** &mdash; `householdMember` &rarr; `householdAdmin` &rarr; `blockCaptain` &rarr; `neighborhoodCaptain` &rarr; `cityCountyCaptain`

## Getting Started

### Prerequisites

- Flutter SDK 3.24+ ([install](https://docs.flutter.dev/get-started/install))
- Firebase project with Auth + Firestore enabled
- Android Studio or Xcode for emulator/simulator

### Setup

```bash
# Clone the repo
git clone https://github.com/SirPsycho828/ReadyBlock-Flutter.git
cd ReadyBlock-Flutter

# Install dependencies
flutter pub get

# Configure Firebase (requires FlutterFire CLI)
flutterfire configure

# Run on connected device or emulator
flutter run
```

### Environment

The app connects to the same Firebase project as the [ReadyBlock web app](https://github.com/SirPsycho828/ReadyBlock). Firebase config is in `lib/firebase_options.dart` (auto-generated by FlutterFire CLI, excluded from version control for security).

### Build

```bash
# Android APK
flutter build apk --release

# iOS (requires Xcode + Apple Developer account)
flutter build ios --release
```

## Design System

ReadyBlock uses a custom color system inspired by natural preparedness themes:

| Token | Light | Dark | Usage |
|-------|-------|------|-------|
| `blockTeal` | `#1D5C5C` | &mdash; | Primary brand, CTA buttons |
| `signalTeal` | &mdash; | `#4DB8A0` | Dark mode primary |
| `paper` | `#FAF7F2` | &mdash; | Light scaffold background |
| `stormDeep` | &mdash; | `#0D2B2B` | Dark scaffold background |
| `coral` | `#E05C3A` | `#E05C3A` | Alerts, destructive actions |
| `amber` | `#F59E0B` | `#FBBF24` | Warnings, "You" marker |

Typography: **DM Serif Display** for headings, **DM Sans** for body text.

## Related

- [ReadyBlock Web App (React)](https://github.com/SirPsycho828/ReadyBlock) &mdash; React + Vite + Firebase PWA &mdash; [live demo](https://readyblock-hatch.web.app)
- [Video Walkthrough](https://www.youtube.com/shorts/cMQAAtAUSHQ) &mdash; YouTube Shorts demo of the app in action
- Shared Firebase backend with Firestore rules, Cloud Functions, and seed data

## License

This project is proprietary. All rights reserved.
