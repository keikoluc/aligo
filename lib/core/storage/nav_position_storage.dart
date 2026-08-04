import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the user's chosen wide-layout nav rail position across launches.
class NavPositionStorage {
  static const _navPositionKey = 'aligo_nav_rail_position';

  final FlutterSecureStorage _storage;

  NavPositionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<void> savePosition(String position) =>
      _storage.write(key: _navPositionKey, value: position);

  Future<String?> readPosition() => _storage.read(key: _navPositionKey);
}
