import '../utils/permission_helpers.dart';
import 'app_permission.dart';
import 'permission_status.dart';

/// Result of a permission request
class PermissionResult {
  /// Permission that was requested
  final AppPermission permission;

  /// Permission status
  final PermissionStatus status;

  /// Whether the permission was requested
  final bool wasRequested;

  /// Whether the user interacted with the permission request
  final bool userInteracted;

  /// Create a new instance of [PermissionResult]
  const PermissionResult({
    required this.permission,
    required this.status,
    this.wasRequested = false,
    this.userInteracted = false,
  });

  /// Whether the permission was granted
  bool get isGranted => status.isGranted;

  /// Whether the permission was denied
  bool get isDenied => status.isDenied;

  /// Whether the permission is permanently denied
  bool get isPermanentlyDenied => status.isPermanentlyDenied;

  @override
  String toString() {
    return 'PermissionResult(permission: $permission, status: $status, '
        'wasRequested: $wasRequested, userInteracted: $userInteracted)';
  }
}
