/// Permission messages
class PermissionMessages {
  PermissionMessages._();

  /// Rationale messages
  static const Map<String, String> rationaleMessages = {
    'camera':
        'Camera access is needed to take photos for assignments and profile pictures',
    'microphone': 'Microphone access is needed to record audio notes',
    'storage': 'Storage access is needed to download and save study materials',
    'notifications':
        'Enable notifications to receive important updates about classes',
    'location': 'Location access helps with attendance check-in',
  };

  /// Denied messages
  static const Map<String, String> deniedMessages = {
    'camera': 'Camera permission was denied. You can enable it in Settings.',
    'microphone':
        'Microphone permission was denied. You can enable it in Settings.',
    'storage': 'Storage permission was denied. You can enable it in Settings.',
    'notifications':
        'Notification permission was denied. You can enable it in Settings.',
    'location':
        'Location permission was denied. You can enable it in Settings.',
  };

  /// Get rationale message for a permission
  static String getRationale(String permissionName) {
    return rationaleMessages[permissionName] ??
        'This permission is needed for the app to function properly';
  }

  /// Get denied message for a permission
  static String getDeniedMessage(String permissionName) {
    return deniedMessages[permissionName] ??
        'Permission was denied. You can enable it in Settings.';
  }
}
