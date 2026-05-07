import 'package:cloud_firestore/cloud_firestore.dart';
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
