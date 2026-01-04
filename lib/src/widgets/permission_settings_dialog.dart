import 'package:flutter/material.dart';

import '../models/app_permission.dart';
import '../services/permission_service.dart';
import '../utils/permission_helpers.dart';

/// Dialog shown when permission is permanently denied
class PermissionSettingsDialog extends StatelessWidget {
  /// Permission that is permanently denied
  final AppPermission permission;

  /// Dialog title
  final String title;

  /// Dialog message
  final String message;

  /// Creates a [PermissionSettingsDialog]
  const PermissionSettingsDialog({
    super.key,
    required this.permission,
    required this.title,
    required this.message,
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
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Icon(
              Icons.settings,
              color: theme.colorScheme.error,
              size: 32.0,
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
              border: Border.all(color: theme.colorScheme.outline, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.touch_app,
                      size: 20.0,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      'Steps to enable:',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                _buildStep(context, '1', 'Tap "Open Settings" below'),
                _buildStep(context, '2', 'Find Permissions section'),
                _buildStep(
                  context,
                  '3',
                  'Enable ${permission.displayName} access',
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            await PermissionService.instance.openAppSettings();
          },
          child: const Text('Open Settings'),
        ),
      ],
    );
  }

  Widget _buildStep(BuildContext context, String number, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
