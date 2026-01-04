import 'dart:io';

import '../models/app_permission.dart';
import '../models/permission_group.dart';

/// Pre-defined permission groups for common LMS features
class PermissionGroups {
  PermissionGroups._();

  /// Media permissions (camera + microphone + photos)
  static PermissionGroup get media => const PermissionGroup(
    name: 'media',
    permissions: [
      AppPermission.camera,
      AppPermission.microphone,
      AppPermission.photos,
    ],
    title: 'Media Access',
    description:
        'Allow access to camera, microphone, and photos for assignments and projects',
    icon: 'camera',
    isRequired: false,
  );

  /// Storage permissions (storage + photos + videos)
  static PermissionGroup get storage {
    // Different permissions for different Android versions
    if (Platform.isAndroid) {
      return const PermissionGroup(
        name: 'storage',
        permissions: [
          AppPermission.photos, // Android 13+
          AppPermission.videos, // Android 13+
          AppPermission.storage, // Fallback for older Android
        ],
        title: 'Storage Access',
        description: 'Allow access to save and download study materials',
        icon: 'folder',
        isRequired: true,
      );
    }

    return const PermissionGroup(
      name: 'storage',
      permissions: [
        AppPermission.storage,
        AppPermission.photos,
        AppPermission.videos,
      ],
      title: 'Storage Access',
      description: 'Allow access to save and download study materials',
      icon: 'folder',
      isRequired: true,
    );
  }

  /// Notification permissions
  static PermissionGroup get notifications => const PermissionGroup(
    name: 'notifications',
    permissions: [AppPermission.notifications],
    title: 'Notifications',
    description:
        'Receive important updates about classes, grades, and announcements',
    icon: 'notifications',
    isRequired: false,
  );

  /// Location permissions (for attendance, bus tracking)
  static PermissionGroup get location => const PermissionGroup(
    name: 'location',
    permissions: [AppPermission.locationWhenInUse],
    title: 'Location Access',
    description: 'Check in to classes and track school bus location',
    icon: 'location',
    isRequired: false,
  );

  /// Communication permissions (contacts + phone)
  static PermissionGroup get communication => const PermissionGroup(
    name: 'communication',
    permissions: [AppPermission.contacts, AppPermission.phone],
    title: 'Communication Access',
    description: 'Easily contact teachers and classmates',
    icon: 'phone',
    isRequired: false,
  );

  /// Calendar permissions
  static PermissionGroup get calendar => const PermissionGroup(
    name: 'calendar',
    permissions: [AppPermission.calendar],
    title: 'Calendar Access',
    description: 'Sync school events and assignment deadlines',
    icon: 'calendar',
    isRequired: false,
  );

  /// Bluetooth permissions
  static PermissionGroup get bluetooth => const PermissionGroup(
    name: 'bluetooth',
    permissions: [
      AppPermission.bluetooth,
      AppPermission.bluetoothScan,
      AppPermission.bluetoothConnect,
    ],
    title: 'Bluetooth Access',
    description: 'Share materials with nearby devices',
    icon: 'bluetooth',
    isRequired: false,
  );

  /// Get all permission groups
  static List<PermissionGroup> get all => [
    media,
    storage,
    notifications,
    location,
    communication,
    calendar,
    bluetooth,
  ];

  /// Get only required permission groups
  static List<PermissionGroup> get required =>
      all.where((g) => g.isRequired).toList();

  /// Get optional permission groups
  static List<PermissionGroup> get optional =>
      all.where((g) => !g.isRequired).toList();

  /// Get permission group by name
  static PermissionGroup? getByName(String name) {
    try {
      return all.firstWhere((g) => g.name == name);
    } catch (e) {
      return null;
    }
  }
}
