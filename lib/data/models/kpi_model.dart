class KPIModel {
  final String id;
  final String title;
  final String description;
  final double targetValue;
  final double currentValue;
  final String unit;
  final double weight; // e.g. 25%
  final String cycleId;
  final String cycleName;
  final String department;
  final String assignedToEmployeeId;
  final String assignedToName;
  final String assignedToPosition;
  final String status; // 'Belum Dimulai', 'Dalam Proses', 'Selesai'
  final String dueDate;

  const KPIModel({
    required this.id,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.weight,
    required this.cycleId,
    required this.cycleName,
    required this.department,
    required this.assignedToEmployeeId,
    required this.assignedToName,
    required this.assignedToPosition,
    required this.status,
    required this.dueDate,
  });

  double get progressPercentage {
    if (targetValue <= 0) return 0.0;
    final progress = (currentValue / targetValue) * 100.0;
    return progress.clamp(0.0, 100.0);
  }

  bool get isCompleted => status == 'Selesai' || currentValue >= targetValue;

  KPIModel copyWith({
    String? id,
    String? title,
    String? description,
    double? targetValue,
    double? currentValue,
    String? unit,
    double? weight,
    String? cycleId,
    String? cycleName,
    String? department,
    String? assignedToEmployeeId,
    String? assignedToName,
    String? assignedToPosition,
    String? status,
    String? dueDate,
  }) {
    return KPIModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      weight: weight ?? this.weight,
      cycleId: cycleId ?? this.cycleId,
      cycleName: cycleName ?? this.cycleName,
      department: department ?? this.department,
      assignedToEmployeeId: assignedToEmployeeId ?? this.assignedToEmployeeId,
      assignedToName: assignedToName ?? this.assignedToName,
      assignedToPosition: assignedToPosition ?? this.assignedToPosition,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'weight': weight,
      'cycleId': cycleId,
      'cycleName': cycleName,
      'department': department,
      'assignedToEmployeeId': assignedToEmployeeId,
      'assignedToName': assignedToName,
      'assignedToPosition': assignedToPosition,
      'status': status,
      'dueDate': dueDate,
    };
  }

  factory KPIModel.fromJson(Map<String, dynamic> json) {
    return KPIModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      targetValue: (json['targetValue'] as num?)?.toDouble() ?? 100.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '%',
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      cycleId: json['cycleId'] as String? ?? '',
      cycleName: json['cycleName'] as String? ?? '',
      department: json['department'] as String? ?? '',
      assignedToEmployeeId: json['assignedToEmployeeId'] as String? ?? '',
      assignedToName: json['assignedToName'] as String? ?? '',
      assignedToPosition: json['assignedToPosition'] as String? ?? '',
      status: json['status'] as String? ?? 'Belum Dimulai',
      dueDate: json['dueDate'] as String? ?? '',
    );
  }
}

