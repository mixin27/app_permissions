import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../models/app_permission.dart';
import '../models/permission_status.dart';

/// Extension to get permission_handler Permission from [AppPermission]
extension AppPermissionConverter on AppPermission {
  /// Convert [AppPermission] to [Permission]
  ph.Permission toPermissionHandler() {
    switch (this) {
      case AppPermission.notifications:
        return ph.Permission.notification;

      case AppPermission.storage:
        // Android 13+ uses different storage permissions
        if (Platform.isAndroid) {
          // Check Android version - use manageExternalStorage for Android 11+
          // For Android 13+, photos/videos permissions are separate
          return ph.Permission.manageExternalStorage;
        }
        return ph.Permission.storage;

      case AppPermission.photos:
        // Use photos permission on Android 13+ and iOS
        if (Platform.isAndroid) {
          return ph.Permission.photos;
        }
        return ph.Permission.photos;

      case AppPermission.videos:
        // Use videos permission on Android 13+
        if (Platform.isAndroid) {
          return ph.Permission.videos;
        }
        return ph.Permission.videos;

      case AppPermission.camera:
        return ph.Permission.camera;
      case AppPermission.microphone:
        return ph.Permission.microphone;
      case AppPermission.location:
        return ph.Permission.location;
      case AppPermission.locationAlways:
        return ph.Permission.locationAlways;
      case AppPermission.locationWhenInUse:
        return ph.Permission.locationWhenInUse;
      case AppPermission.contacts:
        return ph.Permission.contacts;
      case AppPermission.phone:
        return ph.Permission.phone;
      case AppPermission.calendar:
        return ph.Permission.calendarFullAccess;
      case AppPermission.sensors:
        return ph.Permission.sensors;
      case AppPermission.activityRecognition:
        return ph.Permission.activityRecognition;
      case AppPermission.bluetooth:
        return ph.Permission.bluetooth;
      case AppPermission.bluetoothScan:
        return ph.Permission.bluetoothScan;
      case AppPermission.bluetoothConnect:
        return ph.Permission.bluetoothConnect;
    }
  }

  /// User-friendly display name
  String get displayName {
    switch (this) {
      case AppPermission.notifications:
        return 'Notifications';
      case AppPermission.storage:
        return 'Storage';
      case AppPermission.photos:
        return 'Photos';
      case AppPermission.videos:
        return 'Videos';
      case AppPermission.camera:
        return 'Camera';
      case AppPermission.microphone:
        return 'Microphone';
      case AppPermission.location:
        return 'Location';
      case AppPermission.locationAlways:
        return 'Location (Always)';
      case AppPermission.locationWhenInUse:
        return 'Location (When In Use)';
      case AppPermission.contacts:
        return 'Contacts';
      case AppPermission.phone:
        return 'Phone';
      case AppPermission.calendar:
        return 'Calendar';
      case AppPermission.sensors:
        return 'Sensors';
      case AppPermission.activityRecognition:
        return 'Activity Recognition';
      case AppPermission.bluetooth:
        return 'Bluetooth';
      case AppPermission.bluetoothScan:
        return 'Bluetooth Scan';
      case AppPermission.bluetoothConnect:
        return 'Bluetooth Connect';
    }
  }

  /// Icon representing the permission
  IconData get icon {
    switch (this) {
      case AppPermission.notifications:
        return Icons.notifications;
      case AppPermission.storage:
        return Icons.folder;
      case AppPermission.photos:
        return Icons.photo_library;
      case AppPermission.videos:
        return Icons.video_library;
      case AppPermission.camera:
        return Icons.camera_alt;
      case AppPermission.microphone:
        return Icons.mic;
      case AppPermission.location:
      case AppPermission.locationAlways:
      case AppPermission.locationWhenInUse:
        return Icons.location_on;
      case AppPermission.contacts:
        return Icons.contacts;
      case AppPermission.phone:
        return Icons.phone;
      case AppPermission.calendar:
        return Icons.calendar_today;
      case AppPermission.sensors:
        return Icons.sensors;
      case AppPermission.activityRecognition:
        return Icons.directions_run;
      case AppPermission.bluetooth:
      case AppPermission.bluetoothScan:
      case AppPermission.bluetoothConnect:
        return Icons.bluetooth;
    }
  }

  /// Default rationale for why this permission is needed
  String get defaultRationale {
    switch (this) {
      case AppPermission.notifications:
        return 'Enable notifications to receive important updates about classes, grades, and announcements from your school';
      case AppPermission.storage:
        return 'Storage access is needed to download and save study materials, documents, and assignments';
      case AppPermission.photos:
        return 'Photo access allows you to share images for assignments and projects';
      case AppPermission.videos:
        return 'Video access allows you to record and share videos for assignments';
      case AppPermission.camera:
        return 'Camera access is needed to take photos for assignments, profile pictures, and scanning documents';
      case AppPermission.microphone:
        return 'Microphone access is needed to record audio notes and voice messages';
      case AppPermission.location:
      case AppPermission.locationWhenInUse:
        return 'Location access helps with attendance check-in and tracking school bus location';
      case AppPermission.locationAlways:
        return 'Always-on location access enables automatic attendance tracking and real-time bus location';
      case AppPermission.contacts:
        return 'Contact access makes it easier to find and communicate with classmates and teachers';
      case AppPermission.phone:
        return 'Phone access allows quick calling of school contacts';
      case AppPermission.calendar:
        return 'Calendar access lets us sync your school events and assignment deadlines';
      case AppPermission.sensors:
        return 'Sensor access is used for interactive educational activities';
      case AppPermission.activityRecognition:
        return 'Activity recognition helps track physical education activities';
      case AppPermission.bluetooth:
      case AppPermission.bluetoothScan:
      case AppPermission.bluetoothConnect:
        return 'Bluetooth access enables sharing materials with nearby devices';
    }
  }

  /// Whether this permission is absolutely required for core app functionality
  bool get isRequired {
    return this == AppPermission.storage;
  }

  /// Detailed description of what this permission enables
  String get detailedDescription {
    switch (this) {
      case AppPermission.notifications:
        return 'Receive push notifications for:\n• New assignments and grades\n• Class schedule changes\n• School announcements\n• Message replies';
      case AppPermission.storage:
        return 'Access storage to:\n• Download study materials\n• Save assignments offline\n• Store cached content\n• Export reports';
      case AppPermission.photos:
        return 'Access photos to:\n• Submit photo assignments\n• Share project images\n• Upload profile pictures';
      case AppPermission.videos:
        return 'Access videos to:\n• Submit video projects\n• Record presentations\n• Share educational content';
      case AppPermission.camera:
        return 'Use camera to:\n• Take photos for assignments\n• Scan documents and worksheets\n• Capture experiment results\n• Update profile picture';
      case AppPermission.microphone:
        return 'Use microphone to:\n• Record audio notes\n• Send voice messages\n• Participate in audio lessons\n• Submit oral assignments';
      case AppPermission.location:
      case AppPermission.locationWhenInUse:
        return 'Use location to:\n• Check in to classes\n• Track school bus location\n• Find nearby study groups\n• Location-based attendance';
      case AppPermission.locationAlways:
        return 'Always use location for:\n• Automatic attendance\n• Real-time bus tracking\n• Safety monitoring\n• Geofence alerts';
      case AppPermission.contacts:
        return 'Access contacts to:\n• Find classmates easily\n• Quick contact teachers\n• Share with study groups';
      case AppPermission.phone:
        return 'Access phone to:\n• Call school office\n• Contact teachers\n• Emergency contacts';
      case AppPermission.calendar:
        return 'Access calendar to:\n• Sync class schedules\n• Set assignment reminders\n• Add school events\n• Deadline notifications';
      case AppPermission.sensors:
        return 'Access sensors for:\n• Interactive learning\n• Science experiments\n• Physical education tracking';
      case AppPermission.activityRecognition:
        return 'Recognize activities for:\n• PE class tracking\n• Health monitoring\n• Activity challenges';
      case AppPermission.bluetooth:
      case AppPermission.bluetoothScan:
      case AppPermission.bluetoothConnect:
        return 'Use Bluetooth to:\n• Share files with nearby devices\n• Connect to smart boards\n• Wireless printing';
    }
  }
}

/// Extension to convert from permission_handler [ph.PermissionStatus]
extension PermissionStatusConverter on ph.PermissionStatus {
  /// Convert [ph.PermissionStatus] to [PermissionStatus]
  PermissionStatus toAppPermissionStatus() {
    if (isGranted) return PermissionStatus.granted;
    if (isDenied) return PermissionStatus.denied;
    if (isPermanentlyDenied) return PermissionStatus.permanentlyDenied;
    if (isRestricted) return PermissionStatus.restricted;
    if (isLimited) return PermissionStatus.limited;
    if (isProvisional) return PermissionStatus.provisional;
    return PermissionStatus.notDetermined;
  }
}

/// Extension for permission status checks
extension PermissionStatusHelpers on PermissionStatus {
  /// Whether the permission is granted
  bool get isGranted => this == PermissionStatus.granted;

  /// Whether the permission is denied (but can be requested again)
  bool get isDenied => this == PermissionStatus.denied;

  /// Whether the permission is permanently denied
  bool get isPermanentlyDenied => this == PermissionStatus.permanentlyDenied;

  /// Whether the permission is restricted (iOS parental controls)
  bool get isRestricted => this == PermissionStatus.restricted;

  /// Whether the permission has limited access (iOS limited photos)
  bool get isLimited => this == PermissionStatus.limited;

  /// Whether the permission is provisional (iOS notifications)
  bool get isProvisional => this == PermissionStatus.provisional;

  /// Whether the permission has not been determined yet
  bool get isNotDetermined => this == PermissionStatus.notDetermined;

  /// Whether we can request this permission
  bool get canRequest =>
      this == PermissionStatus.denied ||
      this == PermissionStatus.notDetermined ||
      this == PermissionStatus.limited;

  /// Whether we should navigate to settings
  bool get shouldNavigateToSettings =>
      this == PermissionStatus.permanentlyDenied ||
      this == PermissionStatus.restricted;

  /// User-friendly status text
  String get displayText {
    switch (this) {
      case PermissionStatus.granted:
        return 'Allowed';
      case PermissionStatus.denied:
        return 'Denied';
      case PermissionStatus.permanentlyDenied:
        return 'Permanently Denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      case PermissionStatus.limited:
        return 'Limited Access';
      case PermissionStatus.provisional:
        return 'Provisional';
      case PermissionStatus.notDetermined:
        return 'Not Requested';
    }
  }

  /// Color representing the status
  String get colorHex {
    switch (this) {
      case PermissionStatus.granted:
        return '#4CAF50'; // Green
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        return '#8BC34A'; // Light green
      case PermissionStatus.denied:
      case PermissionStatus.notDetermined:
        return '#FF9800'; // Orange
      case PermissionStatus.permanentlyDenied:
      case PermissionStatus.restricted:
        return '#F44336'; // Red
    }
  }
}
