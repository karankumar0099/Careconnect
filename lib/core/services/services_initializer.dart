import 'package:flutter/foundation.dart';
import '../app_export.dart';

class ServicesInitializer {
  static Future<void> initialize() async {
    try {
      // Initialize storage service
      await StorageService.instance.initialize();

      // Initialize connectivity service
      await ConnectivityService.instance.initialize();

      // Initialize MongoDB
      if (!kIsWeb) {
        await MongoService.instance.initialize();
      }

      // Initialize Auth
      await AuthService.instance.initialize();

      debugPrint('✅ All services initialized successfully');
    } catch (e) {
      debugPrint('⚠️ Service initialization error: $e');
    }
  }
}
