import 'dart:async';
import 'dart:convert';

import 'package:app_settings/app_settings.dart';
import 'package:app_storage/app_storage.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../models/app_permission.dart';
import '../models/permission_group.dart';
import '../models/permission_request.dart';
import '../models/permission_result.dart';
import '../models/permission_state.dart';
import '../models/permission_status.dart';
import '../utils/permission_helpers.dart';
import '../widgets/permission_request_dialog.dart';
import '../widgets/permission_settings_dialog.dart';

/// Central service for managing all app permissions
///
/// This service provides a singleton instance of [PermissionService] that
/// manages all app permissions and provides a stream of permission states.
class PermissionService {
  PermissionService._();

  /// Singleton instance of [PermissionService]
  static final PermissionService instance = PermissionService._();

  static const String _storageKey = 'permission_states';
  static const Duration _cacheValidDuration = Duration(seconds: 30);

  final _stateCache = <AppPermission, PermissionState>{};
  final _listeners = <AppPermission, List<VoidCallback>>{};
  final _streamControllers =
      <AppPermission, StreamController<PermissionState>>{};

  bool _initialized = false;

  /// Initialize the permission service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await StorageService.instance.init();

      await _loadCachedStates();
      _initialized = true;
    } catch (e) {
      debugPrint('PermissionService initialization error: $e');
      _initialized = true;
    }
  }

  /// Load cached permission states from storage
  Future<void> _loadCachedStates() async {
    try {
      final json = await StorageService.instance.get<String>(_storageKey);
      if (json == null) return;

      final Map<String, dynamic> data = jsonDecode(json);
      for (final entry in data.entries) {
        try {
          final permission = AppPermission.values.firstWhere(
            (p) => p.name == entry.key,
          );
          final state = PermissionState.fromJson(entry.value, permission);
          _stateCache[permission] = state;
        } catch (e) {
          debugPrint('Error loading cached state for ${entry.key}: $e');
        }
      }
    } catch (e) {
      debugPrint('Error loading permission cache: $e');
    }
  }

  /// Save permission states to storage
  Future<void> _saveCachedStates() async {
    try {
      final data = <String, dynamic>{};
      for (final entry in _stateCache.entries) {
        data[entry.key.name] = entry.value.toJson();
      }
      await StorageService.instance.save(_storageKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving permission cache: $e');
    }
  }

  /// Check permission status without requesting (uses cache if valid)
  Future<PermissionStatus> checkPermission(
    AppPermission permission, {
    bool forceRefresh = false, // Add option to bypass cache
  }) async {
    if (!forceRefresh) {
      final cached = _getCachedState(permission);
      if (cached != null && _isCacheValid(cached)) {
        return cached.status;
      }
    }

    final status = await permission.toPermissionHandler().status;
    final appStatus = status.toAppPermissionStatus();

    await _updateState(permission, appStatus, wasRequested: false);

    return appStatus;
  }

  /// Check multiple permissions at once
  Future<Map<AppPermission, PermissionStatus>> checkPermissions(
    List<AppPermission> permissions, {
    bool forceRefresh = false, // Add option to bypass cache
  }) async {
    final results = <AppPermission, PermissionStatus>{};
    for (final permission in permissions) {
      results[permission] = await checkPermission(
        permission,
        forceRefresh: forceRefresh,
      );
    }
    return results;
  }

  /// Request a single permission
  Future<PermissionResult> requestPermission(
    AppPermission permission, {
    String? rationale,
  }) async {
    final currentStatus = await checkPermission(permission);

    // Already granted
    if (currentStatus.isGranted) {
      return PermissionResult(
        permission: permission,
        status: currentStatus,
        wasRequested: false,
        userInteracted: false,
      );
    }

    // Permanently denied - need settings
    if (currentStatus.isPermanentlyDenied) {
      return PermissionResult(
        permission: permission,
        status: currentStatus,
        wasRequested: false,
        userInteracted: false,
      );
    }

    // Request the permission
    final status = await permission.toPermissionHandler().request();
    final appStatus = status.toAppPermissionStatus();

    await _updateState(permission, appStatus, wasRequested: true);

    return PermissionResult(
      permission: permission,
      status: appStatus,
      wasRequested: true,
      userInteracted: true,
    );
  }

  /// Request permission with custom rationale dialog
  Future<PermissionResult> requestWithRationale(
    BuildContext context,
    PermissionRequest request,
  ) async {
    final currentStatus = await checkPermission(request.permission);

    // Already granted
    if (currentStatus.isGranted) {
      return PermissionResult(
        permission: request.permission,
        status: currentStatus,
        wasRequested: false,
        userInteracted: false,
      );
    }

    // Permanently denied - show settings dialog
    if (currentStatus.isPermanentlyDenied) {
      if (context.mounted) {
        await _showSettingsDialog(context, request.permission);
      }
      return PermissionResult(
        permission: request.permission,
        status: currentStatus,
        wasRequested: false,
        userInteracted: true,
      );
    }

    // Show rationale dialog first
    if (request.showRationale) {
      bool shouldRequest = false;
      if (context.mounted) {
        shouldRequest = await _showRationaleDialog(context, request);
      }

      if (!shouldRequest) {
        return PermissionResult(
          permission: request.permission,
          status: currentStatus,
          wasRequested: false,
          userInteracted: true,
        );
      }
    }

    // Request permission
    return await requestPermission(request.permission);
  }

  /// Request multiple permissions
  Future<Map<AppPermission, PermissionResult>> requestPermissions(
    List<AppPermission> permissions, {
    String? rationale,
  }) async {
    final results = <AppPermission, PermissionResult>{};
    for (final permission in permissions) {
      results[permission] = await requestPermission(
        permission,
        rationale: rationale,
      );
    }
    return results;
  }

  /// Request all permissions in a group
  Future<Map<AppPermission, PermissionResult>> requestGroup(
    PermissionGroup group, {
    BuildContext? context,
  }) async {
    return await requestPermissions(group.permissions);
  }

  /// Check if should show rationale (Android)
  Future<bool> shouldShowRationale(AppPermission permission) async {
    try {
      return await permission.toPermissionHandler().shouldShowRequestRationale;
    } catch (e) {
      return false;
    }
  }

  /// Open app settings
  Future<bool> openAppSettings() async {
    try {
      await AppSettings.openAppSettings();
      return true;
    } catch (e) {
      debugPrint('Error opening app settings: $e');
      return false;
    }
  }

  /// Handle permanently denied permission
  Future<void> handlePermanentlyDenied(
    BuildContext context,
    AppPermission permission,
  ) async {
    await _showSettingsDialog(context, permission);
  }

  /// Get current permission state
  PermissionState getPermissionState(AppPermission permission) {
    final cached = _getCachedState(permission);
    if (cached != null) return cached;

    return PermissionState(
      permission: permission,
      status: PermissionStatus.notDetermined,
      lastChecked: DateTime.now(),
    );
  }

  /// Refresh permission state from system (ignores cache)
  Future<void> refreshPermissionState(AppPermission permission) async {
    // Force check from system by getting fresh status
    final status = await permission.toPermissionHandler().status;
    final appStatus = status.toAppPermissionStatus();

    await _updateState(permission, appStatus, wasRequested: false);
  }

  /// Watch permission state changes
  Stream<PermissionState> watchPermission(AppPermission permission) {
    _streamControllers[permission] ??=
        StreamController<PermissionState>.broadcast();
    return _streamControllers[permission]!.stream;
  }

  /// Add listener for permission changes
  void addListener(AppPermission permission, VoidCallback listener) {
    _listeners[permission] ??= [];
    _listeners[permission]!.add(listener);
  }

  /// Remove listener
  void removeListener(AppPermission permission, VoidCallback listener) {
    _listeners[permission]?.remove(listener);
  }

  /// Check if all permissions are granted
  Future<bool> hasAllPermissions(
    List<AppPermission> permissions, {
    bool forceRefresh = false, // Add option to bypass cache
  }) async {
    final statuses = await checkPermissions(
      permissions,
      forceRefresh: forceRefresh,
    );
    return statuses.values.every((status) => status.isGranted);
  }

  /// Check if any permission is granted
  Future<bool> hasAnyPermission(List<AppPermission> permissions) async {
    final statuses = await checkPermissions(permissions);
    return statuses.values.any((status) => status.isGranted);
  }

  /// Get list of missing permissions
  Future<List<AppPermission>> getMissingPermissions(
    List<AppPermission> required,
  ) async {
    final statuses = await checkPermissions(required);
    return statuses.entries
        .where((entry) => !entry.value.isGranted)
        .map((entry) => entry.key)
        .toList();
  }

  /// Get request counts for all permissions
  Future<Map<AppPermission, int>> getRequestCounts() async {
    final counts = <AppPermission, int>{};
    for (final entry in _stateCache.entries) {
      counts[entry.key] = entry.value.requestCount;
    }
    return counts;
  }

  /// Log permission request for analytics
  Future<void> logPermissionRequest(
    AppPermission permission,
    bool granted,
  ) async {
    debugPrint('Permission $permission: ${granted ? 'GRANTED' : 'DENIED'}');
    // todo(mixin27): Integrate with analytics service
  }

  /// Reset all permission states (for testing)
  Future<void> resetPermissionStates() async {
    _stateCache.clear();
    await StorageService.instance.delete(_storageKey);
  }

  /// Invalidate specific permission cache
  void invalidateCache(AppPermission permission) {
    _stateCache.remove(permission);
  }

  /// Invalidate all caches
  void invalidateAllCaches() {
    _stateCache.clear();
  }

  // Private helpers

  PermissionState? _getCachedState(AppPermission permission) {
    return _stateCache[permission];
  }

  bool _isCacheValid(PermissionState state) {
    final age = DateTime.now().difference(state.lastChecked);
    return age < _cacheValidDuration;
  }

  Future<void> _updateState(
    AppPermission permission,
    PermissionStatus status, {
    required bool wasRequested,
  }) async {
    final oldState = _getCachedState(permission);
    final newState = PermissionState(
      permission: permission,
      status: status,
      lastChecked: DateTime.now(),
      lastRequested: wasRequested ? DateTime.now() : oldState?.lastRequested,
      requestCount: wasRequested
          ? (oldState?.requestCount ?? 0) + 1
          : (oldState?.requestCount ?? 0),
      shouldShowRationale: await shouldShowRationale(permission),
    );

    _stateCache[permission] = newState;
    await _saveCachedStates();

    // Notify listeners
    _listeners[permission]?.forEach((listener) => listener());
    _streamControllers[permission]?.add(newState);

    // Log for analytics
    if (wasRequested) {
      await logPermissionRequest(permission, status.isGranted);
    }
  }

  Future<bool> _showRationaleDialog(
    BuildContext context,
    PermissionRequest request,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PermissionRequestDialog(
        permission: request.permission,
        title: request.title,
        message: request.message,
        positiveButtonText: request.positiveButtonText,
        negativeButtonText: request.negativeButtonText,
        onAllow: () => Navigator.pop(context, true),
        onDeny: () => Navigator.pop(context, false),
      ),
    );
    return result ?? false;
  }

  Future<void> _showSettingsDialog(
    BuildContext context,
    AppPermission permission,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => PermissionSettingsDialog(
        permission: permission,
        title: '${permission.displayName} Permission Required',
        message:
            'Please enable ${permission.displayName} access in Settings to use this feature',
      ),
    );
  }

  /// Dispose of the permission service
  void dispose() {
    for (final controller in _streamControllers.values) {
      controller.close();
    }
    _streamControllers.clear();
    _listeners.clear();
  }
}
