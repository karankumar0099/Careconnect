import 'dart:convert';
import 'package:flutter/services.dart';

/// Application configuration manager for production deployment
/// Handles environment-specific configurations securely
class AppConfig {
  static AppConfig? _instance;
  
  late final String supabaseUrl;
  late final String supabaseAnonKey;
  late final String geminiApiKey;
  late final String openaiApiKey;
  late final bool isProduction;
  late final String appVersion;
  late final String buildNumber;
  
  AppConfig._();
  
  static AppConfig get instance {
    if (_instance == null) {
      throw Exception('AppConfig not initialized. Call AppConfig.initialize() first.');
    }
    return _instance!;
  }
  
  /// Initialize app configuration from env.json
  /// Call this in main() before runApp()
  static Future<void> initialize({bool production = false}) async {
    _instance = AppConfig._();
    _instance!.isProduction = production;
    _instance!.appVersion = '1.0.0';
    _instance!.buildNumber = '1';
    
    try {
      final String configString = await rootBundle.loadString('assets/config/env.json');
      final Map<String, dynamic> config = json.decode(configString);
      
      _instance!.supabaseUrl = config['SUPABASE_URL'] ?? '';
      _instance!.supabaseAnonKey = config['SUPABASE_ANON_KEY'] ?? '';
      _instance!.geminiApiKey = config['GEMINI_API_KEY'] ?? '';
      _instance!.openaiApiKey = config['OPENAI_API_KEY'] ?? '';
      
      // Validate required configurations
      if (_instance!.supabaseUrl.isEmpty || _instance!.supabaseUrl.contains('dummy')) {
        throw Exception('Invalid Supabase URL. Please configure env.json properly.');
      }
      
    } catch (e) {
      if (production) {
        throw Exception('Failed to load production configuration: $e');
      }
      // Use defaults for development
      _instance!.supabaseUrl = '';
      _instance!.supabaseAnonKey = '';
      _instance!.geminiApiKey = '';
      _instance!.openaiApiKey = '';
    }
  }
  
  /// Check if all required configs are present
  bool get isConfigured {
    return supabaseUrl.isNotEmpty && 
           !supabaseUrl.contains('dummy') &&
           supabaseAnonKey.isNotEmpty &&
           !supabaseAnonKey.contains('dummy');
  }
}
