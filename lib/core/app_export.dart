/// Core exports for CareConnect
/// Centralized export file for all core utilities
library;

// Configuration
export 'config/app_config.dart';

// Services
export 'services/auth_service.dart';
export 'services/connectivity_service.dart';
export 'services/storage_service.dart';
export 'services/mongo_service.dart';

// Existing exports
export 'package:connectivity_plus/connectivity_plus.dart';
export '../routes/app_routes.dart';
export '../widgets/custom_icon_widget.dart';
export '../widgets/custom_image_widget.dart';
export '../theme/app_theme.dart';
