class EmployeeModel {
  final String id;
  final String nip;
  final String name;
  final String email;
  final String position;
  final String department;
  final String managerId;
  final String status; // 'Aktif', 'Cuti', 'Nonaktif'
  final String joinDate;
  final String avatarUrl;
  final double performanceScore;
  final String phone;
  final String address;

  const EmployeeModel({
    required this.id,
    required this.nip,
    required this.name,
    required this.email,
    required this.position,
    required this.department,
    required this.managerId,
    required this.status,
    required this.joinDate,
    required this.avatarUrl,
    required this.performanceScore,
    this.phone = '',
    this.address = '',
  });

  EmployeeModel copyWith({
    String? id,
    String? nip,
    String? name,
    String? email,
    String? position,
    String? department,
    String? managerId,
    String? status,
    String? joinDate,
    String? avatarUrl,
    double? performanceScore,
    String? phone,
    String? address,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      nip: nip ?? this.nip,
      name: name ?? this.name,
      email: email ?? this.email,
      position: position ?? this.position,
      department: department ?? this.department,
      managerId: managerId ?? this.managerId,
      status: status ?? this.status,
      joinDate: joinDate ?? this.joinDate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      performanceScore: performanceScore ?? this.performanceScore,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nip': nip,
      'name': name,
      'email': email,
      'position': position,
      'department': department,
      'managerId': managerId,
      'status': status,
      'joinDate': joinDate,
      'avatarUrl': avatarUrl,
      'performanceScore': performanceScore,
      'phone': phone,
      'address': address,
    };
  }

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] as String? ?? '',
      nip: json['nip'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      position: json['position'] as String? ?? '',
      department: json['department'] as String? ?? '',
      managerId: json['managerId'] as String? ?? '',
      status: json['status'] as String? ?? 'Aktif',
      joinDate: json['joinDate'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      performanceScore: (json['performanceScore'] as num?)?.toDouble() ?? 0.0,
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
    );
  }
}

