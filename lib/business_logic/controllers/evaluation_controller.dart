import 'package:flutter/foundation.dart';
import '../../data/models/evaluation_model.dart';
import '../../data/repositories/evaluation_repository.dart';

class EvaluationController extends ChangeNotifier {
  final EvaluationRepository _repo;

  List<EvaluationModel> _evaluations = [];
  bool _isLoading = false;

  EvaluationController(this._repo) {
    loadEvaluations();
  }

  List<EvaluationModel> get evaluations => List.unmodifiable(_evaluations);
  bool get isLoading => _isLoading;

  void loadEvaluations() {
    _isLoading = true;
    _evaluations = _repo.getAllEvaluations();
    _isLoading = false;
    notifyListeners();
  }

  List<EvaluationModel> getEmployeeEvaluations(String employeeId) {
    return _evaluations.where((e) => e.employeeId == employeeId).toList();
  }

  List<EvaluationModel> getManagerEvaluations(String managerId) {
    return _evaluations.where((e) => e.managerId == managerId).toList();
  }

  int getPendingEvaluationsCount() {
    return _evaluations.where((e) => e.status == 'Menunggu').length;
  }

  int getManagerPendingCount(String managerId) {
    return _evaluations.where((e) => e.managerId == managerId && e.status == 'Menunggu').length;
  }

  Future<void> submitEvaluation(EvaluationModel evaluation) async {
    await _repo.submitEvaluation(evaluation);
    loadEvaluations();
  }

  Future<void> reviewEvaluation({
    required String id,
    required String status,
    required double score,
    required String managerNotes,
  }) async {
    final now = DateTime.now();
    final formattedDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    await _repo.reviewEvaluation(
      id: id,
      status: status,
      score: score,
      managerNotes: managerNotes,
      reviewedAt: formattedDate,
    );
    loadEvaluations();
  }
}

