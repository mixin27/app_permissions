import 'app_permission.dart';

/// Group of related permissions
class PermissionGroup {
  /// Group name
  final String name;

  /// List of permissions in the group
  final List<AppPermission> permissions;

  /// Group title
  final String title;

  /// Group description
  final String description;

  /// Group icon
  final String icon;

  /// Whether the group is required
  final bool isRequired;

  /// Create a new instance of [PermissionGroup]
  const PermissionGroup({
    required this.name,
    required this.permissions,
    required this.title,
    required this.description,
    required this.icon,
    this.isRequired = false,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PermissionGroup && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}
