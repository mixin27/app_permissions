/// Centralized permission management system.
///
/// Provides:
/// - Centralized permission requests
/// - Permission status tracking
/// - Rationale dialogs
/// - Settings navigation
/// - Batch permission requests
/// - Platform-specific handling
/// - Graceful degradation
library;

// Constants
export 'src/constants/permission_messages.dart';

// Groups
export 'src/groups/permission_groups.dart';

// Models
export 'src/models/app_permission.dart';
export 'src/models/permission_group.dart';
export 'src/models/permission_request.dart';
export 'src/models/permission_result.dart';
export 'src/models/permission_state.dart';
export 'src/models/permission_status.dart';

// Pages
export 'src/pages/permission_onboarding_screen.dart';

// Services
export 'src/services/permission_service.dart';

// Utils
export 'src/utils/permission_extensions.dart';
export 'src/utils/permission_helpers.dart';

// Widgets
export 'src/widgets/permission_group_card.dart';
export 'src/widgets/permission_guard.dart';
export 'src/widgets/permission_request_dialog.dart';
export 'src/widgets/permission_required_overlay.dart';
export 'src/widgets/permission_settings_dialog.dart';
export 'src/widgets/permission_status_widget.dart';
