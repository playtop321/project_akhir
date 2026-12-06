import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../local/storage_service.dart';
import '../models/assessment_cycle_model.dart';

class CycleRepository {
  final StorageService _storage;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CycleRepository(this._storage);

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  List<AssessmentCycleModel> getAllCycles() {
    return _storage.getCycles();
  }

  AssessmentCycleModel? getActiveCycle() {
    final list = _storage.getCycles();
    try {
      return list.firstWhere((c) => c.status == 'Aktif');
    } catch (_) {
      return list.isNotEmpty ? list.first : null;
    }
  }

  Future<void> addCycle(AssessmentCycleModel cycle) async {
    final list = _storage.getCycles();
    if (cycle.status == 'Aktif') {
      for (int i = 0; i < list.length; i++) {
        if (list[i].status == 'Aktif') {
          list[i] = list[i].copyWith(status: 'Selesai');
        }
      }
    }
    list.insert(0, cycle);
    await _storage.saveCycles(list);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('cycles').doc(cycle.id).set(cycle.toJson());
      } catch (_) {}
    }
  }

  Future<void> updateCycle(AssessmentCycleModel cycle) async {
    final list = _storage.getCycles();
    final index = list.indexWhere((c) => c.id == cycle.id);
    if (index != -1) {
      if (cycle.status == 'Aktif') {
        for (int i = 0; i < list.length; i++) {
          if (i != index && list[i].status == 'Aktif') {
            list[i] = list[i].copyWith(status: 'Selesai');
          }
        }
      }
      list[index] = cycle;
      await _storage.saveCycles(list);

      if (_isFirebaseAvailable) {
        try {
          await _firestore.collection('cycles').doc(cycle.id).set(cycle.toJson(), SetOptions(merge: true));
        } catch (_) {}
      }
    }
  }

  Future<void> setActiveCycle(String cycleId) async {
    final list = _storage.getCycles();
    for (int i = 0; i < list.length; i++) {
      if (list[i].id == cycleId) {
        list[i] = list[i].copyWith(status: 'Aktif');
      } else if (list[i].status == 'Aktif') {
        list[i] = list[i].copyWith(status: 'Selesai');
      }
    }
    await _storage.saveCycles(list);
  }

  Future<void> deleteCycle(String id) async {
    final list = _storage.getCycles();
    list.removeWhere((c) => c.id == id);
    await _storage.saveCycles(list);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('cycles').doc(id).delete();
      } catch (_) {}
    }
  }
}
