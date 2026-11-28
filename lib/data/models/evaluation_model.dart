class EvaluationKPIItem {
  final String kpiId;
  final String title;
  final double targetValue;
  final double achievedValue;
  final String unit;
  final double weight;
  final double score; // Calculated score contribution

  const EvaluationKPIItem({
    required this.kpiId,
    required this.title,
    required this.targetValue,
    required this.achievedValue,
    required this.unit,
    required this.weight,
    required this.score,
  });

  Map<String, dynamic> toJson() {
    return {
      'kpiId': kpiId,
      'title': title,
      'targetValue': targetValue,
      'achievedValue': achievedValue,
      'unit': unit,
      'weight': weight,
      'score': score,
    };
  }

  factory EvaluationKPIItem.fromJson(Map<String, dynamic> json) {
    return EvaluationKPIItem(
      kpiId: json['kpiId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      targetValue: (json['targetValue'] as num?)?.toDouble() ?? 0.0,
      achievedValue: (json['achievedValue'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '%',
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class EvaluationModel {
  final String id;
  final String cycleId;
  final String cycleName;
  final String employeeId;
  final String employeeName;
  final String employeePosition;
  final String employeeDepartment;
  final String managerId;
  final String managerName;
  final String employeeNotes;
  final String managerNotes;
  final double finalScore; // e.g. 88.5
  final String status; // 'Menunggu', 'Disetujui', 'Ditolak'
  final String submittedAt;
  final String reviewedAt;
  final List<EvaluationKPIItem> kpiItems;

  const EvaluationModel({
    required this.id,
    required this.cycleId,
    required this.cycleName,
    required this.employeeId,
    required this.employeeName,
    required this.employeePosition,
    required this.employeeDepartment,
    required this.managerId,
    required this.managerName,
    required this.employeeNotes,
    this.managerNotes = '',
    this.finalScore = 0.0,
    required this.status,
    required this.submittedAt,
    this.reviewedAt = '',
    this.kpiItems = const [],
  });

  String get grade {
    if (finalScore >= 90) return 'A (Sangat Memuaskan)';
    if (finalScore >= 80) return 'B (Baik)';
    if (finalScore >= 70) return 'C (Cukup)';
    if (finalScore >= 60) return 'D (Kurang)';
    return 'E (Perlu Perbaikan)';
  }

  EvaluationModel copyWith({
    String? id,
    String? cycleId,
    String? cycleName,
    String? employeeId,
    String? employeeName,
    String? employeePosition,
    String? employeeDepartment,
    String? managerId,
    String? managerName,
    String? employeeNotes,
    String? managerNotes,
    double? finalScore,
    String? status,
    String? submittedAt,
    String? reviewedAt,
    List<EvaluationKPIItem>? kpiItems,
  }) {
    return EvaluationModel(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      cycleName: cycleName ?? this.cycleName,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeePosition: employeePosition ?? this.employeePosition,
      employeeDepartment: employeeDepartment ?? this.employeeDepartment,
      managerId: managerId ?? this.managerId,
      managerName: managerName ?? this.managerName,
      employeeNotes: employeeNotes ?? this.employeeNotes,
      managerNotes: managerNotes ?? this.managerNotes,
      finalScore: finalScore ?? this.finalScore,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      kpiItems: kpiItems ?? this.kpiItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cycleId': cycleId,
      'cycleName': cycleName,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'employeePosition': employeePosition,
      'employeeDepartment': employeeDepartment,
      'managerId': managerId,
      'managerName': managerName,
      'employeeNotes': employeeNotes,
      'managerNotes': managerNotes,
      'finalScore': finalScore,
      'status': status,
      'submittedAt': submittedAt,
      'reviewedAt': reviewedAt,
      'kpiItems': kpiItems.map((e) => e.toJson()).toList(),
    };
  }

  factory EvaluationModel.fromJson(Map<String, dynamic> json) {
    return EvaluationModel(
      id: json['id'] as String? ?? '',
      cycleId: json['cycleId'] as String? ?? '',
      cycleName: json['cycleName'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      employeeName: json['employeeName'] as String? ?? '',
      employeePosition: json['employeePosition'] as String? ?? '',
      employeeDepartment: json['employeeDepartment'] as String? ?? '',
      managerId: json['managerId'] as String? ?? '',
      managerName: json['managerName'] as String? ?? '',
      employeeNotes: json['employeeNotes'] as String? ?? '',
      managerNotes: json['managerNotes'] as String? ?? '',
      finalScore: (json['finalScore'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Menunggu',
      submittedAt: json['submittedAt'] as String? ?? '',
      reviewedAt: json['reviewedAt'] as String? ?? '',
      kpiItems: (json['kpiItems'] as List<dynamic>?)
              ?.map((e) => EvaluationKPIItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

