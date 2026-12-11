// File: lib/core/utils/network_check_stub.dart
// Stub for web — InternetAddress is not available.

class InternetAddress {
  final List<int> rawAddress;
  InternetAddress._(this.rawAddress);

  static Future<List<InternetAddress>> lookup(String host) async {
    throw UnsupportedError('InternetAddress.lookup is not available on web');
  }
}
