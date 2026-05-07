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
