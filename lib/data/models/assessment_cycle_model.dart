class AssessmentCycleModel {
  final String id;
  final String name;
  final String startDate;
  final String endDate;
  final String status; // 'Aktif', 'Selesai', 'Draft'
  final String description;

  const AssessmentCycleModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.description = '',
  });

  bool get isActive => status == 'Aktif';

  AssessmentCycleModel copyWith({
    String? id,
    String? name,
    String? startDate,
    String? endDate,
    String? status,
    String? description,
  }) {
    return AssessmentCycleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'status': status,
      'description': description,
    };
  }

  factory AssessmentCycleModel.fromJson(Map<String, dynamic> json) {
    return AssessmentCycleModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      status: json['status'] as String? ?? 'Draft',
      description: json['description'] as String? ?? '',
    );
  }
}

