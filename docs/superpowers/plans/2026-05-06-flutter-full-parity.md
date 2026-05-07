# ReadyBlock Flutter — Full Parity Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter app with full feature parity to the ReadyBlock React web app, covering Resident, Coordinator, and Admin portals.

**Architecture:** Layer-by-layer build — models first, then services, providers, theme, navigation shell, and finally screens. All data flows through Provider for state management and FlutterFire for Firestore. GoRouter handles role-based navigation.

**Tech Stack:** Flutter 3.41, Dart 3.11, FlutterFire (Auth + Firestore), Provider, GoRouter, flutter_map, Google Fonts, SharedPreferences

---

## File Structure

```
lib/
├── main.dart                          (modify — MultiProvider + GoRouter)
├── firebase_options.dart              (keep — generated)
├── models/
│   ├── app_user.dart                  (modify — add fields + timestamps)
│   ├── neighborhood.dart              (create)
│   ├── household.dart                 (create)
│   ├── rally_point.dart               (create)
│   ├── emergency_event.dart           (create)
│   └── welfare_check.dart             (create)
├── services/
│   ├── auth_service.dart              (keep — already complete)
│   ├── neighborhood_service.dart      (create)
│   ├── household_service.dart         (create)
│   ├── rally_point_service.dart       (create)
│   ├── emergency_service.dart         (create)
│   └── welfare_service.dart           (create)
├── providers/
│   ├── auth_provider.dart             (keep — already complete)
│   ├── neighborhood_provider.dart     (create)
│   ├── household_provider.dart        (create)
│   ├── welfare_provider.dart          (create)
│   ├── emergency_provider.dart        (create)
│   └── theme_provider.dart            (create)
├── widgets/
│   ├── readyblock_theme.dart          (create)
│   ├── status_badge.dart              (create)
│   ├── stat_card.dart                 (create)
│   ├── section_header.dart            (create)
│   ├── emergency_banner.dart          (create)
│   └── rally_point_card.dart          (create)
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart          (modify — move from screens/)
│   │   ├── sign_up_screen.dart        (create)
│   │   ├── reset_password_screen.dart (create)
│   │   └── onboarding_screen.dart     (create)
│   ├── resident/
│   │   ├── dashboard_screen.dart      (create — replaces home_screen.dart)
│   │   ├── map_screen.dart            (create)
│   │   ├── profile_screen.dart        (create)
│   │   ├── plans_screen.dart          (create)
│   │   ├── settings_screen.dart       (create)
│   │   └── im_alive_screen.dart       (create)
│   ├── coordinator/
│   │   ├── dashboard_screen.dart      (create)
│   │   ├── members_screen.dart        (create)
│   │   ├── welfare_screen.dart        (create)
│   │   ├── emergency_mode_screen.dart (create)
│   │   └── drill_screen.dart          (create)
│   ├── admin/
│   │   ├── overview_screen.dart       (create)
│   │   └── neighborhoods_screen.dart  (create)
│   └── shell/
│       ├── app_shell.dart             (create)
│       ├── bottom_tab_bar.dart        (create)
│       └── top_nav_bar.dart           (create)
├── router.dart                        (create)
```

---

## Task 1: Add Dependencies

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Add all required packages to pubspec.yaml**

Add these dependencies to the `dependencies:` section of `pubspec.yaml`:

```yaml
  go_router: ^14.8.0
  flutter_map: ^7.0.2
  latlong2: ^0.9.1
  google_fonts: ^6.2.1
  shared_preferences: ^2.3.4
```

- [ ] **Step 2: Install dependencies**

Run: `flutter pub get`
Expected: "Got dependencies!" with no errors

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore: add go_router, flutter_map, google_fonts, shared_preferences"
```

---

## Task 2: Data Models — Extend AppUser

**Files:**
- Modify: `lib/models/app_user.dart`

- [ ] **Step 1: Rewrite AppUser with all fields and timestamps**

Replace the contents of `lib/models/app_user.dart` with:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String role;
  final String? displayName;
  final String? neighborhoodId;
  final String? cityId;
  final String? language;
  final String? darkMode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.displayName,
    this.neighborhoodId,
    this.cityId,
    this.language,
    this.darkMode,
    this.createdAt,
    this.updatedAt,
  });

  factory AppUser.fromFirestore(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: data['email'] ?? '',
      role: data['role'] ?? 'unverified',
      displayName: data['displayName'],
      neighborhoodId: data['neighborhoodId'],
      cityId: data['cityId'],
      language: data['language'],
      darkMode: data['darkMode'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'displayName': displayName,
      'neighborhoodId': neighborhoodId,
      'cityId': cityId,
      'language': language ?? 'en',
      'darkMode': darkMode ?? 'system',
      'lastLoginAt': FieldValue.serverTimestamp(),
    };
  }

  static const roleHierarchy = {
    'unverified': 0,
    'householdMember': 1,
    'householdAdmin': 2,
    'blockCaptain': 3,
    'neighborhoodCaptain': 4,
    'cityCountyCaptain': 5,
  };

  bool hasMinRole(String requiredRole) {
    final userLevel = roleHierarchy[role] ?? -1;
    final requiredLevel = roleHierarchy[requiredRole] ?? 999;
    return userLevel >= requiredLevel;
  }

  bool get isResident => hasMinRole('householdMember') && !hasMinRole('blockCaptain');
  bool get isCoordinator => hasMinRole('blockCaptain') && !hasMinRole('cityCountyCaptain');
  bool get isAdmin => hasMinRole('cityCountyCaptain');
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/models/app_user.dart`
Expected: No issues found

- [ ] **Step 3: Commit**

```bash
git add lib/models/app_user.dart
git commit -m "feat: extend AppUser with all Firestore fields and role helpers"
```

---

## Task 3: Data Models — Neighborhood

**Files:**
- Create: `lib/models/neighborhood.dart`

- [ ] **Step 1: Create Neighborhood model**

Create `lib/models/neighborhood.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rally_point.dart';

class Neighborhood {
  final String id;
  final String name;
  final String? cityId;
  final int householdCount;
  final int registeredCount;
  final double preparednessScore;
  final bool emergencyMode;
  final String? emergencyEventName;
  final DateTime? emergencyActivatedAt;
  final String? emergencyActivatedBy;
  final RallyPoint? primaryRallyPoint;
  final RallyPoint? backupRallyPoint;
  final String? captainUid;
  final double? centroidLat;
  final double? centroidLng;
  final List<Map<String, double>> boundary;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Neighborhood({
    required this.id,
    required this.name,
    this.cityId,
    this.householdCount = 0,
    this.registeredCount = 0,
    this.preparednessScore = 0,
    this.emergencyMode = false,
    this.emergencyEventName,
    this.emergencyActivatedAt,
    this.emergencyActivatedBy,
    this.primaryRallyPoint,
    this.backupRallyPoint,
    this.captainUid,
    this.centroidLat,
    this.centroidLng,
    this.boundary = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Neighborhood.fromFirestore(String id, Map<String, dynamic> data) {
    return Neighborhood(
      id: id,
      name: data['name'] ?? '',
      cityId: data['cityId'],
      householdCount: data['householdCount'] ?? 0,
      registeredCount: data['registeredCount'] ?? 0,
      preparednessScore: (data['preparednessScore'] ?? 0).toDouble(),
      emergencyMode: data['emergencyMode'] ?? false,
      emergencyEventName: data['emergencyEventName'],
      emergencyActivatedAt: (data['emergencyActivatedAt'] as Timestamp?)?.toDate(),
      emergencyActivatedBy: data['emergencyActivatedBy'],
      primaryRallyPoint: data['primaryRallyPoint'] != null
          ? RallyPoint.fromMap(data['primaryRallyPoint'])
          : null,
      backupRallyPoint: data['backupRallyPoint'] != null
          ? RallyPoint.fromMap(data['backupRallyPoint'])
          : null,
      captainUid: data['captainUid'],
      centroidLat: (data['centroidLat'] as num?)?.toDouble(),
      centroidLng: (data['centroidLng'] as num?)?.toDouble(),
      boundary: (data['boundary'] as List<dynamic>?)
              ?.map((b) => {
                    'lat': (b['lat'] as num).toDouble(),
                    'lng': (b['lng'] as num).toDouble(),
                  })
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'cityId': cityId,
      'householdCount': householdCount,
      'registeredCount': registeredCount,
      'preparednessScore': preparednessScore,
      'emergencyMode': emergencyMode,
      'emergencyEventName': emergencyEventName,
      'captainUid': captainUid,
      'centroidLat': centroidLat,
      'centroidLng': centroidLng,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/models/neighborhood.dart`
Expected: No issues found

---

## Task 4: Data Models — RallyPoint

**Files:**
- Create: `lib/models/rally_point.dart`

- [ ] **Step 1: Create RallyPoint model**

Create `lib/models/rally_point.dart`:

```dart
class RallyPoint {
  final String name;
  final String? description;
  final double lat;
  final double lng;
  final List<RallyPointSupply> supplies;

  const RallyPoint({
    required this.name,
    this.description,
    required this.lat,
    required this.lng,
    this.supplies = const [],
  });

  factory RallyPoint.fromMap(Map<String, dynamic> data) {
    return RallyPoint(
      name: data['name'] ?? '',
      description: data['description'],
      lat: (data['lat'] as num).toDouble(),
      lng: (data['lng'] as num).toDouble(),
      supplies: (data['supplies'] as List<dynamic>?)
              ?.map((s) => RallyPointSupply.fromMap(s))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'lat': lat,
      'lng': lng,
      'supplies': supplies.map((s) => s.toMap()).toList(),
    };
  }
}

class RallyPointSupply {
  final String name;
  final int quantity;

  const RallyPointSupply({required this.name, required this.quantity});

  factory RallyPointSupply.fromMap(Map<String, dynamic> data) {
    return RallyPointSupply(
      name: data['name'] ?? '',
      quantity: data['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {'name': name, 'quantity': quantity};
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/models/rally_point.dart`
Expected: No issues found

---

## Task 5: Data Models — Household

**Files:**
- Create: `lib/models/household.dart`

- [ ] **Step 1: Create Household model**

Create `lib/models/household.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Household {
  final String id;
  final String? address;
  final int memberCount;
  final int adultCount;
  final int childCount;
  final String? petType;
  final int petCount;
  final List<String> languagesSpoken;
  final String status;
  final bool profileComplete;
  final bool hasVulnerableMembers;
  final String? vulnerableDetails;
  final String? evacuationStatus;
  final String? needType;
  final double? lat;
  final double? lng;
  final String? neighborhoodId;
  final String? cityId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Household({
    required this.id,
    this.address,
    this.memberCount = 0,
    this.adultCount = 0,
    this.childCount = 0,
    this.petType,
    this.petCount = 0,
    this.languagesSpoken = const [],
    this.status = 'active',
    this.profileComplete = false,
    this.hasVulnerableMembers = false,
    this.vulnerableDetails,
    this.evacuationStatus,
    this.needType,
    this.lat,
    this.lng,
    this.neighborhoodId,
    this.cityId,
    this.createdAt,
    this.updatedAt,
  });

  factory Household.fromFirestore(String id, Map<String, dynamic> data) {
    return Household(
      id: id,
      address: data['address'],
      memberCount: data['memberCount'] ?? 0,
      adultCount: data['adultCount'] ?? 0,
      childCount: data['childCount'] ?? 0,
      petType: data['petType'],
      petCount: data['petCount'] ?? 0,
      languagesSpoken: List<String>.from(data['languagesSpoken'] ?? []),
      status: data['status'] ?? 'active',
      profileComplete: data['profileComplete'] ?? false,
      hasVulnerableMembers: data['hasVulnerableMembers'] ?? false,
      vulnerableDetails: data['vulnerableDetails'],
      evacuationStatus: data['evacuationStatus'],
      needType: data['needType'],
      lat: (data['lat'] as num?)?.toDouble(),
      lng: (data['lng'] as num?)?.toDouble(),
      neighborhoodId: data['neighborhoodId'],
      cityId: data['cityId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['lastModified'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'address': address,
      'memberCount': memberCount,
      'adultCount': adultCount,
      'childCount': childCount,
      'petType': petType,
      'petCount': petCount,
      'languagesSpoken': languagesSpoken,
      'status': status,
      'profileComplete': profileComplete,
      'hasVulnerableMembers': hasVulnerableMembers,
      'vulnerableDetails': vulnerableDetails,
      'evacuationStatus': evacuationStatus,
      'needType': needType,
      'lat': lat,
      'lng': lng,
      'neighborhoodId': neighborhoodId,
      'cityId': cityId,
      'lastModified': FieldValue.serverTimestamp(),
    };
  }
}

class EmergencyContact {
  final String? id;
  final String name;
  final String phone;
  final String? email;
  final String? relationship;
  final bool isImAliveContact;

  const EmergencyContact({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    this.relationship,
    this.isImAliveContact = false,
  });

  factory EmergencyContact.fromFirestore(String id, Map<String, dynamic> data) {
    return EmergencyContact(
      id: id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'],
      relationship: data['relationship'],
      isImAliveContact: data['isImAliveContact'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'relationship': relationship,
      'isImAliveContact': isImAliveContact,
    };
  }
}

class HouseholdResource {
  final String? id;
  final String type;
  final String name;
  final int quantity;
  final String condition;
  final bool shareable;
  final String? location;
  final String? householdId;
  final String? neighborhoodId;
  final DateTime? createdAt;

  const HouseholdResource({
    this.id,
    required this.type,
    required this.name,
    this.quantity = 1,
    this.condition = 'good',
    this.shareable = false,
    this.location,
    this.householdId,
    this.neighborhoodId,
    this.createdAt,
  });

  factory HouseholdResource.fromFirestore(String id, Map<String, dynamic> data) {
    return HouseholdResource(
      id: id,
      type: data['type'] ?? '',
      name: data['name'] ?? '',
      quantity: data['quantity'] ?? 1,
      condition: data['condition'] ?? 'good',
      shareable: data['shareable'] ?? false,
      location: data['location'],
      householdId: data['householdId'],
      neighborhoodId: data['neighborhoodId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'name': name,
      'quantity': quantity,
      'condition': condition,
      'shareable': shareable,
      'location': location,
      'householdId': householdId,
      'neighborhoodId': neighborhoodId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

class HouseholdSkill {
  final String? id;
  final String category;
  final String level;
  final String? uid;
  final String? householdId;
  final String? neighborhoodId;
  final DateTime? createdAt;

  const HouseholdSkill({
    this.id,
    required this.category,
    this.level = 'basic',
    this.uid,
    this.householdId,
    this.neighborhoodId,
    this.createdAt,
  });

  factory HouseholdSkill.fromFirestore(String id, Map<String, dynamic> data) {
    return HouseholdSkill(
      id: id,
      category: data['category'] ?? '',
      level: data['level'] ?? 'basic',
      uid: data['uid'],
      householdId: data['householdId'],
      neighborhoodId: data['neighborhoodId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'level': level,
      'uid': uid,
      'householdId': householdId,
      'neighborhoodId': neighborhoodId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/models/household.dart`
Expected: No issues found

---

## Task 6: Data Models — EmergencyEvent and Drill

**Files:**
- Create: `lib/models/emergency_event.dart`

- [ ] **Step 1: Create EmergencyEvent model**

Create `lib/models/emergency_event.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Drill {
  final String id;
  final String neighborhoodId;
  final String name;
  final String startedBy;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final double participationRate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Drill({
    required this.id,
    required this.neighborhoodId,
    required this.name,
    required this.startedBy,
    this.startedAt,
    this.endedAt,
    this.participationRate = 0,
    this.createdAt,
    this.updatedAt,
  });

  bool get isActive => endedAt == null;

  factory Drill.fromFirestore(String id, Map<String, dynamic> data) {
    return Drill(
      id: id,
      neighborhoodId: data['neighborhoodId'] ?? '',
      name: data['name'] ?? '',
      startedBy: data['startedBy'] ?? '',
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      endedAt: (data['endedAt'] as Timestamp?)?.toDate(),
      participationRate: (data['participationRate'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'neighborhoodId': neighborhoodId,
      'name': name,
      'startedBy': startedBy,
      'startedAt': FieldValue.serverTimestamp(),
      'endedAt': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
      'participationRate': participationRate,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/models/emergency_event.dart`
Expected: No issues found

---

## Task 7: Data Models — WelfareCheck (alias for household evacuation status)

**Files:**
- Create: `lib/models/welfare_check.dart`

- [ ] **Step 1: Create WelfareCheck model**

Welfare checks are derived from household `evacuationStatus` field. This model provides a view for the coordinator triage screen.

Create `lib/models/welfare_check.dart`:

```dart
class WelfareCheck {
  final String householdId;
  final String? address;
  final String status; // safe, needHelp, needCheckIn, noStatus
  final bool hasVulnerableMembers;
  final String? vulnerableDetails;
  final String? needType;
  final DateTime? updatedAt;

  const WelfareCheck({
    required this.householdId,
    this.address,
    this.status = 'noStatus',
    this.hasVulnerableMembers = false,
    this.vulnerableDetails,
    this.needType,
    this.updatedAt,
  });

  int get priority {
    switch (status) {
      case 'needHelp':
        return 0;
      case 'needCheckIn':
        return 1;
      case 'noStatus':
        return 2;
      case 'safe':
        return 3;
      default:
        return 4;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'needHelp':
        return 'Needs Help';
      case 'needCheckIn':
        return 'Needs Check-In';
      case 'noStatus':
        return 'No Status';
      case 'safe':
        return 'Safe';
      default:
        return 'Unknown';
    }
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/models/welfare_check.dart`
Expected: No issues found

- [ ] **Step 3: Commit all models**

```bash
git add lib/models/
git commit -m "feat: add all data models with Firestore serialization and timestamps"
```

---

## Task 8: Services — NeighborhoodService

**Files:**
- Create: `lib/services/neighborhood_service.dart`

- [ ] **Step 1: Create NeighborhoodService**

Create `lib/services/neighborhood_service.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/neighborhood.dart';

class NeighborhoodService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<Neighborhood?> stream(String neighborhoodId) {
    return _db.collection('neighborhoods').doc(neighborhoodId).snapshots().map(
      (doc) => doc.exists
          ? Neighborhood.fromFirestore(doc.id, doc.data()!)
          : null,
    );
  }

  Future<Neighborhood?> get(String neighborhoodId) async {
    final doc = await _db.collection('neighborhoods').doc(neighborhoodId).get();
    if (!doc.exists) return null;
    return Neighborhood.fromFirestore(doc.id, doc.data()!);
  }

  Stream<List<Neighborhood>> listByCity(String cityId) {
    return _db
        .collection('neighborhoods')
        .where('cityId', isEqualTo: cityId)
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Neighborhood.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Stream<List<Neighborhood>> listAll() {
    return _db
        .collection('neighborhoods')
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Neighborhood.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<({bool success, String? error})> updateEmergencyMode({
    required String neighborhoodId,
    required bool emergencyMode,
    String? eventName,
    String? activatedBy,
  }) async {
    try {
      await _db.collection('neighborhoods').doc(neighborhoodId).update({
        'emergencyMode': emergencyMode,
        'emergencyEventName': emergencyMode ? eventName : null,
        'emergencyActivatedAt':
            emergencyMode ? FieldValue.serverTimestamp() : null,
        'emergencyActivatedBy': emergencyMode ? activatedBy : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to update emergency mode');
    }
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/services/neighborhood_service.dart`
Expected: No issues found

---

## Task 9: Services — HouseholdService

**Files:**
- Create: `lib/services/household_service.dart`

- [ ] **Step 1: Create HouseholdService**

Create `lib/services/household_service.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/household.dart';

class HouseholdService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<Household?> stream(String householdId) {
    return _db.collection('households').doc(householdId).snapshots().map(
      (doc) =>
          doc.exists ? Household.fromFirestore(doc.id, doc.data()!) : null,
    );
  }

  Stream<List<Household>> streamByNeighborhood(String neighborhoodId) {
    return _db
        .collection('households')
        .where('neighborhoodId', isEqualTo: neighborhoodId)
        .orderBy('address')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Household.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<({bool success, String? error})> update(
      String householdId, Map<String, dynamic> data) async {
    try {
      data['lastModified'] = FieldValue.serverTimestamp();
      await _db.collection('households').doc(householdId).update(data);
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to update household');
    }
  }

  Future<({bool success, String? error})> updateEvacuationStatus(
      String householdId, String status) async {
    return update(householdId, {'evacuationStatus': status});
  }

  // Emergency contacts (subcollection)
  Stream<List<EmergencyContact>> streamContacts(String householdId) {
    return _db
        .collection('households')
        .doc(householdId)
        .collection('contacts')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => EmergencyContact.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<({bool success, String? error})> addContact(
      String householdId, EmergencyContact contact) async {
    try {
      await _db
          .collection('households')
          .doc(householdId)
          .collection('contacts')
          .add({...contact.toMap(), 'householdId': householdId});
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to add contact');
    }
  }

  Future<({bool success, String? error})> deleteContact(
      String householdId, String contactId) async {
    try {
      await _db
          .collection('households')
          .doc(householdId)
          .collection('contacts')
          .doc(contactId)
          .delete();
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to delete contact');
    }
  }

  // Resources (top-level collection)
  Stream<List<HouseholdResource>> streamResources(String householdId) {
    return _db
        .collection('resources')
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => HouseholdResource.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<({bool success, String? error})> addResource(
      HouseholdResource resource) async {
    try {
      await _db.collection('resources').add(resource.toMap());
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to add resource');
    }
  }

  Future<({bool success, String? error})> deleteResource(
      String resourceId) async {
    try {
      await _db.collection('resources').doc(resourceId).delete();
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to delete resource');
    }
  }

  // Skills (top-level collection)
  Stream<List<HouseholdSkill>> streamSkills(String householdId) {
    return _db
        .collection('skills')
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => HouseholdSkill.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<({bool success, String? error})> addSkill(
      HouseholdSkill skill) async {
    try {
      await _db.collection('skills').add(skill.toMap());
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to add skill');
    }
  }

  Future<({bool success, String? error})> deleteSkill(
      String skillId) async {
    try {
      await _db.collection('skills').doc(skillId).delete();
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to delete skill');
    }
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/services/household_service.dart`
Expected: No issues found

---

## Task 10: Services — EmergencyService and WelfareService

**Files:**
- Create: `lib/services/emergency_service.dart`
- Create: `lib/services/welfare_service.dart`

- [ ] **Step 1: Create EmergencyService**

Create `lib/services/emergency_service.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/emergency_event.dart';

class EmergencyService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<Drill?> streamActiveDrill(String neighborhoodId) {
    return _db
        .collection('drills')
        .where('neighborhoodId', isEqualTo: neighborhoodId)
        .where('endedAt', isNull: true)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty
            ? null
            : Drill.fromFirestore(snap.docs.first.id, snap.docs.first.data()));
  }

  Future<({bool success, String? error})> startDrill({
    required String neighborhoodId,
    required String name,
    required String startedBy,
  }) async {
    try {
      await _db.collection('drills').add({
        'neighborhoodId': neighborhoodId,
        'name': name,
        'startedBy': startedBy,
        'startedAt': FieldValue.serverTimestamp(),
        'endedAt': null,
        'participationRate': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to start drill');
    }
  }

  Future<({bool success, String? error})> endDrill(String drillId) async {
    try {
      await _db.collection('drills').doc(drillId).update({
        'endedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to end drill');
    }
  }
}
```

- [ ] **Step 2: Create WelfareService**

Create `lib/services/welfare_service.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/household.dart';
import '../models/welfare_check.dart';

class WelfareService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<WelfareCheck>> streamByNeighborhood(String neighborhoodId) {
    return _db
        .collection('households')
        .where('neighborhoodId', isEqualTo: neighborhoodId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              final data = doc.data();
              return WelfareCheck(
                householdId: doc.id,
                address: data['address'],
                status: data['evacuationStatus'] ?? 'noStatus',
                hasVulnerableMembers: data['hasVulnerableMembers'] ?? false,
                vulnerableDetails: data['vulnerableDetails'],
                needType: data['needType'],
                updatedAt:
                    (data['vulnerableFlagUpdatedAt'] as Timestamp?)?.toDate(),
              );
            }).toList()
              ..sort((a, b) => a.priority.compareTo(b.priority)));
  }

  Future<({bool success, String? error})> updateStatus(
      String householdId, String status) async {
    try {
      await _db.collection('households').doc(householdId).update({
        'evacuationStatus': status,
        'lastModified': FieldValue.serverTimestamp(),
      });
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to update welfare status');
    }
  }

  Future<({bool success, String? error})> batchReset(
      String neighborhoodId) async {
    try {
      final snap = await _db
          .collection('households')
          .where('neighborhoodId', isEqualTo: neighborhoodId)
          .get();
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {
          'evacuationStatus': 'noStatus',
          'lastModified': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: 'Failed to reset welfare statuses');
    }
  }
}
```

- [ ] **Step 3: Verify compilation**

Run: `flutter analyze lib/services/`
Expected: No issues found

- [ ] **Step 4: Commit all services**

```bash
git add lib/services/
git commit -m "feat: add neighborhood, household, emergency, and welfare services"
```

---

## Task 11: Providers — NeighborhoodProvider

**Files:**
- Create: `lib/providers/neighborhood_provider.dart`

- [ ] **Step 1: Create NeighborhoodProvider**

Create `lib/providers/neighborhood_provider.dart`:

```dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/neighborhood.dart';
import '../services/neighborhood_service.dart';

class NeighborhoodProvider extends ChangeNotifier {
  final NeighborhoodService _service = NeighborhoodService();

  Neighborhood? _current;
  List<Neighborhood> _allNeighborhoods = [];
  StreamSubscription? _sub;
  StreamSubscription? _allSub;

  Neighborhood? get current => _current;
  List<Neighborhood> get allNeighborhoods => _allNeighborhoods;

  void loadNeighborhood(String neighborhoodId) {
    _sub?.cancel();
    _sub = _service.stream(neighborhoodId).listen((n) {
      _current = n;
      notifyListeners();
    });
  }

  void loadAll() {
    _allSub?.cancel();
    _allSub = _service.listAll().listen((list) {
      _allNeighborhoods = list;
      notifyListeners();
    });
  }

  Future<({bool success, String? error})> toggleEmergency({
    required bool activate,
    String? eventName,
    String? activatedBy,
  }) async {
    if (_current == null) return (success: false, error: 'No neighborhood');
    return _service.updateEmergencyMode(
      neighborhoodId: _current!.id,
      emergencyMode: activate,
      eventName: eventName,
      activatedBy: activatedBy,
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    _allSub?.cancel();
    super.dispose();
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/providers/neighborhood_provider.dart`
Expected: No issues found

---

## Task 12: Providers — HouseholdProvider, WelfareProvider, EmergencyProvider, ThemeProvider

**Files:**
- Create: `lib/providers/household_provider.dart`
- Create: `lib/providers/welfare_provider.dart`
- Create: `lib/providers/emergency_provider.dart`
- Create: `lib/providers/theme_provider.dart`

- [ ] **Step 1: Create HouseholdProvider**

Create `lib/providers/household_provider.dart`:

```dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/household.dart';
import '../services/household_service.dart';

class HouseholdProvider extends ChangeNotifier {
  final HouseholdService _service = HouseholdService();

  Household? _current;
  List<Household> _neighborhoodHouseholds = [];
  List<EmergencyContact> _contacts = [];
  List<HouseholdResource> _resources = [];
  List<HouseholdSkill> _skills = [];
  StreamSubscription? _householdSub;
  StreamSubscription? _listSub;
  StreamSubscription? _contactsSub;
  StreamSubscription? _resourcesSub;
  StreamSubscription? _skillsSub;

  Household? get current => _current;
  List<Household> get neighborhoodHouseholds => _neighborhoodHouseholds;
  List<EmergencyContact> get contacts => _contacts;
  List<HouseholdResource> get resources => _resources;
  List<HouseholdSkill> get skills => _skills;

  void loadHousehold(String householdId) {
    _householdSub?.cancel();
    _householdSub = _service.stream(householdId).listen((h) {
      _current = h;
      notifyListeners();
    });
    _contactsSub?.cancel();
    _contactsSub = _service.streamContacts(householdId).listen((c) {
      _contacts = c;
      notifyListeners();
    });
    _resourcesSub?.cancel();
    _resourcesSub = _service.streamResources(householdId).listen((r) {
      _resources = r;
      notifyListeners();
    });
    _skillsSub?.cancel();
    _skillsSub = _service.streamSkills(householdId).listen((s) {
      _skills = s;
      notifyListeners();
    });
  }

  void loadNeighborhoodHouseholds(String neighborhoodId) {
    _listSub?.cancel();
    _listSub = _service.streamByNeighborhood(neighborhoodId).listen((list) {
      _neighborhoodHouseholds = list;
      notifyListeners();
    });
  }

  Future<({bool success, String? error})> addContact(
      String householdId, EmergencyContact contact) {
    return _service.addContact(householdId, contact);
  }

  Future<({bool success, String? error})> deleteContact(
      String householdId, String contactId) {
    return _service.deleteContact(householdId, contactId);
  }

  Future<({bool success, String? error})> addResource(
      HouseholdResource resource) {
    return _service.addResource(resource);
  }

  Future<({bool success, String? error})> deleteResource(String resourceId) {
    return _service.deleteResource(resourceId);
  }

  Future<({bool success, String? error})> addSkill(HouseholdSkill skill) {
    return _service.addSkill(skill);
  }

  Future<({bool success, String? error})> deleteSkill(String skillId) {
    return _service.deleteSkill(skillId);
  }

  @override
  void dispose() {
    _householdSub?.cancel();
    _listSub?.cancel();
    _contactsSub?.cancel();
    _resourcesSub?.cancel();
    _skillsSub?.cancel();
    super.dispose();
  }
}
```

- [ ] **Step 2: Create WelfareProvider**

Create `lib/providers/welfare_provider.dart`:

```dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/welfare_check.dart';
import '../services/welfare_service.dart';

class WelfareProvider extends ChangeNotifier {
  final WelfareService _service = WelfareService();

  List<WelfareCheck> _checks = [];
  StreamSubscription? _sub;

  List<WelfareCheck> get checks => _checks;
  List<WelfareCheck> get needHelp =>
      _checks.where((c) => c.status == 'needHelp').toList();
  List<WelfareCheck> get needCheckIn =>
      _checks.where((c) => c.status == 'needCheckIn').toList();
  List<WelfareCheck> get noStatus =>
      _checks.where((c) => c.status == 'noStatus').toList();
  List<WelfareCheck> get safe =>
      _checks.where((c) => c.status == 'safe').toList();

  void load(String neighborhoodId) {
    _sub?.cancel();
    _sub = _service.streamByNeighborhood(neighborhoodId).listen((list) {
      _checks = list;
      notifyListeners();
    });
  }

  Future<({bool success, String? error})> updateStatus(
      String householdId, String status) {
    return _service.updateStatus(householdId, status);
  }

  Future<({bool success, String? error})> resetAll(String neighborhoodId) {
    return _service.batchReset(neighborhoodId);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
```

- [ ] **Step 3: Create EmergencyProvider**

Create `lib/providers/emergency_provider.dart`:

```dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/emergency_event.dart';
import '../services/emergency_service.dart';

class EmergencyProvider extends ChangeNotifier {
  final EmergencyService _service = EmergencyService();

  Drill? _activeDrill;
  StreamSubscription? _sub;

  Drill? get activeDrill => _activeDrill;
  bool get isDrillActive => _activeDrill != null;

  void load(String neighborhoodId) {
    _sub?.cancel();
    _sub = _service.streamActiveDrill(neighborhoodId).listen((drill) {
      _activeDrill = drill;
      notifyListeners();
    });
  }

  Future<({bool success, String? error})> startDrill({
    required String neighborhoodId,
    required String name,
    required String startedBy,
  }) {
    return _service.startDrill(
      neighborhoodId: neighborhoodId,
      name: name,
      startedBy: startedBy,
    );
  }

  Future<({bool success, String? error})> endDrill() {
    if (_activeDrill == null) return Future.value((success: false, error: 'No active drill'));
    return _service.endDrill(_activeDrill!.id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
```

- [ ] **Step 4: Create ThemeProvider**

Create `lib/providers/theme_provider.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString('themeMode') ?? 'system';
    _themeMode = _fromString(mode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', _toString(mode));
  }

  ThemeMode _fromString(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _toString(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
```

- [ ] **Step 5: Verify compilation**

Run: `flutter analyze lib/providers/`
Expected: No issues found

- [ ] **Step 6: Commit all providers**

```bash
git add lib/providers/
git commit -m "feat: add neighborhood, household, welfare, emergency, and theme providers"
```

---

## Task 13: Theme — ReadyBlock Color Palette and Typography

**Files:**
- Create: `lib/widgets/readyblock_theme.dart`

- [ ] **Step 1: Create the theme file**

Create `lib/widgets/readyblock_theme.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReadyBlockColors {
  // Light mode
  static const blockTeal = Color(0xFF1D5C5C);
  static const paper = Color(0xFFFAF7F2);
  static const ink = Color(0xFF1C1917);
  static const inkSoft = Color(0xFF3D3B38);
  static const coral = Color(0xFFE05C3A);
  static const hearthstone = Color(0xFFF5F0E8);
  static const morningMist = Color(0xFFE6F3F0);

  // Dark mode
  static const signalTeal = Color(0xFF4DB8A0);
  static const stormDeep = Color(0xFF0D2B2B);
  static const stormSurface = Color(0xFF1A4A4A);
  static const moonlight = Color(0xFFF0EDE6);

  // Status
  static const statusSafe = Color(0xFF2D9B83);
  static const statusAlert = Color(0xFFE05C3A);
  static const statusCaution = Color(0xFFF59E0B);
  static const statusNeutral = Color(0xFF6B7280);

  // Teal palette
  static const teal50 = Color(0xFFE6F3F0);
  static const teal100 = Color(0xFFCCE7E1);
  static const teal200 = Color(0xFF99CFC3);
  static const teal300 = Color(0xFF66B7A5);
  static const teal400 = Color(0xFF339F87);
  static const teal500 = Color(0xFF2D9B83);
  static const teal600 = Color(0xFF1D5C5C);
  static const teal700 = Color(0xFF174A4A);
  static const teal800 = Color(0xFF113838);
  static const teal900 = Color(0xFF0D2B2B);

  // Amber palette
  static const amber400 = Color(0xFFFBBF24);
  static const amber500 = Color(0xFFF59E0B);
}

class ReadyBlockTheme {
  static ThemeData light() {
    final textTheme = GoogleFonts.dmSansTextTheme(ThemeData.light().textTheme);
    final displayFont = GoogleFonts.dmSerifDisplay;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: ReadyBlockColors.paper,
      colorScheme: const ColorScheme.light(
        primary: ReadyBlockColors.blockTeal,
        onPrimary: Colors.white,
        secondary: ReadyBlockColors.morningMist,
        onSecondary: ReadyBlockColors.blockTeal,
        surface: Colors.white,
        onSurface: ReadyBlockColors.ink,
        error: ReadyBlockColors.coral,
        onError: Colors.white,
      ),
      textTheme: textTheme.copyWith(
        headlineLarge: displayFont(
          fontSize: 32,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.ink,
        ),
        headlineMedium: displayFont(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.ink,
        ),
        headlineSmall: displayFont(
          fontSize: 24,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.ink,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ReadyBlockColors.blockTeal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 56,
        indicatorColor: ReadyBlockColors.morningMist,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ReadyBlockColors.blockTeal,
            );
          }
          return GoogleFonts.dmSans(
            fontSize: 12,
            color: ReadyBlockColors.inkSoft,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ReadyBlockColors.blockTeal,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final textTheme = GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme);
    final displayFont = GoogleFonts.dmSerifDisplay;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ReadyBlockColors.stormDeep,
      colorScheme: const ColorScheme.dark(
        primary: ReadyBlockColors.signalTeal,
        onPrimary: ReadyBlockColors.stormDeep,
        secondary: ReadyBlockColors.teal800,
        onSecondary: ReadyBlockColors.signalTeal,
        surface: ReadyBlockColors.stormSurface,
        onSurface: ReadyBlockColors.moonlight,
        error: ReadyBlockColors.coral,
        onError: Colors.white,
      ),
      textTheme: textTheme.copyWith(
        headlineLarge: displayFont(
          fontSize: 32,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.moonlight,
        ),
        headlineMedium: displayFont(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.moonlight,
        ),
        headlineSmall: displayFont(
          fontSize: 24,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.moonlight,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: ReadyBlockColors.stormSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ReadyBlockColors.stormSurface,
        foregroundColor: ReadyBlockColors.moonlight,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 56,
        backgroundColor: ReadyBlockColors.stormSurface,
        indicatorColor: ReadyBlockColors.teal800,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ReadyBlockColors.signalTeal,
            );
          }
          return GoogleFonts.dmSans(
            fontSize: 12,
            color: ReadyBlockColors.moonlight.withValues(alpha: 0.7),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: ReadyBlockColors.stormSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ReadyBlockColors.signalTeal,
          foregroundColor: ReadyBlockColors.stormDeep,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Verify compilation**

Run: `flutter analyze lib/widgets/readyblock_theme.dart`
Expected: No issues found

---

## Task 14: Theme — Shared Widgets

**Files:**
- Create: `lib/widgets/status_badge.dart`
- Create: `lib/widgets/stat_card.dart`
- Create: `lib/widgets/section_header.dart`
- Create: `lib/widgets/emergency_banner.dart`
- Create: `lib/widgets/rally_point_card.dart`

- [ ] **Step 1: Create StatusBadge**

Create `lib/widgets/status_badge.dart`:

```dart
import 'package:flutter/material.dart';
import 'readyblock_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final String type; // safe, alert, caution, neutral

  const StatusBadge({super.key, required this.label, this.type = 'neutral'});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (type) {
      'safe' => (ReadyBlockColors.teal100, ReadyBlockColors.blockTeal),
      'alert' => (const Color(0xFFFEE2E2), ReadyBlockColors.coral),
      'caution' => (const Color(0xFFFEF3C7), ReadyBlockColors.amber500),
      _ => (const Color(0xFFF3F4F6), ReadyBlockColors.statusNeutral),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
```

- [ ] **Step 2: Create StatCard**

Create `lib/widgets/stat_card.dart`:

```dart
import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor ?? Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
```

- [ ] **Step 3: Create SectionHeader**

Create `lib/widgets/section_header.dart`:

```dart
import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
    );
  }
}
```

- [ ] **Step 4: Create EmergencyBanner**

Create `lib/widgets/emergency_banner.dart`:

```dart
import 'package:flutter/material.dart';
import 'readyblock_theme.dart';

class EmergencyBanner extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const EmergencyBanner({
    super.key,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: ReadyBlockColors.coral,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Create RallyPointCard**

Create `lib/widgets/rally_point_card.dart`:

```dart
import 'package:flutter/material.dart';
import '../models/rally_point.dart';
import 'section_header.dart';

class RallyPointCard extends StatelessWidget {
  final RallyPoint rallyPoint;
  final bool showSupplies;

  const RallyPointCard({
    super.key,
    required this.rallyPoint,
    this.showSupplies = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Primary Rally Point'),
            const SizedBox(height: 8),
            Text(
              rallyPoint.name,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (rallyPoint.description != null) ...[
              const SizedBox(height: 4),
              Text(rallyPoint.description!,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (showSupplies && rallyPoint.supplies.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: rallyPoint.supplies
                    .map((s) => Chip(
                          label: Text('${s.name}: ${s.quantity}',
                              style: const TextStyle(fontSize: 12)),
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 6: Verify compilation**

Run: `flutter analyze lib/widgets/`
Expected: No issues found

- [ ] **Step 7: Commit theme and widgets**

```bash
git add lib/widgets/
git commit -m "feat: add ReadyBlock theme, color palette, and shared widgets"
```

---

## Task 15: Shell & Navigation — AppShell and Tab Bars

**Files:**
- Create: `lib/screens/shell/app_shell.dart`
- Create: `lib/screens/shell/bottom_tab_bar.dart`
- Create: `lib/screens/shell/top_nav_bar.dart`

- [ ] **Step 1: Create BottomTabBar**

Create `lib/screens/shell/bottom_tab_bar.dart`:

```dart
import 'package:flutter/material.dart';

class BottomTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<BottomTabItem> items;

  const BottomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: items
          .map((item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon ?? item.icon),
                label: item.label,
              ))
          .toList(),
    );
  }
}

class BottomTabItem {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  const BottomTabItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
}
```

- [ ] **Step 2: Create TopNavBar**

Create `lib/screens/shell/top_nav_bar.dart`:

```dart
import 'package:flutter/material.dart';

class TopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<String> labels;
  final VoidCallback? onSignOut;

  const TopNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.labels,
    this.onSignOut,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('ReadyBlock Admin'),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Row(
          children: [
            for (int i = 0; i < labels.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: i == currentIndex
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: i == currentIndex
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                        fontWeight: i == currentIndex
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (onSignOut != null)
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onSignOut,
          ),
      ],
    );
  }
}
```

- [ ] **Step 3: Create AppShell**

Create `lib/screens/shell/app_shell.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/household_provider.dart';
import '../../providers/welfare_provider.dart';
import '../../providers/emergency_provider.dart';
import '../../widgets/emergency_banner.dart';
import 'bottom_tab_bar.dart';
import 'top_nav_bar.dart';

// Resident tabs
import '../resident/dashboard_screen.dart';
import '../resident/map_screen.dart';
import '../resident/profile_screen.dart';
import '../resident/plans_screen.dart';
import '../resident/settings_screen.dart';

// Coordinator tabs
import '../coordinator/dashboard_screen.dart' as coord;
import '../coordinator/members_screen.dart';
import '../coordinator/welfare_screen.dart';
import '../coordinator/emergency_mode_screen.dart';
import '../coordinator/drill_screen.dart';

// Admin tabs
import '../admin/overview_screen.dart';
import '../admin/neighborhoods_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _initProviders();
  }

  void _initProviders() {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    if (user.neighborhoodId != null) {
      context.read<NeighborhoodProvider>().loadNeighborhood(user.neighborhoodId!);
      context.read<HouseholdProvider>().loadHousehold(user.uid);
      context.read<WelfareProvider>().load(user.neighborhoodId!);
      context.read<EmergencyProvider>().load(user.neighborhoodId!);
      if (user.isCoordinator) {
        context.read<HouseholdProvider>().loadNeighborhoodHouseholds(user.neighborhoodId!);
      }
    }
    if (user.isAdmin) {
      context.read<NeighborhoodProvider>().loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) return const SizedBox.shrink();

    if (user.isAdmin) return _buildAdmin(user);
    if (user.isCoordinator) return _buildCoordinator(user);
    return _buildResident(user);
  }

  Widget _buildResident(dynamic user) {
    final screens = const [
      ResidentDashboardScreen(),
      MapScreen(),
      ProfileScreen(),
      PlansScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomTabBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomTabItem(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
          BottomTabItem(icon: Icons.map_outlined, selectedIcon: Icons.map, label: 'Map'),
          BottomTabItem(icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Profile'),
          BottomTabItem(icon: Icons.description_outlined, selectedIcon: Icons.description, label: 'Plans'),
          BottomTabItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildCoordinator(dynamic user) {
    final screens = const [
      ResidentDashboardScreen(),
      MapScreen(),
      coord.CoordinatorDashboardScreen(),
      MembersScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomTabBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomTabItem(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
          BottomTabItem(icon: Icons.map_outlined, selectedIcon: Icons.map, label: 'Map'),
          BottomTabItem(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, label: 'Dashboard'),
          BottomTabItem(icon: Icons.people_outline, selectedIcon: Icons.people, label: 'Members'),
          BottomTabItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildAdmin(dynamic user) {
    final screens = const [
      AdminOverviewScreen(),
      AdminNeighborhoodsScreen(),
    ];

    return Scaffold(
      appBar: TopNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        labels: const ['Overview', 'Neighborhoods'],
        onSignOut: () => context.read<AuthProvider>().signOut(),
      ),
      body: IndexedStack(
        index: _currentIndex.clamp(0, screens.length - 1),
        children: screens,
      ),
    );
  }
}
```

- [ ] **Step 4: Verify compilation**

These files will have import errors until screen files exist. That's expected — we'll create placeholder screens next.

- [ ] **Step 5: Commit shell**

```bash
git add lib/screens/shell/
git commit -m "feat: add AppShell with role-based navigation and tab bars"
```

---

## Task 16: Placeholder Screens — Create all screen files

**Files:**
- Create all screen files listed in the file structure

- [ ] **Step 1: Create all resident screen placeholders**

Create each file with a minimal `StatelessWidget` that shows the screen name. Example for each:

`lib/screens/resident/dashboard_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/household_provider.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/emergency_banner.dart';
import '../../widgets/rally_point_card.dart';

class ResidentDashboardScreen extends StatelessWidget {
  const ResidentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ReadyBlock'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.signOut()),
        ],
      ),
      body: neighborhood == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Hi, ${user?.displayName ?? user?.email ?? ""}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 16, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 4),
                    Text(neighborhood.name,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.primary)),
                  ],
                ),
                const SizedBox(height: 24),
                if (neighborhood.emergencyMode)
                  EmergencyBanner(
                    title: 'Active Event',
                    subtitle: neighborhood.emergencyEventName,
                  ),
                if (neighborhood.emergencyMode) const SizedBox(height: 16),
                if (neighborhood.primaryRallyPoint != null)
                  RallyPointCard(rallyPoint: neighborhood.primaryRallyPoint!),
                if (neighborhood.primaryRallyPoint != null)
                  const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(title: 'Neighborhood Stats'),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            StatCard(
                              icon: Icons.home,
                              label: 'Households',
                              value: '${neighborhood.householdCount}',
                            ),
                            StatCard(
                              icon: Icons.verified_user,
                              label: 'Readiness',
                              value: '${neighborhood.preparednessScore.round()}%',
                            ),
                            StatCard(
                              icon: Icons.people,
                              label: 'Registered',
                              value: '${neighborhood.registeredCount}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
```

`lib/screens/resident/map_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/household_provider.dart';
import '../../widgets/readyblock_theme.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final households = context.watch<HouseholdProvider>().neighborhoodHouseholds;

    final center = LatLng(
      neighborhood?.centroidLat ?? 35.5951,
      neighborhood?.centroidLng ?? -82.5515,
    );

    return Scaffold(
      appBar: AppBar(title: Text(neighborhood?.name ?? 'Map')),
      body: FlutterMap(
        options: MapOptions(initialCenter: center, initialZoom: 15),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.readyblock.app',
          ),
          MarkerLayer(
            markers: [
              if (neighborhood?.primaryRallyPoint != null)
                Marker(
                  point: LatLng(
                    neighborhood!.primaryRallyPoint!.lat,
                    neighborhood.primaryRallyPoint!.lng,
                  ),
                  child: const Icon(Icons.warning_amber,
                      color: ReadyBlockColors.coral, size: 32),
                ),
              ...households
                  .where((h) => h.lat != null && h.lng != null)
                  .map((h) => Marker(
                        point: LatLng(h.lat!, h.lng!),
                        child: const Icon(Icons.home,
                            color: ReadyBlockColors.signalTeal, size: 20),
                      )),
            ],
          ),
        ],
      ),
    );
  }
}
```

`lib/screens/resident/profile_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/household_provider.dart';
import '../../widgets/section_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final household = context.watch<HouseholdProvider>().current;
    final contacts = context.watch<HouseholdProvider>().contacts;
    final resources = context.watch<HouseholdProvider>().resources;
    final skills = context.watch<HouseholdProvider>().skills;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Household'),
                  const SizedBox(height: 8),
                  Text(household?.address ?? 'No address set',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('${household?.memberCount ?? 0} members  |  '
                      '${household?.adultCount ?? 0} adults  |  '
                      '${household?.childCount ?? 0} children'),
                  if (household?.petType != null)
                    Text('Pets: ${household!.petCount} ${household.petType}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SectionHeader(title: 'Emergency Contacts'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => _showAddContactDialog(context, user!.uid),
                      ),
                    ],
                  ),
                  if (contacts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('No emergency contacts added'),
                    ),
                  ...contacts.map((c) => ListTile(
                        title: Text(c.name),
                        subtitle: Text(c.phone),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => context
                              .read<HouseholdProvider>()
                              .deleteContact(user!.uid, c.id!),
                        ),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Resources'),
                  if (resources.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('No resources added'),
                    ),
                  ...resources.map((r) => ListTile(
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: Text(r.name),
                        subtitle: Text('${r.type} | ${r.condition} | Qty: ${r.quantity}'),
                        trailing: r.shareable
                            ? const Icon(Icons.share, size: 16)
                            : null,
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Skills'),
                  if (skills.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('No skills added'),
                    ),
                  ...skills.map((s) => ListTile(
                        leading: const Icon(Icons.star_outline),
                        title: Text(s.category),
                        subtitle: Text('Level: ${s.level}'),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddContactDialog(BuildContext context, String householdId) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Emergency Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 8),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && phoneCtrl.text.isNotEmpty) {
                context.read<HouseholdProvider>().addContact(
                      householdId,
                      EmergencyContact(name: nameCtrl.text, phone: phoneCtrl.text),
                    );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
```

`lib/screens/resident/plans_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../widgets/rally_point_card.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  static const _scenarios = [
    {'title': 'Fire', 'icon': Icons.local_fire_department, 'steps': [
      'Alert household members', 'Grab go-bag', 'Evacuate to rally point',
      'Account for all members', 'Contact emergency services if needed',
    ]},
    {'title': 'Flood', 'icon': Icons.water, 'steps': [
      'Move to higher ground', 'Avoid walking in floodwater',
      'Turn off utilities if safe', 'Go to rally point', 'Check on neighbors',
    ]},
    {'title': 'Earthquake', 'icon': Icons.landscape, 'steps': [
      'Drop, Cover, Hold On', 'Stay away from windows',
      'When shaking stops, check for injuries', 'Evacuate if structural damage',
      'Go to rally point',
    ]},
    {'title': 'Power Outage', 'icon': Icons.power_off, 'steps': [
      'Check if outage is local or widespread', 'Use flashlights, not candles',
      'Keep refrigerator closed', 'Check on vulnerable neighbors',
      'Report outage to utility company',
    ]},
  ];

  @override
  Widget build(BuildContext context) {
    final neighborhood = context.watch<NeighborhoodProvider>().current;

    return Scaffold(
      appBar: AppBar(title: const Text('Action Plans')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (neighborhood?.primaryRallyPoint != null) ...[
            RallyPointCard(rallyPoint: neighborhood!.primaryRallyPoint!),
            const SizedBox(height: 16),
          ],
          ..._scenarios.map((s) => Card(
                child: ExpansionTile(
                  leading: Icon(s['icon'] as IconData),
                  title: Text(s['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        children: (s['steps'] as List<String>)
                            .asMap()
                            .entries
                            .map((e) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${e.key + 1}. ',
                                          style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Expanded(child: Text(e.value)),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
```

`lib/screens/resident/settings_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(child: Icon(Icons.person)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.email ?? '', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        StatusBadge(label: user?.role ?? 'unknown', type: 'safe'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Appearance'),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode)),
                      ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.settings_brightness)),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode)),
                    ],
                    selected: {theme.themeMode},
                    onSelectionChanged: (s) => theme.setThemeMode(s.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => auth.signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
```

`lib/screens/resident/im_alive_screen.dart`:
```dart
import 'package:flutter/material.dart';
import '../../widgets/readyblock_theme.dart';

class ImAliveScreen extends StatelessWidget {
  const ImAliveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('I\'m Alive — Coming Soon')),
    );
  }
}
```

- [ ] **Step 2: Create coordinator screen placeholders**

`lib/screens/coordinator/dashboard_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/emergency_provider.dart';
import 'emergency_mode_screen.dart';
import 'welfare_screen.dart';
import 'drill_screen.dart';

class CoordinatorDashboardScreen extends StatelessWidget {
  const CoordinatorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final emergency = context.watch<EmergencyProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Coordinator Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                neighborhood?.emergencyMode == true ? Icons.warning : Icons.shield,
                color: neighborhood?.emergencyMode == true
                    ? ReadyBlockColors.coral
                    : ReadyBlockColors.statusSafe,
              ),
              title: Text(neighborhood?.emergencyMode == true
                  ? 'Emergency Active'
                  : 'No Emergency'),
              subtitle: neighborhood?.emergencyMode == true
                  ? Text(neighborhood!.emergencyEventName ?? '')
                  : null,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EmergencyModeScreen())),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.health_and_safety),
              title: const Text('Welfare Checks'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const WelfareScreen())),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.timer),
              title: Text(emergency.isDrillActive ? 'Drill Active' : 'Run a Drill'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DrillScreen())),
            ),
          ),
        ],
      ),
    );
  }
}
```

`lib/screens/coordinator/members_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/household_provider.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final households = context.watch<HouseholdProvider>().neighborhoodHouseholds;
    final filtered = _search.isEmpty
        ? households
        : households.where((h) =>
            (h.address ?? '').toLowerCase().contains(_search.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Members')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by address...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final h = filtered[i];
                return ListTile(
                  leading: const Icon(Icons.home),
                  title: Text(h.address ?? 'No address'),
                  subtitle: Text('${h.memberCount} members'),
                  trailing: h.hasVulnerableMembers
                      ? const Icon(Icons.priority_high, color: Colors.amber)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

`lib/screens/coordinator/welfare_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/welfare_provider.dart';
import '../../models/welfare_check.dart';
import '../../widgets/readyblock_theme.dart';
import '../../widgets/status_badge.dart';

class WelfareScreen extends StatelessWidget {
  const WelfareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final welfare = context.watch<WelfareProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Welfare Checks')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _WelfareSection(title: 'Needs Help', checks: welfare.needHelp, type: 'alert'),
          _WelfareSection(title: 'Needs Check-In', checks: welfare.needCheckIn, type: 'caution'),
          _WelfareSection(title: 'No Status', checks: welfare.noStatus, type: 'neutral'),
          _WelfareSection(title: 'Safe', checks: welfare.safe, type: 'safe'),
        ],
      ),
    );
  }
}

class _WelfareSection extends StatelessWidget {
  final String title;
  final List<WelfareCheck> checks;
  final String type;

  const _WelfareSection({
    required this.title,
    required this.checks,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Row(
        children: [
          Text(title),
          const SizedBox(width: 8),
          StatusBadge(label: '${checks.length}', type: type),
        ],
      ),
      initiallyExpanded: type == 'alert' || type == 'caution',
      children: checks
          .map((c) => ListTile(
                leading: Icon(
                  c.hasVulnerableMembers ? Icons.priority_high : Icons.home,
                  color: c.hasVulnerableMembers ? ReadyBlockColors.statusCaution : null,
                ),
                title: Text(c.address ?? 'Unknown address'),
                subtitle: Text(c.statusLabel),
              ))
          .toList(),
    );
  }
}
```

`lib/screens/coordinator/emergency_mode_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../widgets/readyblock_theme.dart';

class EmergencyModeScreen extends StatefulWidget {
  const EmergencyModeScreen({super.key});

  @override
  State<EmergencyModeScreen> createState() => _EmergencyModeScreenState();
}

class _EmergencyModeScreenState extends State<EmergencyModeScreen> {
  final _nameCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final isActive = neighborhood?.emergencyMode ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Mode')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isActive ? _buildActive(context, neighborhood!) : _buildInactive(context),
      ),
    );
  }

  Widget _buildActive(BuildContext context, dynamic neighborhood) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: ReadyBlockColors.coral,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.warning_amber, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                Text('Emergency Active',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(neighborhood.emergencyEventName ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _loading ? null : () => _toggleEmergency(false),
          icon: const Icon(Icons.cancel),
          label: const Text('End Emergency'),
          style: OutlinedButton.styleFrom(
            foregroundColor: ReadyBlockColors.coral,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildInactive(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.shield, size: 64, color: ReadyBlockColors.statusSafe),
        const SizedBox(height: 16),
        Text('No Active Emergency',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center),
        const SizedBox(height: 32),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Event Name',
            hintText: 'e.g. Winter Storm Warning',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _loading || _nameCtrl.text.isEmpty ? null : () => _toggleEmergency(true),
          icon: const Icon(Icons.warning_amber),
          label: const Text('Activate Emergency'),
          style: FilledButton.styleFrom(
            backgroundColor: ReadyBlockColors.coral,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  Future<void> _toggleEmergency(bool activate) async {
    setState(() => _loading = true);
    final uid = context.read<AuthProvider>().user?.uid;
    await context.read<NeighborhoodProvider>().toggleEmergency(
          activate: activate,
          eventName: _nameCtrl.text,
          activatedBy: uid,
        );
    setState(() => _loading = false);
    if (mounted) Navigator.pop(context);
  }
}
```

`lib/screens/coordinator/drill_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/emergency_provider.dart';

class DrillScreen extends StatefulWidget {
  const DrillScreen({super.key});

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  final _nameCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final emergency = context.watch<EmergencyProvider>();
    final isEmergency = neighborhood?.emergencyMode ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Drill Mode')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isEmergency
            ? Center(
                child: Text('Drills are disabled during active emergencies.',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center),
              )
            : emergency.isDrillActive
                ? _buildActive(context, emergency)
                : _buildInactive(context),
      ),
    );
  }

  Widget _buildActive(BuildContext context, EmergencyProvider emergency) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: Theme.of(context).colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                Text('Drill Active',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(emergency.activeDrill!.name,
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _loading ? null : _endDrill,
          icon: const Icon(Icons.stop),
          label: const Text('End Drill'),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        ),
      ],
    );
  }

  Widget _buildInactive(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Text('Start a Drill',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center),
        const SizedBox(height: 32),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Drill Name',
            hintText: 'e.g. Monthly Readiness Drill',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _loading ? null : _startDrill,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start Drill'),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        ),
      ],
    );
  }

  Future<void> _startDrill() async {
    if (_nameCtrl.text.isEmpty) return;
    setState(() => _loading = true);
    final user = context.read<AuthProvider>().user;
    await context.read<EmergencyProvider>().startDrill(
          neighborhoodId: user!.neighborhoodId!,
          name: _nameCtrl.text,
          startedBy: user.uid,
        );
    setState(() => _loading = false);
  }

  Future<void> _endDrill() async {
    setState(() => _loading = true);
    await context.read<EmergencyProvider>().endDrill();
    setState(() => _loading = false);
  }
}
```

- [ ] **Step 3: Create admin screen placeholders**

`lib/screens/admin/overview_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neighborhoods = context.watch<NeighborhoodProvider>().allNeighborhoods;
    final totalHouseholds = neighborhoods.fold<int>(0, (s, n) => s + n.householdCount);
    final avgReadiness = neighborhoods.isEmpty
        ? 0.0
        : neighborhoods.fold<double>(0, (s, n) => s + n.preparednessScore) / neighborhoods.length;
    final activeEmergencies = neighborhoods.where((n) => n.emergencyMode).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(icon: Icons.location_city, label: 'Neighborhoods', value: '${neighborhoods.length}'),
            ))),
            const SizedBox(width: 8),
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(icon: Icons.home, label: 'Households', value: '$totalHouseholds'),
            ))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(icon: Icons.verified_user, label: 'Avg Readiness', value: '${avgReadiness.round()}%'),
            ))),
            const SizedBox(width: 8),
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(
                icon: Icons.warning_amber,
                label: 'Emergencies',
                value: '$activeEmergencies',
                iconColor: activeEmergencies > 0 ? Colors.red : null,
              ),
            ))),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Neighborhoods'),
        const SizedBox(height: 8),
        ...neighborhoods.map((n) => Card(
              child: ListTile(
                title: Text(n.name),
                subtitle: Text('${n.householdCount} households'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusBadge(
                      label: '${n.preparednessScore.round()}%',
                      type: n.preparednessScore >= 70 ? 'safe' : n.preparednessScore >= 40 ? 'caution' : 'alert',
                    ),
                    if (n.emergencyMode) ...[
                      const SizedBox(width: 8),
                      const StatusBadge(label: 'EMERGENCY', type: 'alert'),
                    ],
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
```

`lib/screens/admin/neighborhoods_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/readyblock_theme.dart';

class AdminNeighborhoodsScreen extends StatefulWidget {
  const AdminNeighborhoodsScreen({super.key});

  @override
  State<AdminNeighborhoodsScreen> createState() => _AdminNeighborhoodsScreenState();
}

class _AdminNeighborhoodsScreenState extends State<AdminNeighborhoodsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final neighborhoods = context.watch<NeighborhoodProvider>().allNeighborhoods;
    final filtered = _search.isEmpty
        ? neighborhoods
        : neighborhoods.where((n) =>
            n.name.toLowerCase().contains(_search.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search neighborhoods...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Households'), numeric: true),
                DataColumn(label: Text('Registered'), numeric: true),
                DataColumn(label: Text('Readiness')),
                DataColumn(label: Text('Status')),
              ],
              rows: filtered.map((n) => DataRow(
                color: n.emergencyMode
                    ? WidgetStateProperty.all(ReadyBlockColors.coral.withValues(alpha: 0.1))
                    : null,
                cells: [
                  DataCell(Text(n.name)),
                  DataCell(Text('${n.householdCount}')),
                  DataCell(Text('${n.registeredCount}')),
                  DataCell(StatusBadge(
                    label: '${n.preparednessScore.round()}%',
                    type: n.preparednessScore >= 70 ? 'safe' : n.preparednessScore >= 40 ? 'caution' : 'alert',
                  )),
                  DataCell(n.emergencyMode
                      ? const StatusBadge(label: 'EMERGENCY', type: 'alert')
                      : const StatusBadge(label: 'Normal', type: 'safe')),
                ],
              )).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 4: Commit all screens**

```bash
git add lib/screens/
git commit -m "feat: add all resident, coordinator, and admin screens"
```

---

## Task 17: Update main.dart — MultiProvider and Theme

**Files:**
- Modify: `lib/main.dart`

- [ ] **Step 1: Rewrite main.dart with MultiProvider, theme, and AppShell routing**

Replace the contents of `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/neighborhood_provider.dart';
import 'providers/household_provider.dart';
import 'providers/welfare_provider.dart';
import 'providers/emergency_provider.dart';
import 'providers/theme_provider.dart';
import 'widgets/readyblock_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/shell/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ReadyBlockApp());
}

class ReadyBlockApp extends StatelessWidget {
  const ReadyBlockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NeighborhoodProvider()),
        ChangeNotifierProvider(create: (_) => HouseholdProvider()),
        ChangeNotifierProvider(create: (_) => WelfareProvider()),
        ChangeNotifierProvider(create: (_) => EmergencyProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'ReadyBlock',
            debugShowCheckedModeBanner: false,
            theme: ReadyBlockTheme.light(),
            darkTheme: ReadyBlockTheme.dark(),
            themeMode: themeProvider.themeMode,
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return auth.isAuthenticated ? const AppShell() : const LoginScreen();
  }
}
```

- [ ] **Step 2: Move login_screen.dart to auth directory**

```bash
mv lib/screens/login_screen.dart lib/screens/auth/login_screen.dart
```

Update the import path in the file if needed (it should use relative imports).

- [ ] **Step 3: Delete old home_screen.dart**

```bash
rm lib/screens/home_screen.dart
```

- [ ] **Step 4: Create auth directory and ensure login_screen.dart exists**

```bash
mkdir -p lib/screens/auth
```

- [ ] **Step 5: Verify the app compiles**

Run: `flutter analyze`
Expected: No issues found (or only warnings)

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: wire up MultiProvider, ReadyBlock theme, and role-based AppShell"
```

---

## Task 18: Final Verification

- [ ] **Step 1: Run flutter analyze**

Run: `flutter analyze`
Expected: No errors

- [ ] **Step 2: Launch in Chrome**

Run: `flutter run -d chrome`
Expected: App launches, shows login screen with ReadyBlock theme (teal/coral colors, DM fonts). After sign-in, shows role-appropriate navigation with correct tab bar.

- [ ] **Step 3: Commit and tag**

```bash
git add -A
git commit -m "feat: ReadyBlock Flutter full parity — all screens, models, services, and theme"
git tag v1.0.0
```
