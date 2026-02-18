import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:mongo_dart/mongo_dart.dart';

class MongoService {
  static MongoService? _instance;
  static MongoService get instance => _instance ??= MongoService._();

  MongoService._();

  Db? _db;

  // Connection String
  static const String _connString =
      "mongodb+srv://careconnect:careconnect@cluster0.fpsv2nz.mongodb.net/careconnect?retryWrites=true&w=majority&appName=Cluster0";

  // Collections
  static const String _usersCollection = 'users';
  static const String _requestsCollection = 'requests';

  bool get isConnected => _db?.isConnected == true;

  // Initialize Connection
  Future<void> initialize() async {
    try {
      if (kIsWeb) {
        log("⚠️ MongoService not supported on web");
        return;
      }
      if (_db != null && _db!.isConnected) return;

      log("Connecting to MongoDB Atlas...");
      _db = await Db.create(_connString);
      await _db!.open();
      log("✅ Connected to MongoDB Atlas successfully!");
    } catch (e) {
      log("❌ MongoDB Connection Error: $e");
      // Provide actionable feedback if password is default
      if (_connString.contains('<db_password>')) {
        log("⚠️ Please replace <db_password> in lib/core/services/mongo_service.dart with your actual MongoDB password.");
      }
    }
  }

  // ==================== AUTHENTICATION ====================

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      if (kIsWeb) return null;
      if (!isConnected) await initialize();
      final users = _db!.collection(_usersCollection);
      final user = await users
          .findOne(where.eq('email', email).eq('password', password));
      return user;
    } catch (e) {
      log("Login Error: $e");
      return null;
    }
  }

  Future<bool> signup(String name, String email, String password) async {
    try {
      if (kIsWeb) return false;
      if (!isConnected) await initialize();
      final users = _db!.collection(_usersCollection);

      // Check if user exists
      final existing = await users.findOne(where.eq('email', email));
      if (existing != null) return false;

      // Create new user
      await users.insert({
        '_id': ObjectId(),
        'name': name,
        'email': email,
        'password': password, // Note: Hash passwords in production!
        'createdAt': DateTime.now().toIso8601String(),
        'avatar': '',
      });
      return true;
    } catch (e) {
      log("Signup Error: $e");
      return false;
    }
  }

  // ==================== HELP REQUESTS (REAL-TIME STREAM) ====================

  // Use a Stream for real-time updates (Change Streams or Polling)
  Stream<List<Map<String, dynamic>>> getHelpRequestsStream() async* {
    if (kIsWeb) {
      yield [];
      return;
    }
    if (!isConnected) await initialize();

    final collection = _db!.collection(_requestsCollection);

    // Initial fetch
    yield await _fetchRequests(collection);

    // Watch for changes (Real-time)
    // Note: Use polling as fallback if Change Streams require specific Atlas setup or permissions
    // Change Streams are supported on Replica Sets (Atlas is a Replica Set)
    try {
      final changeStream = collection.watch([]);
      await for (final change in changeStream) {
        // When any change happens, re-fetch the list (simple approach)
        yield await _fetchRequests(collection);
      }
    } catch (e) {
      log("Change Stream Error (falling back to polling): $e");
      // Fallback: Poll every 10 seconds
      while (true) {
        await Future.delayed(const Duration(seconds: 10));
        if (!isConnected) await initialize();
        yield await _fetchRequests(collection);
      }
    }
  }

  Future<List<Map<String, dynamic>>> _fetchRequests(
      DbCollection collection) async {
    final requests = await collection
        .find(where.sortBy('createdAt', descending: true))
        .toList();
    return requests.map((req) {
      req['id'] = (req['_id'] as ObjectId)
          .toHexString(); // Convert ObjectId to String for UI
      return req;
    }).toList();
  }

  Future<bool> createHelpRequest(Map<String, dynamic> requestData) async {
    try {
      if (kIsWeb) return false;
      if (!isConnected) await initialize();
      final collection = _db!.collection(_requestsCollection);

      requestData['_id'] = ObjectId();
      requestData['createdAt'] = DateTime.now().toIso8601String();
      // Ensure specific types are compatible
      if (requestData['urgencyLevel'] is double) {
        requestData['urgencyLevel'] = requestData['urgencyLevel'];
      }

      await collection.insert(requestData);
      return true;
    } catch (e) {
      log("Create Request Error: $e");
      return false;
    }
  }

  Future<void> close() async {
    await _db?.close();
  }
}
