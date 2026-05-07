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
