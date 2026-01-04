import 'package:flutter/widgets.dart';

import '../models/app_permission.dart';
import '../models/permission_request.dart';
import '../services/permission_service.dart';
import 'permission_helpers.dart';

/// Extension on [BuildContext] to provide permission-related functionality
extension PermissionContext on BuildContext {
  /// Get the [PermissionService] instance
  PermissionService get permissions => PermissionService.instance;

  /// Check if a permission is granted
  Future<bool> hasPermission(AppPermission permission) async {
    final status = await permissions.checkPermission(permission);
    return status.isGranted;
  }

  /// Request a permission with a rationale dialog
  Future<bool> requestPermission(
    AppPermission permission, {
    String? rationale,
  }) async {
    final result = await permissions.requestWithRationale(
      this,
      PermissionRequest(
        permission: permission,
        title: '${permission.displayName} Permission Required',
        message: rationale ?? permission.defaultRationale,
        showRationale: true,
      ),
    );
    return result.isGranted;
  }
}
