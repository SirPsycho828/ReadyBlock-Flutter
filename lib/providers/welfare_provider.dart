import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import '../models/welfare_check.dart';
import '../services/welfare_service.dart';

class WelfareProvider extends ChangeNotifier {
  final WelfareService _service = WelfareService();

  List<WelfareCheck> _checks = [];
  StreamSubscription? _sub;

  List<WelfareCheck> get checks => _checks;
  List<WelfareCheck> get needHelp =>
      _checks.where((c) => c.status == 'needHelp').toList();
  List<WelfareCheck> get needCheckIn =>
      _checks.where((c) => c.status == 'needCheckIn').toList();
  List<WelfareCheck> get noStatus =>
      _checks.where((c) => c.status == 'noStatus').toList();
  List<WelfareCheck> get safe =>
      _checks.where((c) => c.status == 'safe').toList();

  void load(String neighborhoodId) {
    _sub?.cancel();
    _sub = _service.streamByNeighborhood(neighborhoodId).listen(
      (list) { _checks = list; notifyListeners(); },
      onError: (e) => dev.log('Welfare stream error: $e'),
    );
  }

  Future<({bool success, String? error})> updateStatus(
      String householdId, String status) {
    return _service.updateStatus(householdId, status);
  }

  Future<({bool success, String? error})> resetAll(String neighborhoodId) {
    return _service.batchReset(neighborhoodId);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
