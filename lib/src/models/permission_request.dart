import 'app_permission.dart';

/// Configuration for requesting a permission
class PermissionRequest {
  /// Permission to request
  final AppPermission permission;

  /// Title of the permission request
  final String title;

  /// Message of the permission request
  final String message;

  /// Positive button text of the permission request
  final String? positiveButtonText;

  /// Negative button text of the permission request
  final String? negativeButtonText;

  /// Whether to show rationale of the permission request
  final bool showRationale;

  /// Create a new instance of [PermissionRequest]
  const PermissionRequest({
    required this.permission,
    required this.title,
    required this.message,
    this.positiveButtonText,
    this.negativeButtonText,
    this.showRationale = true,
  });

  /// Copy the permission request with new values
  PermissionRequest copyWith({
    AppPermission? permission,
    String? title,
    String? message,
    String? positiveButtonText,
    String? negativeButtonText,
    bool? showRationale,
  }) {
    return PermissionRequest(
      permission: permission ?? this.permission,
      title: title ?? this.title,
      message: message ?? this.message,
      positiveButtonText: positiveButtonText ?? this.positiveButtonText,
      negativeButtonText: negativeButtonText ?? this.negativeButtonText,
      showRationale: showRationale ?? this.showRationale,
    );
  }
}
