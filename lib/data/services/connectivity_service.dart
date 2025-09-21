import 'dart:async';
import 'dart:io';

class ConnectivityService {
  late final StreamController<bool> _connectionStreamController;
  bool _hasConnection = false;
  Timer? _timer;

  ConnectivityService() {
    _connectionStreamController = StreamController<bool>.broadcast();
    _initialize();
  }

  void _initialize() async {
    // Check initial connectivity
    _hasConnection = await _checkInternet();
    _connectionStreamController.add(_hasConnection);

    // Optionally, re-check connectivity every 10 seconds
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      bool newStatus = await _checkInternet();
      if (newStatus != _hasConnection) {
        _hasConnection = newStatus;
        _connectionStreamController.add(_hasConnection);
      }
    });
  }

  /// Uses a simple DNS lookup to verify internet access.
  Future<bool> _checkInternet({String host = 'google.com'}) async {
    try {
      final result = await InternetAddress.lookup(host);
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  /// Provides a one-time check for internet access.
  Future<bool> checkInternetAccess() async {
    return await _checkInternet();
  }

  /// A stream to listen for connectivity changes.
  Stream<bool> get onConnectivityChanged => _connectionStreamController.stream;

  /// Returns the current connectivity status.
  bool get hasActiveConnection => _hasConnection;

  void dispose() {
    _timer?.cancel();
    _connectionStreamController.close();
  }
}
