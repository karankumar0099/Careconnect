import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

/// Service to manage network connectivity status
/// Essential for production apps to handle offline scenarios
class ConnectivityService {
  static ConnectivityService? _instance;
  static ConnectivityService get instance =>
      _instance ??= ConnectivityService._();

  ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _subscription;

  final _connectivityController = StreamController<bool>.broadcast();
  Stream<bool> get connectivityStream => _connectivityController.stream;

  bool _isConnected = true;
  bool get isConnected => _isConnected;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    // Check initial status
    final result = await _connectivity.checkConnectivity();
    _updateConnectionStatus(result);

    // Listen for changes
    _subscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(ConnectivityResult result) {
    final wasConnected = _isConnected;
    _isConnected = result != ConnectivityResult.none;

    if (wasConnected != _isConnected) {
      _connectivityController.add(_isConnected);
    }
  }

  /// Show connectivity snackbar
  void showConnectivitySnackbar(BuildContext context, bool isConnected) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isConnected ? Icons.wifi : Icons.wifi_off,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Text(
              isConnected ? 'Back online' : 'No internet connection',
            ),
          ],
        ),
        backgroundColor: isConnected ? Colors.green : Colors.red.shade700,
        duration: Duration(seconds: isConnected ? 2 : 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Dispose resources
  void dispose() {
    _subscription?.cancel();
    _connectivityController.close();
  }
}

/// Mixin to easily add connectivity awareness to any StatefulWidget
mixin ConnectivityAware<T extends StatefulWidget> on State<T> {
  StreamSubscription<bool>? _connectivitySubscription;
  bool _hasShownOfflineMessage = false;

  @override
  void initState() {
    super.initState();
    _connectivitySubscription =
        ConnectivityService.instance.connectivityStream.listen((isConnected) {
      if (!isConnected && !_hasShownOfflineMessage) {
        _hasShownOfflineMessage = true;
        ConnectivityService.instance.showConnectivitySnackbar(context, false);
      } else if (isConnected && _hasShownOfflineMessage) {
        _hasShownOfflineMessage = false;
        ConnectivityService.instance.showConnectivitySnackbar(context, true);
      }
      onConnectivityChanged(isConnected);
    });
  }

  /// Override this to handle connectivity changes
  void onConnectivityChanged(bool isConnected) {}

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
