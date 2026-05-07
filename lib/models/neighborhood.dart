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
