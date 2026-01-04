import 'package:flutter/material.dart';

import '../models/app_permission.dart';
import '../services/permission_service.dart';
import '../utils/permission_helpers.dart';
import 'loading_indicator.dart';

/// Permission required overlay
class PermissionRequiredOverlay extends StatefulWidget {
  /// Required permissions
  final List<AppPermission> requiredPermissions;

  /// Child widget to display when permissions are granted
  final Widget child;

  /// Dialog title
  final String title;

  /// Dialog message
  final String message;

  /// Creates a [PermissionRequiredOverlay]
  const PermissionRequiredOverlay({
    super.key,
    required this.requiredPermissions,
    required this.child,
    required this.title,
    required this.message,
  });

  @override
  State<PermissionRequiredOverlay> createState() =>
      _PermissionRequiredOverlayState();
}

class _PermissionRequiredOverlayState extends State<PermissionRequiredOverlay> {
  bool _hasAllPermissions = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final hasAll = await PermissionService.instance.hasAllPermissions(
      widget.requiredPermissions,
    );
    if (mounted) {
      setState(() {
        _hasAllPermissions = hasAll;
        _isChecking = false;
      });
    }
  }

  Future<void> _requestPermissions() async {
    final results = await PermissionService.instance.requestPermissions(
      widget.requiredPermissions,
    );

    final allGranted = results.values.every((r) => r.isGranted);
    if (mounted) {
      setState(() => _hasAllPermissions = allGranted);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(body: Center(child: LoadingIndicator()));
    }

    if (_hasAllPermissions) {
      return widget.child;
    }

    return _buildOverlay();
  }

  Widget _buildOverlay() {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 120, color: theme.colorScheme.primary),
              const SizedBox(height: 32.0),
              Text(
                widget.title,
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16.0),
              Text(
                widget.message,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32.0),
              // List required permissions
              ...widget.requiredPermissions.map(
                (perm) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Icon(
                        perm.icon,
                        size: 24.0,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              perm.displayName,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              perm.defaultRationale,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32.0),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _requestPermissions,
                  child: const Text('Grant Permissions'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
