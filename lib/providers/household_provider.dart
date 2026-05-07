import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import '../models/household.dart';
import '../services/household_service.dart';

class HouseholdProvider extends ChangeNotifier {
  final HouseholdService _service = HouseholdService();

  Household? _current;
  List<Household> _neighborhoodHouseholds = [];
  List<EmergencyContact> _contacts = [];
  List<HouseholdResource> _allResources = [];
  List<HouseholdSkill> _allSkills = [];
  String? _householdId;
  StreamSubscription? _householdSub;
  StreamSubscription? _listSub;
  StreamSubscription? _contactsSub;
  StreamSubscription? _resourcesSub;
  StreamSubscription? _skillsSub;

  Household? get current => _current;
  List<Household> get neighborhoodHouseholds => _neighborhoodHouseholds;
  List<EmergencyContact> get contacts => _contacts;
  /// Resources belonging to current household
  List<HouseholdResource> get resources =>
      _allResources.where((r) => r.householdId == _householdId).toList();
  /// Skills belonging to current household
  List<HouseholdSkill> get skills =>
      _allSkills.where((s) => s.householdId == _householdId).toList();
  /// All neighborhood resources (for stats)
  List<HouseholdResource> get allResources => _allResources;
  /// All neighborhood skills (for stats)
  List<HouseholdSkill> get allSkills => _allSkills;

  void loadHousehold(String householdId, {String? neighborhoodId}) {
    _householdId = householdId;
    _householdSub?.cancel();
    _householdSub = _service.stream(householdId).listen(
      (h) { _current = h; notifyListeners(); },
      onError: (e) => dev.log('Household stream error: $e'),
    );
    _contactsSub?.cancel();
    _contactsSub = _service.streamContacts(householdId).listen(
      (c) { _contacts = c; notifyListeners(); },
      onError: (e) => dev.log('Contacts stream error: $e'),
    );
    if (neighborhoodId != null) {
      _resourcesSub?.cancel();
      _resourcesSub = _service.streamAllResources(neighborhoodId).listen(
        (r) { _allResources = r; notifyListeners(); },
        onError: (e) => dev.log('Resources stream error: $e'),
      );
      _skillsSub?.cancel();
      _skillsSub = _service.streamAllSkills(neighborhoodId).listen(
        (s) { _allSkills = s; notifyListeners(); },
        onError: (e) => dev.log('Skills stream error: $e'),
      );
    }
  }

  void loadNeighborhoodHouseholds(String neighborhoodId) {
    _listSub?.cancel();
    _listSub = _service.streamByNeighborhood(neighborhoodId).listen(
      (list) { _neighborhoodHouseholds = list; notifyListeners(); },
      onError: (e) => dev.log('Neighborhood households stream error: $e'),
    );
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
