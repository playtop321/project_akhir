import 'package:flutter/foundation.dart';
import '../../data/models/assessment_cycle_model.dart';
import '../../data/repositories/cycle_repository.dart';

class CycleController extends ChangeNotifier {
  final CycleRepository _repo;

  List<AssessmentCycleModel> _cycles = [];
  bool _isLoading = false;

  CycleController(this._repo) {
    loadCycles();
  }

  List<AssessmentCycleModel> get cycles => List.unmodifiable(_cycles);
  bool get isLoading => _isLoading;

  AssessmentCycleModel? get activeCycle {
    try {
      return _cycles.firstWhere((c) => c.status == 'Aktif');
    } catch (_) {
      return _cycles.isNotEmpty ? _cycles.first : null;
    }
  }

  void loadCycles() {
    _isLoading = true;
    _cycles = _repo.getAllCycles();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCycle(AssessmentCycleModel cycle) async {
    await _repo.addCycle(cycle);
    loadCycles();
  }

  Future<void> updateCycle(AssessmentCycleModel cycle) async {
    await _repo.updateCycle(cycle);
    loadCycles();
  }

  Future<void> setActiveCycle(String cycleId) async {
    await _repo.setActiveCycle(cycleId);
    loadCycles();
  }

  Future<void> deleteCycle(String id) async {
    await _repo.deleteCycle(id);
    loadCycles();
  }
}

