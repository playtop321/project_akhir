class DepartmentPerformance {
  final String department;
  final double averageScore;
  final int totalEmployees;
  final int totalKPIs;
  final double completionRate;

  const DepartmentPerformance({
    required this.department,
    required this.averageScore,
    required this.totalEmployees,
    required this.totalKPIs,
    required this.completionRate,
  });
}

class GradeDistribution {
  final int gradeA; // 90 - 100
  final int gradeB; // 80 - 89
  final int gradeC; // 70 - 79
  final int gradeD; // < 70

  const GradeDistribution({
    required this.gradeA,
    required this.gradeB,
    required this.gradeC,
    required this.gradeD,
  });

  int get total => gradeA + gradeB + gradeC + gradeD;
}

