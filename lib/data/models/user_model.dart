enum UserRole {
  hrd,
  manager,
  employee;

  String get displayName {
    switch (this) {
      case UserRole.hrd:
        return 'HRD';
      case UserRole.manager:
        return 'Manager';
      case UserRole.employee:
        return 'Karyawan';
    }
  }

  static UserRole fromString(String? role) {
    switch (role?.toLowerCase()) {
      case 'hrd':
        return UserRole.hrd;
      case 'manager':
        return UserRole.manager;
      case 'employee':
      case 'karyawan':
      default:
        return UserRole.employee;
    }
  }
}

class UserModel {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String position;
  final String department;
  final String avatarUrl;
  final String phone;
  final String bio;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.position,
    required this.department,
    required this.avatarUrl,
    this.phone = '',
    this.bio = '',
  });

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    String? position,
    String? department,
    String? avatarUrl,
    String? phone,
    String? bio,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      position: position ?? this.position,
      department: department ?? this.department,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.name,
      'position': position,
      'department': department,
      'avatarUrl': avatarUrl,
      'phone': phone,
      'bio': bio,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String?),
      position: json['position'] as String? ?? '',
      department: json['department'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
    );
  }
}

