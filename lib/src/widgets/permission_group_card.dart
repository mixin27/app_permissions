import 'package:flutter/material.dart';

import '../models/permission_group.dart';
import '../services/permission_service.dart';
import 'loading_indicator.dart';

/// Permission group card
class PermissionGroupCard extends StatefulWidget {
  /// Permission group
  final PermissionGroup group;

  /// Callback when permission group is toggled
  final VoidCallback? onToggle;

  /// Create a [PermissionGroupCard]
  const PermissionGroupCard({super.key, required this.group, this.onToggle});

  @override
  State<PermissionGroupCard> createState() => _PermissionGroupCardState();
}

class _PermissionGroupCardState extends State<PermissionGroupCard>
    with WidgetsBindingObserver {
  bool _isGranted = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Refresh permissions when app resumes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // User came back from settings - recheck permissions
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final hasAll = await PermissionService.instance.hasAllPermissions(
        widget.group.permissions,
      );

      // Check mounted after async
      if (mounted) {
        setState(() {
          _isGranted = hasAll;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error checking permissions: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _togglePermissions() async {
    if (_isGranted) {
      // Can't revoke from app - show settings dialog
      if (!mounted) return;

      final shouldOpenSettings = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Permission Management'),
          content: Text(
            'To revoke ${widget.group.title} permissions, please go to '
            'Settings > Apps > Permissions.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );

      if (shouldOpenSettings == true) {
        await PermissionService.instance.openAppSettings();
        // Will auto-refresh when user comes back
      }
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final results = await PermissionService.instance.requestGroup(
        widget.group,
        context: context,
      );

      final allGranted = results.values.every((r) => r.isGranted);

      if (mounted) {
        setState(() {
          _isGranted = allGranted;
          _isLoading = false;
        });
        widget.onToggle?.call();
      }
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.all(8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: _isGranted
                    ? Colors.green.shade100
                    : theme.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Icon(
                _getIconForGroup(),
                color: _isGranted ? Colors.green : theme.colorScheme.primary,
                size: 32.0,
              ),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.group.title,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (widget.group.isRequired) ...[
                        const SizedBox(width: 4.0),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4.0,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Text(
                            'REQUIRED',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    widget.group.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  // Show permission count
                  const SizedBox(height: 4.0),
                  Text(
                    '${widget.group.permissions.length} permission${widget.group.permissions.length > 1 ? 's' : ''}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _isGranted
                          ? Colors.green
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8.0),
            if (_isLoading)
              const SizedBox(width: 24, height: 24, child: LoadingIndicator())
            else
              Switch(value: _isGranted, onChanged: (_) => _togglePermissions()),
          ],
        ),
      ),
    );
  }

  IconData _getIconForGroup() {
    switch (widget.group.name) {
      case 'media':
        return Icons.camera_alt;
      case 'storage':
        return Icons.folder;
      case 'notifications':
        return Icons.notifications;
      case 'location':
        return Icons.location_on;
      case 'communication':
        return Icons.phone;
      case 'calendar':
        return Icons.calendar_today;
      case 'bluetooth':
        return Icons.bluetooth;
      default:
        return Icons.settings;
    }
  }
}
