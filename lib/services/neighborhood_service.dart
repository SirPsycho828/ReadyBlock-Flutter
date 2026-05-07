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
