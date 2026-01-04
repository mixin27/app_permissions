/// All permissions that the app might need
enum AppPermission {
  // Notifications

  /// Notifications permission is needed to receive important updates about classes
  notifications,

  // Storage & Files

  /// Storage permission is needed to download and save study materials
  storage,

  /// Photos permission is needed to save photos from camera
  photos,

  /// Videos permission is needed to save videos from camera
  videos,

  // Media

  /// Camera permission is needed to take photos for assignments and profile pictures
  camera,

  /// Microphone permission is needed to record audio notes
  microphone,

  // Location

  /// Location permission
  location,

  /// Always location permission
  locationAlways,

  /// When in use location permission
  locationWhenInUse,

  // Communication

  /// Contacts permission is needed to access contact information
  contacts,

  /// Phone permission is needed to access phone information
  phone,

  // Calendar (for syncing school events)

  /// Calendar permission is needed to access calendar information
  calendar,

  // Sensors (for educational apps)

  /// Sensors permission is needed to access sensor information
  sensors,

  /// Activity recognition permission is needed to access activity information
  activityRecognition,

  // Bluetooth (for nearby device sharing)

  /// Bluetooth permission is needed to access Bluetooth information
  bluetooth,

  /// Bluetooth scan permission is needed to scan for nearby devices
  bluetoothScan,

  /// Bluetooth connect permission is needed to connect to nearby devices
  bluetoothConnect,
}
