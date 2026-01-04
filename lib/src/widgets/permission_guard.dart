import 'package:flutter/material.dart';

import '../models/app_permission.dart';
import '../models/permission_request.dart';
import '../services/permission_service.dart';
import '../utils/permission_helpers.dart';
import 'loading_indicator.dart';

/// Wraps widgets that require permissions with automatic handling
class PermissionGuard extends StatefulWidget {
  /// Permission to check
  final AppPermission permission;

  /// Widget to display when permission is granted
  final Widget child;

  /// Widget to display when permission is denied
  final Widget? fallback;

  /// Whether to automatically request permission if it is not granted
  final bool autoRequest;

  /// Rationale to display when requesting permission
  final String? rationale;

  /// Callback when permission is granted
  final VoidCallback? onPermissionGranted;

  /// Callback when permission is denied
  final VoidCallback? onPermissionDenied;

  /// Create a [PermissionGuard]
  const PermissionGuard({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
    this.autoRequest = false,
    this.rationale,
    this.onPermissionGranted,
    this.onPermissionDenied,
  });

  @override
  State<PermissionGuard> createState() => _PermissionGuardState();
}

class _PermissionGuardState extends State<PermissionGuard>
    with WidgetsBindingObserver {
  bool _hasPermission = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App came back from background - recheck permission
      _checkPermission();
    }
  }

  Future<void> _checkPermission() async {
    setState(() => _isChecking = true);

    final status = await PermissionService.instance.checkPermission(
      widget.permission,
    );
    final granted = status.isGranted;

    setState(() {
      _hasPermission = granted;
      _isChecking = false;
    });

    if (granted && widget.onPermissionGranted != null) {
      widget.onPermissionGranted!();
    } else if (!granted && widget.onPermissionDenied != null) {
      widget.onPermissionDenied!();
    }

    // Auto-request if enabled and not granted
    if (!granted && widget.autoRequest && mounted) {
      await _requestPermission();
    }
  }

  Future<void> _requestPermission() async {
    if (!mounted) return;

    final result = await PermissionService.instance.requestWithRationale(
      context,
      PermissionRequest(
        permission: widget.permission,
        title: '${widget.permission.displayName} Permission Required',
        message: widget.rationale ?? widget.permission.defaultRationale,
        showRationale: true,
      ),
    );

    if (mounted) {
      setState(() => _hasPermission = result.isGranted);

      if (result.isGranted && widget.onPermissionGranted != null) {
        widget.onPermissionGranted!();
      } else if (!result.isGranted && widget.onPermissionDenied != null) {
        widget.onPermissionDenied!();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Center(child: LoadingIndicator());
    }

    if (_hasPermission) {
      return widget.child;
    }

    if (widget.fallback != null) {
      return widget.fallback!;
    }

    return _buildDefaultFallback();
  }

  Widget _buildDefaultFallback() {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.permission.icon,
                size: 64,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              '${widget.permission.displayName} Permission Required',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8.0),
            Text(
              widget.rationale ?? widget.permission.defaultRationale,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _requestPermission,
              child: const Text('Grant Permission'),
            ),
          ],
        ),
      ),
    );
  }
}
