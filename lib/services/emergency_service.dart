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
