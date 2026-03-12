// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class ConnectivityService extends ChangeNotifier {
//   bool _isConnected = true;

//   bool get isConnected => _isConnected;

//   ConnectivityService() {
//     // Start listening to connectivity changes
//     Connectivity().onConnectivityChanged.listen(_updateConnectionStatus);
//   }

//   Future<void> _updateConnectionStatus(ConnectivityResult result) async {
//     if (result != ConnectivityResult.none) {
//       // Check actual internet access
//       try {
//         final response = await http
//             .get(Uri.parse('https://www.google.com'))
//             .timeout(const Duration(seconds: 5));
//         _isConnected = response.statusCode == 200;
//       } catch (e) {
//         _isConnected = false;
//       }
//     } else {
//       _isConnected = false;
//     }

//     // Notify listeners about the connectivity change
//     notifyListeners();
//   }
// }

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> _subscription;

  final _connectionStatusController = StreamController<ConnectivityResult>();
  Stream<ConnectivityResult> get connectionStatusStream =>
      _connectionStatusController.stream;

  ConnectivityService() {
    _initConnectivity();
    _subscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _initConnectivity() async {
    try {
      ConnectivityResult result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      print("Error checking connectivity: $e");
    }
  }

  void _updateConnectionStatus(ConnectivityResult result) {
    _connectionStatusController.add(result);
  }

  void dispose() {
    _subscription.cancel();
    _connectionStatusController.close();
  }
}
