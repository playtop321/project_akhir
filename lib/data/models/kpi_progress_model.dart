class KPIProgressModel {
  final String id;
  final String kpiId;
  final String kpiTitle;
  final String employeeId;
  final String employeeName;
  final double previousValue;
  final double newValue;
  final String unit;
  final String notes;
  final String updatedAt;

  const KPIProgressModel({
    required this.id,
    required this.kpiId,
    required this.kpiTitle,
    required this.employeeId,
    required this.employeeName,
    required this.previousValue,
    required this.newValue,
    required this.unit,
    required this.notes,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kpiId': kpiId,
      'kpiTitle': kpiTitle,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'previousValue': previousValue,
      'newValue': newValue,
      'unit': unit,
      'notes': notes,
      'updatedAt': updatedAt,
    };
  }

  factory KPIProgressModel.fromJson(Map<String, dynamic> json) {
    return KPIProgressModel(
      id: json['id'] as String? ?? '',
      kpiId: json['kpiId'] as String? ?? '',
      kpiTitle: json['kpiTitle'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      employeeName: json['employeeName'] as String? ?? '',
      previousValue: (json['previousValue'] as num?)?.toDouble() ?? 0.0,
      newValue: (json['newValue'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '%',
      notes: json['notes'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }
}

