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
  // Security rules require neighborhoodId in the query
  Stream<List<HouseholdResource>> streamAllResources(String neighborhoodId) {
    return _db
        .collection('resources')
        .where('neighborhoodId', isEqualTo: neighborhoodId)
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
  // Security rules require neighborhoodId in the query
  Stream<List<HouseholdSkill>> streamAllSkills(String neighborhoodId) {
    return _db
        .collection('skills')
        .where('neighborhoodId', isEqualTo: neighborhoodId)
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
