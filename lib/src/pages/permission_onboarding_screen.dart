import 'package:flutter/material.dart';

import '../models/permission_group.dart';
import '../services/permission_service.dart';
import '../utils/permission_helpers.dart';

/// Permission onboarding screen
///
/// [groups] - List of permission groups to be requested
///
/// [onComplete] - Callback to be called when all permissions are granted
class PermissionOnboardingScreen extends StatefulWidget {
  /// List of permission groups to be requested
  final List<PermissionGroup> groups;

  /// Callback to be called when all permissions are granted
  final VoidCallback onComplete;

  /// Create a new instance of [PermissionOnboardingScreen]
  const PermissionOnboardingScreen({
    super.key,
    required this.groups,
    required this.onComplete,
  });

  @override
  State<PermissionOnboardingScreen> createState() =>
      _PermissionOnboardingScreenState();
}

class _PermissionOnboardingScreenState extends State<PermissionOnboardingScreen>
    with WidgetsBindingObserver {
  late PageController _pageController;
  int _currentPage = 0;
  final _grantedGroups = <String>{};
  bool _isRequesting = false;
  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // User came back from settings - recheck current group permissions
      _recheckCurrentGroupPermissions();
    }
  }

  // Recheck permissions for current group
  Future<void> _recheckCurrentGroupPermissions() async {
    if (!mounted || _isRequesting || _isCompleting) return;

    final currentGroup = widget.groups[_currentPage];
    final hasAll = await PermissionService.instance.hasAllPermissions(
      currentGroup.permissions,
    );

    if (!mounted || _isCompleting) return;

    if (hasAll) {
      setState(() => _grantedGroups.add(currentGroup.name));

      // Auto-advance if this was the last required permission
      if (currentGroup.isRequired && _currentPage < widget.groups.length - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted && !_isRequesting && !_isCompleting) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      }
    }
  }

  Future<void> _requestGroup(PermissionGroup group) async {
    if (_isRequesting || !mounted || _isCompleting) return;

    setState(() => _isRequesting = true);

    try {
      final results = await PermissionService.instance.requestGroup(
        group,
        context: context,
      );

      if (!mounted || _isCompleting) return;

      final allGranted = results.values.every((r) => r.isGranted);
      if (allGranted) {
        setState(() => _grantedGroups.add(group.name));
      }

      // Navigate to next page or complete
      if (_currentPage < widget.groups.length - 1) {
        // Check before navigation
        if (mounted && !_isCompleting) {
          await _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      } else {
        _completeOnboarding();
      }
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
    } finally {
      // Check before setState
      if (mounted && !_isCompleting) {
        setState(() => _isRequesting = false);
      }
    }
  }

  // Separate completion method with safety checks
  void _completeOnboarding() {
    if (_isCompleting || !mounted) return;

    setState(() => _isCompleting = true);

    // Use post-frame callback to ensure context is still valid
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onComplete();
      }
    });
  }

  void _skip() {
    if (_isRequesting || !mounted || _isCompleting) return;

    if (_currentPage < widget.groups.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_isCompleting,
      // onPopInvokedWithResult: (didPop, result) => !_isCompleting,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Progress indicator
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: List.generate(
                    widget.groups.length,
                    (index) => Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        decoration: BoxDecoration(
                          color: index <= _currentPage
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(9999.0), // full
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Page view
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) {
                    if (mounted && !_isCompleting) {
                      setState(() => _currentPage = page);
                    }
                  },
                  itemCount: widget.groups.length,
                  itemBuilder: (context, index) {
                    final group = widget.groups[index];
                    final isGranted = _grantedGroups.contains(group.name);
                    return _buildGroupPage(group, isGranted);
                  },
                ),
              ),

              // Actions
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    if (!widget.groups[_currentPage].isRequired)
                      Expanded(
                        child: TextButton(
                          onPressed: (_isRequesting || _isCompleting)
                              ? null
                              : _skip,
                          child: const Text('Skip'),
                        ),
                      ),
                    if (!widget.groups[_currentPage].isRequired)
                      const SizedBox(width: 16.0),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: (_isRequesting || _isCompleting)
                            ? null
                            : () => _requestGroup(widget.groups[_currentPage]),
                        child: (_isRequesting || _isCompleting)
                            ? Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : Text(
                                (_currentPage == widget.groups.length - 1)
                                    ? 'Get Started'
                                    : 'Allow',
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupPage(PermissionGroup group, bool isGranted) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Show granted state
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: isGranted
                      ? Colors.green.shade200
                      : theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIconForGroup(group),
                  size: 64,
                  color: isGranted ? Colors.green : theme.colorScheme.primary,
                ),
              ),
              if (isGranted)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.check,
                      size: 20,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32.0),
          Text(
            group.title,
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),
          Text(
            group.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32.0),
          // Permission details
          ...group.permissions.map(
            (perm) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Icon(
                    isGranted ? Icons.check_circle : Icons.check_circle_outline,
                    size: 20.0,
                    color: isGranted ? Colors.green : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      perm.displayName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isGranted
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                        decoration: isGranted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (group.isRequired) ...[
            const SizedBox(height: 16.0),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: theme.colorScheme.error, size: 20.0),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      'Required for app to function',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getIconForGroup(PermissionGroup group) {
    switch (group.name) {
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
