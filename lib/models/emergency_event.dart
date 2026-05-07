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
