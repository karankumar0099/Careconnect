import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

/// Local storage service for caching data offline
/// Production-ready caching strategy
class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();
  
  StorageService._();
  
  SharedPreferences? _prefs;
  
  /// Initialize storage
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized');
    }
    return _prefs!;
  }
  
  // User preferences
  Future<bool> setUserName(String name) => prefs.setString('user_name', name);
  String? getUserName() => prefs.getString('user_name');
  
  Future<bool> setUserEmail(String email) => prefs.setString('user_email', email);
  String? getUserEmail() => prefs.getString('user_email');
  
  Future<bool> setUserAvatar(String url) => prefs.setString('user_avatar', url);
  String? getUserAvatar() => prefs.getString('user_avatar');
  
  // App settings
  Future<bool> setThemeMode(String mode) => prefs.setString('theme_mode', mode);
  String getThemeMode() => prefs.getString('theme_mode') ?? 'light';
  
  Future<bool> setNotificationsEnabled(bool enabled) => 
      prefs.setBool('notifications_enabled', enabled);
  bool getNotificationsEnabled() => prefs.getBool('notifications_enabled') ?? true;
  
  Future<bool> setLocationEnabled(bool enabled) => 
      prefs.setBool('location_enabled', enabled);
  bool getLocationEnabled() => prefs.getBool('location_enabled') ?? true;
  
  // Onboarding
  Future<bool> setOnboardingComplete(bool complete) => 
      prefs.setBool('onboarding_complete', complete);
  bool isOnboardingComplete() => prefs.getBool('onboarding_complete') ?? false;
  
  // First launch
  Future<bool> setFirstLaunch(bool isFirst) => prefs.setBool('first_launch', isFirst);
  bool isFirstLaunch() => prefs.getBool('first_launch') ?? true;
  
  // Cache management
  Future<bool> setCachedData(String key, String jsonData) => 
      prefs.setString('cache_$key', jsonData);
  String? getCachedData(String key) => prefs.getString('cache_$key');
  
  Future<bool> setCacheTimestamp(String key, int timestamp) => 
      prefs.setInt('cache_time_$key', timestamp);
  int? getCacheTimestamp(String key) => prefs.getInt('cache_time_$key');
  
  /// Check if cache is valid (default 1 hour)
  bool isCacheValid(String key, {int maxAgeMinutes = 60}) {
    final timestamp = getCacheTimestamp(key);
    if (timestamp == null) return false;
    
    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    return now.difference(cacheTime).inMinutes < maxAgeMinutes;
  }
  
  /// Clear all cached data
  Future<void> clearCache() async {
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith('cache_')) {
        await prefs.remove(key);
      }
    }
  }
  
  /// Clear all user data (for logout)
  Future<void> clearUserData() async {
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_avatar');
    await prefs.remove('demo_logged_in');
    await prefs.remove('demo_email');
    await prefs.remove('demo_name');
  }
  
  /// Clear everything
  Future<void> clearAll() async {
    await prefs.clear();
  }
}
