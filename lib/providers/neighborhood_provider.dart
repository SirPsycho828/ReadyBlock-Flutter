import 'dart:async';
import 'dart:developer' as dev;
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
    _sub = _service.stream(neighborhoodId).listen(
      (n) { _current = n; notifyListeners(); },
      onError: (e) => dev.log('Neighborhood stream error: $e'),
    );
  }

  void loadAll() {
    _allSub?.cancel();
    _allSub = _service.listAll().listen(
      (list) { _allNeighborhoods = list; notifyListeners(); },
      onError: (e) => dev.log('Neighborhoods list stream error: $e'),
    );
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
