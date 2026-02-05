import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class InternetChecker {
  static final Connectivity _connectivity = Connectivity();
  static final StreamController<bool> _controller = StreamController<bool>.broadcast();
  static bool _isConnected = false;

  static Stream<bool> get onConnectivityChanged => _controller.stream;

  static Future<void> init() async {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      bool isConnected = results.any((result) => result != ConnectivityResult.none);
      if (_isConnected != isConnected) {
        _isConnected = isConnected;
        _controller.add(_isConnected);
      }
    });

    _isConnected = await checkConnection();
    _controller.add(_isConnected);
  }

  static Future<bool> checkConnection() async {
    List<ConnectivityResult> results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  static bool get isConnected => _isConnected;
}
