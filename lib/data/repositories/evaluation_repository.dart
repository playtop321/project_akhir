import '../local/storage_service.dart';
import '../models/evaluation_model.dart';

class EvaluationRepository {
  final StorageService _storage;

  EvaluationRepository(this._storage);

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
      list[index] = old.copyWith(
        status: status,
        finalScore: score,
        managerNotes: managerNotes,
        reviewedAt: reviewedAt,
      );
      await _storage.saveEvaluations(list);

      // Update employee performance score in employees list
      final employees = _storage.getEmployees();
      final empIndex = employees.indexWhere((emp) => emp.id == old.employeeId);
      if (empIndex != -1) {
        employees[empIndex] = employees[empIndex].copyWith(
          performanceScore: score,
        );
        await _storage.saveEmployees(employees);
      }
    }
  }
}

