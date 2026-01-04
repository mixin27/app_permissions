import 'package:flutter/material.dart';

enum AppSnackbarType { success, error, warning, info }

/// Snackbar component
class AppSnackbar {
  /// Show snackbar
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    Color backgroundColor;
    Color textColor;

    switch (type) {
      case AppSnackbarType.success:
        backgroundColor = Colors.green;
        textColor = Colors.white;
        break;
      case AppSnackbarType.error:
        backgroundColor = colorScheme.error;
        textColor = colorScheme.onError;
        break;
      case AppSnackbarType.warning:
        backgroundColor = Colors.orange;
        textColor = Colors.white;
        break;
      case AppSnackbarType.info:
        backgroundColor = colorScheme.inverseSurface;
        textColor = colorScheme.onInverseSurface;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: textColor)),
        backgroundColor: backgroundColor,
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show success message
  static void success(BuildContext context, String message) {
    show(context, message: message, type: AppSnackbarType.success);
  }

  /// Show error message
  static void error(BuildContext context, String message) {
    show(context, message: message, type: AppSnackbarType.error);
  }

  /// Show warning message
  static void warning(BuildContext context, String message) {
    show(context, message: message, type: AppSnackbarType.warning);
  }

  /// Show info message
  static void info(BuildContext context, String message) {
    show(context, message: message, type: AppSnackbarType.info);
  }
}
