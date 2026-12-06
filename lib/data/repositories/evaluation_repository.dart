import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../local/storage_service.dart';
import '../models/evaluation_model.dart';

class EvaluationRepository {
  final StorageService _storage;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  EvaluationRepository(this._storage);

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  List<EvaluationModel> getAllEvaluations() {
    return _storage.getEvaluations();
  }

  List<EvaluationModel> getEvaluationsByManager(String managerId) {
    final all = _storage.getEvaluations();
    return all.where((e) => e.managerId == managerId).toList();
  }

  List<EvaluationModel> getEvaluationsByEmployee(String employeeId) {
    final all = _storage.getEvaluations();
    return all.where((e) => e.employeeId == employeeId).toList();
  }

  EvaluationModel? getEvaluationById(String id) {
    final all = _storage.getEvaluations();
    try {
      return all.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> submitEvaluation(EvaluationModel evaluation) async {
    final list = _storage.getEvaluations();
    list.insert(0, evaluation);
    await _storage.saveEvaluations(list);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('evaluations').doc(evaluation.id).set(evaluation.toJson());
      } catch (_) {}
    }
  }

  Future<void> reviewEvaluation({
    required String id,
    required String status,
    required double score,
    required String managerNotes,
    required String reviewedAt,
  }) async {
    final list = _storage.getEvaluations();
    final index = list.indexWhere((e) => e.id == id);
    if (index != -1) {
      final old = list[index];
      final updated = old.copyWith(
        status: status,
        finalScore: score,
        managerNotes: managerNotes,
        reviewedAt: reviewedAt,
      );
      list[index] = updated;
      await _storage.saveEvaluations(list);

      if (_isFirebaseAvailable) {
        try {
          await _firestore.collection('evaluations').doc(id).set(updated.toJson(), SetOptions(merge: true));
        } catch (_) {}
      }

      final employees = _storage.getEmployees();
      final empIndex = employees.indexWhere((emp) => emp.id == old.employeeId);
      if (empIndex != -1) {
        final empUpdated = employees[empIndex].copyWith(
          performanceScore: score,
        );
        employees[empIndex] = empUpdated;
        await _storage.saveEmployees(employees);

        if (_isFirebaseAvailable) {
          try {
            await _firestore.collection('employees').doc(empUpdated.id).set(empUpdated.toJson(), SetOptions(merge: true));
          } catch (_) {}
        }
      }
    }
  }
}
