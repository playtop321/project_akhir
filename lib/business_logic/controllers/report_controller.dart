import 'package:flutter/foundation.dart';
import '../../data/models/employee_model.dart';
import '../../data/models/kpi_model.dart';
import '../../data/models/evaluation_model.dart';
import '../../data/models/performance_report_model.dart';
import '../../core/constants/app_constants.dart';

class ReportController extends ChangeNotifier {
  String _selectedDepartment = 'Semua Departemen';
  String _selectedCycle = 'Semua Siklus';

  String get selectedDepartment => _selectedDepartment;
  String get selectedCycle => _selectedCycle;

  void setSelectedDepartment(String dept) {
    _selectedDepartment = dept;
    notifyListeners();
  }

  void setSelectedCycle(String cycle) {
    _selectedCycle = cycle;
    notifyListeners();
  }

  List<EmployeeModel> getRankedEmployees(List<EmployeeModel> allEmployees) {
    var filtered = allEmployees.where((e) {
      if (_selectedDepartment == 'Semua Departemen') return true;
      return e.department == _selectedDepartment;
    }).toList();

    filtered.sort((a, b) => b.performanceScore.compareTo(a.performanceScore));
    return filtered;
  }

  GradeDistribution calculateGradeDistribution(List<EmployeeModel> employees) {
    int a = 0, b = 0, c = 0, d = 0;
    for (var emp in employees) {
      if (emp.performanceScore >= 90) {
        a++;
      } else if (emp.performanceScore >= 80) {
        b++;
      } else if (emp.performanceScore >= 70) {
        c++;
      } else {
        d++;
      }
    }
    return GradeDistribution(gradeA: a, gradeB: b, gradeC: c, gradeD: d);
  }

  List<DepartmentPerformance> calculateDepartmentPerformances({
    required List<EmployeeModel> employees,
    required List<KPIModel> kpis,
  }) {
    final List<DepartmentPerformance> results = [];
    final depts = AppConstants.departments.where((d) => d != 'Semua Departemen');

    for (final dept in depts) {
      final deptEmployees = employees.where((e) => e.department == dept).toList();
      final deptKPIs = kpis.where((k) => k.department == dept).toList();

      final avgScore = deptEmployees.isEmpty
          ? 0.0
          : deptEmployees.fold(0.0, (sum, e) => sum + e.performanceScore) / deptEmployees.length;

      final completedKPIs = deptKPIs.where((k) => k.status == 'Selesai').length;
      final completionRate = deptKPIs.isEmpty
          ? 0.0
          : (completedKPIs / deptKPIs.length) * 100.0;

      results.add(
        DepartmentPerformance(
          department: dept,
          averageScore: double.parse(avgScore.toStringAsFixed(1)),
          totalEmployees: deptEmployees.length,
          totalKPIs: deptKPIs.length,
          completionRate: double.parse(completionRate.toStringAsFixed(1)),
        ),
      );
    }

    return results;
  }

  Map<String, int> getEvaluationSummary(List<EvaluationModel> evaluations) {
    int approved = 0;
    int pending = 0;
    int rejected = 0;

    for (var e in evaluations) {
      if (e.status == 'Disetujui') {
        approved++;
      } else if (e.status == 'Menunggu') {
        pending++;
      } else if (e.status == 'Ditolak') {
        rejected++;
      }
    }

    return {
      'Disetujui': approved,
      'Menunggu': pending,
      'Ditolak': rejected,
    };
  }
}

