import 'package:flutter/material.dart';

import '../models/app_permission.dart';
import '../utils/permission_helpers.dart';

/// Dialog that shows rationale before requesting permission
class PermissionRequestDialog extends StatelessWidget {
  /// Permission to request
  final AppPermission permission;

  /// Dialog title
  final String title;

  /// Dialog message
  final String message;

  /// Positive button text
  final String? positiveButtonText;

  /// Negative button text
  final String? negativeButtonText;

  /// Callback when permission is granted
  final VoidCallback onAllow;

  /// Callback when permission is denied
  final VoidCallback onDeny;

  /// Creates a permission request dialog
  const PermissionRequestDialog({
    super.key,
    required this.permission,
    required this.title,
    required this.message,
    this.positiveButtonText,
    this.negativeButtonText,
    required this.onAllow,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Icon(
              permission.icon,
              color: theme.colorScheme.primary,
              size: 24.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 24.0,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'You can change this permission anytime in Settings',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onDeny,
          child: Text(negativeButtonText ?? 'Not Now'),
        ),
        ElevatedButton(
          onPressed: onAllow,
          child: Text(positiveButtonText ?? 'Allow'),
        ),
      ],
    );
  }
}
