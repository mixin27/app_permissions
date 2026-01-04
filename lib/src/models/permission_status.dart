/// Status of a permission request
enum PermissionStatus {
  /// Permission granted
  granted,

  /// Permission denied (can ask again)
  denied,

  /// Permission denied forever (need to go to settings)
  permanentlyDenied,

  /// iOS: Parental controls or device restrictions
  restricted,

  /// iOS: Limited access (e.g., limited photo library)
  limited,

  /// iOS: Provisional notification permission
  provisional,

  /// Permission not requested yet
  notDetermined,
}
