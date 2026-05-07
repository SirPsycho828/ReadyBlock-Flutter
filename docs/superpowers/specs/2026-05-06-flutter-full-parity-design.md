# ReadyBlock Flutter — Full Parity Design Spec

**Date:** 2026-05-06
**Approach:** Layer-by-layer (models → services → providers → screens → theme polish)
**Scope:** Full parity with React web app — Resident, Coordinator, and Admin portals
**Target:** Web (Chrome) primary, Android secondary

---

## 1. Data Models

All models include `createdAt` and `updatedAt` Timestamp fields for audit logging and sync tracking. All models have `fromFirestore(String id, Map<String, dynamic> data)` factory constructors and `toMap()` for writes.

```
lib/models/
├── app_user.dart          — uid, email, displayName, role, neighborhoodId, cityId, address, phone, pets, languages, needs, dataSharing, createdAt, updatedAt
├── neighborhood.dart      — id, name, householdCount, emergencyMode, emergencyEventName, primaryRallyPoint, readinessScore, resources, createdAt, updatedAt
├── household.dart         — id, name, address, memberCount, pets, languages, resources, skills, emergencyContacts, welfareStatus, createdAt, updatedAt
├── rally_point.dart       — id, name, description, lat, lng, supplies, createdAt, updatedAt
├── emergency_event.dart   — id, name, active, startedAt, startedBy, isDrill, createdAt, updatedAt
└── welfare_check.dart     — id, householdId, status (safe/needCheck/needHelp/noStatus), updatedAt, notes, createdAt, updatedAt
```

### Role Hierarchy (existing, unchanged)
```
unverified < householdMember < householdAdmin < blockCaptain < neighborhoodCaptain < cityCountyCaptain
```

---

## 2. Services

Each service wraps Firestore operations for one domain. All mutation methods return `({bool success, String? error})` or `({bool success, String? error, T? data})`. Streams return `Stream<List<T>>` for collections and `Stream<T?>` for single documents.

```
lib/services/
├── auth_service.dart            — signIn, signUp, signOut, fetchUserRole (exists)
├── neighborhood_service.dart    — get, stream, listByCity, updateEmergencyMode
├── household_service.dart       — CRUD, streamByNeighborhood, updateWelfareStatus, manage members/contacts/resources/skills
├── rally_point_service.dart     — listByNeighborhood, CRUD
├── emergency_service.dart       — activateEmergency, endEmergency, activateDrill, endDrill, streamActiveEvent
└── welfare_service.dart         — streamByNeighborhood, updateStatus, batchReset
```

---

## 3. Providers (State Management)

Each provider wraps a service, holds state, and notifies listeners via `ChangeNotifier`. Registered via `MultiProvider` in `main.dart`.

```
lib/providers/
├── auth_provider.dart            — exists, keep as-is
├── neighborhood_provider.dart    — current neighborhood stream, list for admin, emergency toggle
├── household_provider.dart       — current household, household list for coordinators, CRUD operations
├── welfare_provider.dart         — welfare check stream, status updates, grouped by priority
├── emergency_provider.dart       — active event stream, activate/end emergency/drill
└── theme_provider.dart           — light/dark/system mode, persisted to SharedPreferences
```

`NeighborhoodProvider` and `HouseholdProvider` subscribe to Firestore streams based on authenticated user's `neighborhoodId`. `ThemeProvider` reads/writes locally only.

---

## 4. Screens & Navigation

Three role-based shells with different navigation. `AppShell` switches layout based on user role. Routing via `GoRouter` with auth gate redirect.

### Auth Screens
```
lib/screens/auth/
├── login_screen.dart              — email/password (exists)
├── sign_up_screen.dart
├── reset_password_screen.dart
└── onboarding_screen.dart         — 9-step profile wizard (name, address, basics, contacts, pets, resources, skills, languages, needs)
```

### Resident Screens (Bottom Tab Bar: Home / Map / Profile / Plans / Settings)
```
lib/screens/resident/
├── dashboard_screen.dart          — greeting, emergency banner, rally point, readiness score, quick actions, stats grid
├── map_screen.dart                — flutter_map + OpenStreetMap tiles, household markers (amber=you, teal=neighbors), rally point markers (red), layer toggle, legend
├── profile_screen.dart            — household info, emergency contacts CRUD, resources CRUD, skills CRUD
├── plans_screen.dart              — rally points info, scenario cards (fire/flood/earthquake/power outage) with expandable detail
├── settings_screen.dart           — theme toggle (light/system/dark), language, data sharing privacy, sign out
└── im_alive_screen.dart           — big button → confirm dialog → 60s countdown with undo → sent confirmation
```

### Coordinator Screens (Bottom Tab Bar: Home / Map / Dashboard / Members / Settings)
```
lib/screens/coordinator/
├── dashboard_screen.dart          — coordinator overview (placeholder)
├── members_screen.dart            — household roster with search
├── welfare_screen.dart            — triage view: collapsible sections (Needs Help / Need Check / No Status / Safe), sorted by priority
├── emergency_mode_screen.dart     — activate/end emergency with event name input
└── drill_screen.dart              — start/end drill with name, disabled during real emergencies
```

### Admin Screens (Top Nav Bar: Overview / Neighborhoods)
```
lib/screens/admin/
├── overview_screen.dart           — stat cards (neighborhoods, households, avg readiness, active emergencies), neighborhood list
└── neighborhoods_screen.dart      — searchable table (name, households, score, emergency status), row color for emergency
```

### Shell
```
lib/screens/shell/
├── app_shell.dart                 — role-based layout switcher
├── bottom_tab_bar.dart            — icons + labels, 56px min height, teal active state
└── top_nav_bar.dart               — admin horizontal nav
```

---

## 5. Theme & Styling

Exact replication of the web app's visual identity.

### Color Palette

| Token | Light | Dark |
|-------|-------|------|
| Primary | #1D5C5C (Block Teal) | #4DB8A0 (Signal Teal) |
| Background | #FAF7F2 (Paper) | #0D2B2B (Storm Deep) |
| Card/Surface | #FFFFFF | #1A4A4A (Storm Surface) |
| Accent/Destructive | #E05C3A (Coral) | #E05C3A (Coral) |
| Text Primary | #1C1917 (Ink) | #F0EDE6 (Moonlight) |
| Text Secondary | #3D3B38 (Ink Soft) | rgba(240,237,230,0.7) |
| Status Safe | Teal | Teal |
| Status Alert | Coral | Coral |
| Status Caution | Amber | Amber |
| Status Neutral | Gray | Gray |

### Typography (Google Fonts package)
- Headlines: DM Serif Display
- Body: DM Sans
- Mono: DM Mono

### Shared Widgets
```
lib/widgets/
├── readyblock_theme.dart          — ThemeData for light + dark, color constants, text styles
├── status_badge.dart              — colored inline badge (safe/alert/caution)
├── stat_card.dart                 — icon + value + label column
├── section_header.dart            — uppercase, letterspaced, primary color
├── emergency_banner.dart          — coral card with warning icon
└── rally_point_card.dart          — reusable rally point display
```

### UI Patterns
- Cards: 12px border radius, subtle shadow
- Section labels: uppercase, 1.2px letter spacing, primary color
- Bottom tab bar: 56px height, teal active indicator
- App bar: switches to coral/red background during coordinator emergency states

---

## 6. Dependencies

### Existing
- `firebase_core`, `firebase_auth`, `cloud_firestore`, `provider`

### To Add
- `go_router` — declarative routing with auth redirect
- `flutter_map` + `latlong2` — OpenStreetMap-based map view
- `google_fonts` — DM Serif Display, DM Sans, DM Mono
- `shared_preferences` — theme persistence

---

## 7. Build Order (Layer-by-Layer)

1. **Layer 1 — Models:** All 6 model classes with timestamps, fromFirestore, toMap
2. **Layer 2 — Services:** All 6 services with Firestore operations and streams
3. **Layer 3 — Providers:** All 6 providers with state management
4. **Layer 4 — Theme:** Color palette, typography, shared widgets
5. **Layer 5 — Shell & Navigation:** AppShell, tab bars, GoRouter config
6. **Layer 6 — Auth Screens:** Login (update existing), sign up, reset password, onboarding
7. **Layer 7 — Resident Screens:** Dashboard, map, profile, plans, settings, I'm Alive
8. **Layer 8 — Coordinator Screens:** Dashboard, members, welfare, emergency mode, drill
9. **Layer 9 — Admin Screens:** Overview, neighborhoods
10. **Layer 10 — Polish:** Final theme pass, transitions, error states
