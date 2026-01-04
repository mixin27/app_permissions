import '../utils/permission_helpers.dart';
import 'app_permission.dart';
import 'permission_status.dart';

/// Complete state of a permission including status and metadata
class PermissionState {
  /// Permission that is being tracked
  final AppPermission permission;

  /// Permission status
  final PermissionStatus status;

  /// Last time the permission was checked
  final DateTime lastChecked;

  /// Last time the permission was requested
  final DateTime? lastRequested;

  /// Number of times the permission was requested
  final int requestCount;

  /// Whether we should show rationale before requesting
  final bool shouldShowRationale;

  /// Create a new instance of [PermissionState]
  const PermissionState({
    required this.permission,
    required this.status,
    required this.lastChecked,
    this.lastRequested,
    this.requestCount = 0,
    this.shouldShowRationale = false,
  });

  /// Whether the permission is granted
  bool get isGranted => status.isGranted;

  /// Whether the permission is denied
  bool get isDenied => status.isDenied;

  /// Whether the permission is permanently denied
  bool get isPermanentlyDenied => status.isPermanentlyDenied;

  /// Whether we can request this permission
  bool get canRequest => status.canRequest;

  /// Whether we should show settings dialog
  bool get shouldNavigateToSettings => status.shouldNavigateToSettings;

  /// Whether this permission has been requested before
  bool get hasBeenRequested => requestCount > 0;

  /// Whether we should show educational UI before requesting
  bool get shouldShowEducation => requestCount == 0;

  /// Copy the permission state with new values
  PermissionState copyWith({
    AppPermission? permission,
    PermissionStatus? status,
    DateTime? lastChecked,
    DateTime? lastRequested,
    int? requestCount,
    bool? shouldShowRationale,
  }) {
    return PermissionState(
      permission: permission ?? this.permission,
      status: status ?? this.status,
      lastChecked: lastChecked ?? this.lastChecked,
      lastRequested: lastRequested ?? this.lastRequested,
      requestCount: requestCount ?? this.requestCount,
      shouldShowRationale: shouldShowRationale ?? this.shouldShowRationale,
    );
  }

  /// Converts the permission state to a JSON object
  Map<String, dynamic> toJson() {
    return {
      'permission': permission.name,
      'status': status.name,
      'lastChecked': lastChecked.toIso8601String(),
      'lastRequested': lastRequested?.toIso8601String(),
      'requestCount': requestCount,
      'shouldShowRationale': shouldShowRationale,
    };
  }

  /// Creates a permission state from a JSON object
  factory PermissionState.fromJson(
    Map<String, dynamic> json,
    AppPermission permission,
  ) {
    return PermissionState(
      permission: permission,
      status: PermissionStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => PermissionStatus.notDetermined,
      ),
      lastChecked: DateTime.parse(json['lastChecked']),
      lastRequested: json['lastRequested'] != null
          ? DateTime.parse(json['lastRequested'])
          : null,
      requestCount: json['requestCount'] ?? 0,
      shouldShowRationale: json['shouldShowRationale'] ?? false,
    );
  }

  @override
  String toString() {
    return 'PermissionState(permission: $permission, status: $status, '
        'requestCount: $requestCount, canRequest: $canRequest)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PermissionState &&
        other.permission == permission &&
        other.status == status &&
        other.requestCount == requestCount;
  }

  @override
  int get hashCode {
    return Object.hash(permission, status, requestCount);
  }
}
