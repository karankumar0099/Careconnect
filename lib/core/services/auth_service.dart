import 'package:careconnect/core/services/mongo_service.dart';
import 'package:careconnect/core/services/storage_service.dart';

/// Authentication service using MongoDB
class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();

  AuthService._();

  Map<String, dynamic>? _currentUser;

  // Current User
  Map<String, dynamic>? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  // Initialize (Check session)
  Future<void> initialize() async {
    final email = StorageService.instance.getUserEmail();
    if (email != null && email.isNotEmpty) {
      _currentUser = {
        'email': email,
        'name': StorageService.instance.getUserName()
      };
    }
  }

  // Login
  Future<String?> login(String email, String password) async {
    try {
      final user = await MongoService.instance.login(email, password);
      if (user != null) {
        _currentUser = user;
        // Persist session
        await StorageService.instance.setUserEmail(email);
        await StorageService.instance.setUserName(user['name'] ?? 'User');
        return null; // Success
      } else {
        return 'Invalid email or password';
      }
    } catch (e) {
      return 'Login failed: $e';
    }
  }

  // Signup
  Future<String?> signup(String name, String email, String password) async {
    try {
      final success = await MongoService.instance.signup(name, email, password);
      if (success) {
        // Logic to auto-login after signup is removed to force login, or keep it.
        // Let's just return success and let user login.
        return null; // Success
      } else {
        return 'User already exists or connection failed';
      }
    } catch (e) {
      return 'Signup failed: $e';
    }
  }

  // Sign Out
  Future<void> signOut() async {
    _currentUser = null;
    await StorageService.instance.clearUserData();
  }

  // Reset Password (Mock for now as backend logic like email sending isn't in simple Mongo driver)
  Future<String> resetPassword(String email) async {
    // In a real app, you'd trigger a backend function or send an email here.
    return 'Password reset functionality requires backend integration (e.g. email service).';
  }
}
