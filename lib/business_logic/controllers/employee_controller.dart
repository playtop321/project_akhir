import 'package:flutter/foundation.dart';
import '../../data/models/employee_model.dart';
import '../../data/repositories/employee_repository.dart';

class EmployeeController extends ChangeNotifier {
  final EmployeeRepository _repo;

  List<EmployeeModel> _employees = [];
  String _searchQuery = '';
  String _selectedDepartment = 'Semua Departemen';
  bool _isLoading = false;

  EmployeeController(this._repo) {
    loadEmployees();
  }

  List<EmployeeModel> get employees => List.unmodifiable(_employees);
  String get searchQuery => _searchQuery;
  String get selectedDepartment => _selectedDepartment;
  bool get isLoading => _isLoading;

  void loadEmployees() {
    _isLoading = true;
    _employees = _repo.getAllEmployees();
    _isLoading = false;
    notifyListeners();
  }

  List<EmployeeModel> get filteredEmployees {
    return _employees.where((emp) {
      final matchesSearch = emp.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          emp.nip.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          emp.position.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          emp.email.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesDept = _selectedDepartment == 'Semua Departemen' ||
          emp.department == _selectedDepartment;

      return matchesSearch && matchesDept;
    }).toList();
  }

  List<EmployeeModel> getTeamEmployees(String managerId) {
    return _employees.where((emp) => emp.managerId == managerId).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedDepartment(String dept) {
    _selectedDepartment = dept;
    notifyListeners();
  }

  Future<void> addEmployee(EmployeeModel employee) async {
    await _repo.addEmployee(employee);
    loadEmployees();
  }

  Future<void> updateEmployee(EmployeeModel employee) async {
    await _repo.updateEmployee(employee);
    loadEmployees();
  }

  Future<void> deleteEmployee(String id) async {
    await _repo.deleteEmployee(id);
    loadEmployees();
  }

  EmployeeModel? getEmployeeById(String id) {
    try {
      return _employees.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  double get averageCompanyScore {
    if (_employees.isEmpty) return 0.0;
    final total = _employees.fold(0.0, (sum, emp) => sum + emp.performanceScore);
    return double.parse((total / _employees.length).toStringAsFixed(1));
  }

  List<EmployeeModel> get topPerformers {
    final sorted = List<EmployeeModel>.from(_employees);
    sorted.sort((a, b) => b.performanceScore.compareTo(a.performanceScore));
    return sorted.take(5).toList();
  }
}

