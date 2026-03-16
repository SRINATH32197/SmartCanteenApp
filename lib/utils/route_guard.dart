import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';

/// Route guard to protect admin-only routes
class RouteGuard {
  /// Check if user has permission to access admin routes
  static bool canAccessAdminRoutes(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isAdmin;
  }

  /// Check if user has permission to access staff routes
  static bool canAccessStaffRoutes(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isStaff || authProvider.isAdmin;
  }

  /// Navigate to route with permission check
  static Future<T?> navigateWithGuard<T>({
    required BuildContext context,
    required Widget destination,
    required UserRole requiredRole,
  }) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Check if user is authenticated
    if (!authProvider.isAuthenticated) {
      _showUnauthorizedDialog(context, 'Please login to continue');
      return null;
    }

    // Check role permission
    final hasPermission = _checkRolePermission(
      authProvider.userRole,
      requiredRole,
    );

    if (!hasPermission) {
      _showForbiddenDialog(context);
      return null;
    }

    // Navigate to destination
    return Navigator.push<T>(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  /// Check if user role has permission for required role
  static bool _checkRolePermission(UserRole? userRole, UserRole requiredRole) {
    if (userRole == null) return false;

    // Admin has access to everything
    if (userRole == UserRole.admin) return true;

    // Staff has access to staff and student routes
    if (userRole == UserRole.staff && requiredRole != UserRole.admin) {
      return true;
    }

    // Student only has access to student routes
    if (userRole == UserRole.student && requiredRole == UserRole.student) {
      return true;
    }

    return false;
  }

  /// Show unauthorized dialog (401)
  static void _showUnauthorizedDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unauthorized'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show forbidden dialog (403)
  static void _showForbiddenDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Access Denied'),
        content: const Text(
          'You do not have permission to access this feature.\n\n'
          'This feature is restricted to administrators only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Wrapper widget for route protection
  static Widget protectedRoute({
    required BuildContext context,
    required Widget child,
    required UserRole requiredRole,
    Widget? fallback,
  }) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (!authProvider.isAuthenticated) {
      return fallback ?? const _UnauthorizedScreen();
    }

    final hasPermission = _checkRolePermission(
      authProvider.userRole,
      requiredRole,
    );

    if (!hasPermission) {
      return fallback ?? const _ForbiddenScreen();
    }

    return child;
  }
}

/// Unauthorized screen (401)
class _UnauthorizedScreen extends StatelessWidget {
  const _UnauthorizedScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Unauthorized',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Please login to continue'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/login'),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forbidden screen (403)
class _ForbiddenScreen extends StatelessWidget {
  const _ForbiddenScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.block, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Access Denied',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'You do not have permission to access this feature',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
