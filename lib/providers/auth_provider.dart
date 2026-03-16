import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  String? _errorMessage;

  // Getters
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isStaff => _currentUser?.isStaff ?? false;
  bool get isStudent => _currentUser?.isStudent ?? false;
  User? get currentUser => _currentUser;
  String? get userId => _currentUser?.userId;
  String? get userName => _currentUser?.name;
  String? get errorMessage => _errorMessage;
  UserRole? get userRole => _currentUser?.role;

  /// Mock user database (in production, this would be a backend API)
  final Map<String, Map<String, dynamic>> _mockUserDatabase = {
    '22sd112': {
      'userId': 'USR001',
      'name': 'Student User',
      'collegeId': '22sd112',
      'phone': '+91 9876543210',
      'role': 'student',
      'password': 'sTudent123',
      'isActive': true,
      'createdAt': DateTime.now()
          .subtract(const Duration(days: 30))
          .toIso8601String(),
    },
    'admin001': {
      'userId': 'ADM001',
      'name': 'Admin User',
      'collegeId': 'admin001',
      'phone': '+91 9876543211',
      'role': 'admin',
      'password': 'admin123',
      'isActive': true,
      'createdAt': DateTime.now()
          .subtract(const Duration(days: 365))
          .toIso8601String(),
    },
    'staff001': {
      'userId': 'STF001',
      'name': 'Staff User',
      'collegeId': 'staff001',
      'phone': '+91 9876543212',
      'role': 'staff',
      'password': 'staff123',
      'isActive': true,
      'createdAt': DateTime.now()
          .subtract(const Duration(days: 180))
          .toIso8601String(),
    },
  };

  /// Login with college ID and password
  Future<bool> loginWithCollegeId(String collegeId, String password) async {
    _errorMessage = null;

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Check if user exists
    if (!_mockUserDatabase.containsKey(collegeId)) {
      _errorMessage = 'Invalid college ID or password';
      notifyListeners();
      return false;
    }

    final userData = _mockUserDatabase[collegeId]!;

    // Verify password
    if (userData['password'] != password) {
      _errorMessage = 'Invalid college ID or password';
      notifyListeners();
      return false;
    }

    // Check if user is active
    if (!(userData['isActive'] as bool)) {
      _errorMessage = 'Account has been disabled. Contact admin.';
      notifyListeners();
      return false;
    }

    // Create user object
    _currentUser = User.fromJson({
      ...userData,
      'lastLogin': DateTime.now().toIso8601String(),
    });

    notifyListeners();
    return true;
  }

  /// Logout current user
  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Check if user has permission for admin actions
  bool hasAdminPermission() {
    return _currentUser?.isAdmin ?? false;
  }

  /// Check if user has permission for staff actions
  bool hasStaffPermission() {
    return _currentUser?.isStaff ?? false || hasAdminPermission();
  }

  /// Get user by ID (admin only)
  User? getUserById(String userId) {
    if (!hasAdminPermission()) return null;

    // In production, this would fetch from backend
    final entry = _mockUserDatabase.entries.firstWhere(
      (entry) => entry.value['userId'] == userId,
      orElse: () => MapEntry('', {}),
    );

    if (entry.key.isEmpty) return null;

    return User.fromJson(entry.value);
  }

  /// Get all users (admin only)
  List<User> getAllUsers() {
    if (!hasAdminPermission()) return [];

    return _mockUserDatabase.values.map((userData) {
      return User.fromJson(userData);
    }).toList();
  }

  /// Disable user account (admin only)
  Future<bool> disableUser(String userId) async {
    if (!hasAdminPermission()) return false;

    // In production, this would call backend API
    await Future.delayed(const Duration(milliseconds: 500));

    final entry = _mockUserDatabase.entries.firstWhere(
      (entry) => entry.value['userId'] == userId,
      orElse: () => MapEntry('', {}),
    );

    if (entry.key.isNotEmpty) {
      _mockUserDatabase[entry.key]!['isActive'] = false;
      notifyListeners();
      return true;
    }

    return false;
  }

  /// Enable user account (admin only)
  Future<bool> enableUser(String userId) async {
    if (!hasAdminPermission()) return false;

    // In production, this would call backend API
    await Future.delayed(const Duration(milliseconds: 500));

    final entry = _mockUserDatabase.entries.firstWhere(
      (entry) => entry.value['userId'] == userId,
      orElse: () => MapEntry('', {}),
    );

    if (entry.key.isNotEmpty) {
      _mockUserDatabase[entry.key]!['isActive'] = true;
      notifyListeners();
      return true;
    }

    return false;
  }

  /// Change user role (admin only)
  Future<bool> changeUserRole(String userId, UserRole newRole) async {
    if (!hasAdminPermission()) return false;

    // In production, this would call backend API
    await Future.delayed(const Duration(milliseconds: 500));

    final entry = _mockUserDatabase.entries.firstWhere(
      (entry) => entry.value['userId'] == userId,
      orElse: () => MapEntry('', {}),
    );

    if (entry.key.isNotEmpty) {
      _mockUserDatabase[entry.key]!['role'] = newRole.name;
      notifyListeners();
      return true;
    }

    return false;
  }
}
