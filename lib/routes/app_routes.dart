import 'package:careconnect/presentation/map/map_screen_custom.dart';
import 'package:careconnect/presentation/profile_screen/profile_screen.dart';
import 'package:careconnect/presentation/chat_detail_screen/chat_detail_screen.dart';
import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/onboarding_screen/onboarding_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/signup_screen/signup_screen.dart';

import '../presentation/dashboard_screen/dashboard_screen.dart';
import '../presentation/messages_screen/messages_screen.dart';
import '../presentation/create_help_request_screen/create_help_request_screen.dart';
import '../presentation/help_request_detail_screen/help_request_detail_screen.dart';
import '../presentation/interactive_map_demo_screen/interactive_map_demo_screen.dart';
import '../presentation/notification_screen/notification_screen.dart';
import '../presentation/settings_screen/settings_screen.dart';

class AppRoutes {
  static const String chatDetailScreen = '/chat-detail';
  static const String interactiveMapDemoScreen = '/interactive-map-demo-screen';
  static const String mapScreenCustom = '/map-screen-custom';
  
  static const String splashScreen = '/';
  static const String onboardingScreen = '/onboarding-screen';
  static const String loginScreen = '/login-screen';
  static const String signupScreen = '/signup-screen';
  static const String dashboardScreen = '/dashboard-screen';
  static const String profileSetupScreen = '/profile-setup-screen';
  static const String messagesScreen = '/messages-screen';
  static const String createHelpRequestScreen = '/create-help-request-screen';
  static const String mapViewScreen = '/map-view-screen';
  // Only UniversalMapScreen is used for map routes
  static const String helpRequestDetailScreen = '/help-request-detail-screen';

  static const String notificationScreen = '/notification-screen';
  static const String settingsScreen = '/settings-screen';

  static Map<String, WidgetBuilder> routes = {
    interactiveMapDemoScreen: (context) => const InteractiveMapDemoScreen(),
    mapScreenCustom: (context) => const MapScreenCustom(),
    splashScreen: (context) => SplashScreen(),
    onboardingScreen: (context) => OnboardingScreen(),
    loginScreen: (context) => LoginScreen(),
    signupScreen: (context) => SignupScreen(),
    dashboardScreen: (context) => DashboardScreen(),
    profileSetupScreen: (context) => ProfileScreen(),
    messagesScreen: (context) => MessagesScreen(),
    createHelpRequestScreen: (context) => CreateHelpRequestScreen(),
    mapViewScreen: (context) => const MapScreenCustom(),
    // Only UniversalMapScreen is used for map routes
    helpRequestDetailScreen: (context) => HelpRequestDetailScreen(),
    
    notificationScreen: (context) => NotificationScreen(),
    settingsScreen: (context) => SettingsScreen(),
    chatDetailScreen: (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      return ChatDetailScreen(conversation: {
        'userName': args?['userName'] ?? '',
        'userAvatar': args?['userAvatar'] ?? '',
      });
    },
  };
}
