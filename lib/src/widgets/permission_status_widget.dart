import 'package:flutter/material.dart';

import '../models/app_permission.dart';
import '../models/permission_status.dart';
import '../services/permission_service.dart';
import '../utils/permission_helpers.dart';
import 'loading_indicator.dart';
import 'shimmer_widget.dart';

/// Shows current permission status with action button
class PermissionStatusWidget extends StatefulWidget {
  /// Permission to show status for
  final AppPermission permission;

  /// Title to display
  final String? title;

  /// Description to display
  final String? description;

  /// Whether to show action button
  final bool showActionButton;

  /// Creates a [PermissionStatusWidget]
  const PermissionStatusWidget({
    super.key,
    required this.permission,
    this.title,
    this.description,
    this.showActionButton = true,
  });

  @override
  State<PermissionStatusWidget> createState() => _PermissionStatusWidgetState();
}

class _PermissionStatusWidgetState extends State<PermissionStatusWidget>
    with WidgetsBindingObserver {
  PermissionStatus? _status;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Refresh status when app resumes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // User came back from settings - reload status
      _loadStatus();
    }
  }

  Future<void> _loadStatus() async {
    if (!mounted) return;

    try {
      // Force refresh from system instead of cache
      await PermissionService.instance.refreshPermissionState(
        widget.permission,
      );

      final status = await PermissionService.instance.checkPermission(
        widget.permission,
      );

      // Check mounted after async
      if (mounted) {
        setState(() => _status = status);
      }
    } catch (e) {
      debugPrint('Error loading permission status: $e');
    }
  }

  Future<void> _handleAction() async {
    if (_status == null || !mounted) return;

    setState(() => _isLoading = true);

    try {
      if (_status!.shouldNavigateToSettings) {
        await PermissionService.instance.openAppSettings();
        // Status will auto-refresh when user comes back
      } else {
        final result = await PermissionService.instance.requestPermission(
          widget.permission,
        );
        if (mounted) {
          setState(() => _status = result.status);
        }
      }
    } catch (e) {
      debugPrint('Error handling permission action: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_status == null) {
      return const ShimmerWidget(
        child: SizedBox(height: 80, width: double.infinity),
      );
    }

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
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: _getStatusColor(theme).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Icon(
                widget.permission.icon,
                color: _getStatusColor(theme),
                size: 32.0,
              ),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title ?? widget.permission.displayName,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _getStatusColor(theme),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      Text(
                        _status!.displayText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _getStatusColor(theme),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (widget.description != null) ...[
                    const SizedBox(height: 4.0),
                    Text(
                      widget.description!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.showActionButton && !_status!.isGranted) ...[
              const SizedBox(width: 8.0),
              if (_isLoading)
                const SizedBox(width: 24, height: 24, child: LoadingIndicator())
              else
                IconButton(
                  onPressed: _handleAction,
                  icon: Icon(
                    _status!.shouldNavigateToSettings
                        ? Icons.settings
                        : Icons.check_circle_outline,
                  ),
                  tooltip: _status!.shouldNavigateToSettings
                      ? 'Open Settings'
                      : 'Enable',
                ),
            ] else if (_status!.isGranted) ...[
              // Show checkmark when granted
              const SizedBox(width: 8.0),
              Icon(Icons.check_circle, color: Colors.green, size: 24.0),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ThemeData theme) {
    if (_status == null) return theme.colorScheme.onSurfaceVariant;

    if (_status!.isGranted) return Colors.green;
    if (_status!.isPermanentlyDenied) return theme.colorScheme.error;
    return Colors.orange;
  }
}
