import 'package:flutter/foundation.dart';
import '../../data/models/kpi_model.dart';
import '../../data/models/kpi_progress_model.dart';
import '../../data/repositories/kpi_repository.dart';

class KPIController extends ChangeNotifier {
  final KPIRepository _repo;

  List<KPIModel> _kpis = [];
  List<KPIProgressModel> _progressHistory = [];
  String _searchQuery = '';
  String _selectedDepartment = 'Semua Departemen';
  String _selectedStatus = 'Semua Status';
  bool _isLoading = false;

  KPIController(this._repo) {
    loadData();
  }

  List<KPIModel> get kpis => List.unmodifiable(_kpis);
  List<KPIProgressModel> get progressHistory => List.unmodifiable(_progressHistory);
  String get searchQuery => _searchQuery;
  String get selectedDepartment => _selectedDepartment;
  String get selectedStatus => _selectedStatus;
  bool get isLoading => _isLoading;

  void loadData() {
    _isLoading = true;
    _kpis = _repo.getAllKPIs();
    _progressHistory = _repo.getProgressHistory();
    _isLoading = false;
    notifyListeners();
  }

  List<KPIModel> get filteredKPIs {
    return _kpis.where((k) {
      final matchesSearch = k.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          k.assignedToName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          k.description.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesDept = _selectedDepartment == 'Semua Departemen' ||
          k.department == _selectedDepartment;

      final matchesStatus = _selectedStatus == 'Semua Status' ||
          k.status == _selectedStatus;

      return matchesSearch && matchesDept && matchesStatus;
    }).toList();
  }

  List<KPIModel> getEmployeeKPIs(String employeeId) {
    return _kpis.where((k) => k.assignedToEmployeeId == employeeId).toList();
  }

  List<KPIModel> getTeamKPIs(List<String> teamEmployeeIds) {
    return _kpis.where((k) => teamEmployeeIds.contains(k.assignedToEmployeeId)).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedDepartment(String dept) {
    _selectedDepartment = dept;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  Future<void> addKPI(KPIModel kpi) async {
    await _repo.addKPI(kpi);
    loadData();
  }

  Future<void> updateKPI(KPIModel kpi) async {
    await _repo.updateKPI(kpi);
    loadData();
  }

  Future<void> deleteKPI(String id) async {
    await _repo.deleteKPI(id);
    loadData();
  }

  Future<void> recordProgress({
    required KPIModel kpi,
    required double newValue,
    required String notes,
    required String employeeId,
    required String employeeName,
    required String formattedDate,
  }) async {
    final progress = KPIProgressModel(
      id: 'PRG-${DateTime.now().millisecondsSinceEpoch}',
      kpiId: kpi.id,
      kpiTitle: kpi.title,
      employeeId: employeeId,
      employeeName: employeeName,
      previousValue: kpi.currentValue,
      newValue: newValue,
      unit: kpi.unit,
      notes: notes,
      updatedAt: formattedDate,
    );

    await _repo.recordProgress(progress);
    loadData();
  }

  // --- Statistics Helpers ---
  int get totalActiveKPIs => _kpis.where((k) => k.status != 'Selesai').length;
  int get totalCompletedKPIs => _kpis.where((k) => k.status == 'Selesai').length;

  double get overallCompletionPercentage {
    if (_kpis.isEmpty) return 0.0;
    final totalProgress = _kpis.fold(0.0, (sum, k) => sum + k.progressPercentage);
    return double.parse((totalProgress / _kpis.length).toStringAsFixed(1));
  }

  double getEmployeeOverallProgress(String employeeId) {
    final list = getEmployeeKPIs(employeeId);
    if (list.isEmpty) return 0.0;
    final total = list.fold(0.0, (sum, k) => sum + k.progressPercentage);
    return double.parse((total / list.length).toStringAsFixed(1));
  }
}

