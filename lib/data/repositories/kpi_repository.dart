import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../local/storage_service.dart';
import '../models/kpi_model.dart';
import '../models/kpi_progress_model.dart';

class KPIRepository {
  final StorageService _storage;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  KPIRepository(this._storage);

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  List<KPIModel> getAllKPIs() {
    return _storage.getKPIs();
  }

  List<KPIModel> getKPIsByEmployee(String employeeId) {
    final all = _storage.getKPIs();
    return all.where((k) => k.assignedToEmployeeId == employeeId).toList();
  }

  List<KPIModel> getKPIsByDepartment(String department) {
    final all = _storage.getKPIs();
    if (department == 'Semua Departemen') return all;
    return all.where((k) => k.department == department).toList();
  }

  KPIModel? getKPIById(String id) {
    final all = _storage.getKPIs();
    try {
      return all.firstWhere((k) => k.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addKPI(KPIModel kpi) async {
    final list = _storage.getKPIs();
    list.add(kpi);
    await _storage.saveKPIs(list);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('kpis').doc(kpi.id).set(kpi.toJson());
      } catch (_) {}
    }
  }

  Future<void> updateKPI(KPIModel kpi) async {
    final list = _storage.getKPIs();
    final index = list.indexWhere((k) => k.id == kpi.id);
    if (index != -1) {
      list[index] = kpi;
      await _storage.saveKPIs(list);
    }

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('kpis').doc(kpi.id).set(kpi.toJson(), SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> deleteKPI(String id) async {
    final list = _storage.getKPIs();
    list.removeWhere((k) => k.id == id);
    await _storage.saveKPIs(list);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('kpis').doc(id).delete();
      } catch (_) {}
    }
  }

  Future<void> recordProgress(KPIProgressModel progress) async {
    final kpis = _storage.getKPIs();
    final kpiIndex = kpis.indexWhere((k) => k.id == progress.kpiId);
    if (kpiIndex != -1) {
      final old = kpis[kpiIndex];
      final newStatus = progress.newValue >= old.targetValue
          ? 'Selesai'
          : (progress.newValue > 0 ? 'Dalam Proses' : 'Belum Dimulai');

      final updatedKpi = old.copyWith(
        currentValue: progress.newValue,
        status: newStatus,
      );
      kpis[kpiIndex] = updatedKpi;
      await _storage.saveKPIs(kpis);

      if (_isFirebaseAvailable) {
        try {
          await _firestore.collection('kpis').doc(updatedKpi.id).set(updatedKpi.toJson(), SetOptions(merge: true));
        } catch (_) {}
      }
    }

    final history = _storage.getProgressHistory();
    history.insert(0, progress);
    await _storage.saveProgressHistory(history);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('progress_history').doc(progress.id).set(progress.toJson());
      } catch (_) {}
    }
  }

  List<KPIProgressModel> getProgressHistory() {
    return _storage.getProgressHistory();
  }

  List<KPIProgressModel> getProgressHistoryByEmployee(String employeeId) {
    final all = _storage.getProgressHistory();
    return all.where((p) => p.employeeId == employeeId).toList();
  }
}
