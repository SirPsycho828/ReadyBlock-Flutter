import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import '../models/emergency_event.dart';
import '../services/emergency_service.dart';

class EmergencyProvider extends ChangeNotifier {
  final EmergencyService _service = EmergencyService();

  Drill? _activeDrill;
  StreamSubscription? _sub;

  Drill? get activeDrill => _activeDrill;
  bool get isDrillActive => _activeDrill != null;

  void load(String neighborhoodId) {
    _sub?.cancel();
    _sub = _service.streamActiveDrill(neighborhoodId).listen(
      (drill) { _activeDrill = drill; notifyListeners(); },
      onError: (e) => dev.log('Emergency drill stream error: $e'),
    );
  }

  Future<({bool success, String? error})> startDrill({
    required String neighborhoodId,
    required String name,
    required String startedBy,
  }) {
    return _service.startDrill(
      neighborhoodId: neighborhoodId,
      name: name,
      startedBy: startedBy,
    );
  }

  Future<({bool success, String? error})> endDrill() {
    if (_activeDrill == null) return Future.value((success: false, error: 'No active drill'));
    return _service.endDrill(_activeDrill!.id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
