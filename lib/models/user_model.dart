/// User roles in the system
enum UserRole {
  student,
  staff,
  admin;

  String get displayName {
    switch (this) {
      case UserRole.student:
        return 'Student';
      case UserRole.staff:
        return 'Staff';
      case UserRole.admin:
        return 'Admin';
    }
  }

  bool get isAdmin => this == UserRole.admin;
  bool get isStaff => this == UserRole.staff;
  bool get isStudent => this == UserRole.student;
}

/// Unified user model for all account types
class User {
  final String userId;
  final String name;
  final String collegeId;
  final String phone;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;

  User({
    required this.userId,
    required this.name,
    required this.collegeId,
    required this.phone,
    required this.role,
    this.isActive = true,
    required this.createdAt,
    this.lastLogin,
  });

  /// Check if user has admin privileges
  bool get isAdmin => role.isAdmin;

  /// Check if user has staff privileges
  bool get isStaff => role.isStaff;

  /// Check if user is a student
  bool get isStudent => role.isStudent;

  /// Generate email from college ID (for backward compatibility)
  String get email => '$collegeId@college.edu';

  /// Create user from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] as String,
      name: json['name'] as String,
      collegeId: json['collegeId'] as String,
      phone: json['phone'] as String,
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.student,
      ),
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'] as String)
          : null,
    );
  }

  /// Convert user to JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'collegeId': collegeId,
      'phone': phone,
      'role': role.name,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  User copyWith({
    String? userId,
    String? name,
    String? collegeId,
    String? phone,
    UserRole? role,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return User(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      collegeId: collegeId ?? this.collegeId,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  String toString() {
    return 'User(userId: $userId, name: $name, role: ${role.displayName})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is User && other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}
