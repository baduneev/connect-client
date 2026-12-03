import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_models.dart';

abstract interface class SessionStore {
  Future<AccountSession?> read();
  Future<void> write(AccountSession session);
  Future<void> clear();
}

/// One encrypted record, scoped to the API origin. No passwords or recovery codes.
class SecureSessionStore implements SessionStore {
  SecureSessionStore(String origin, {FlutterSecureStorage? storage})
    : _key = 'connect.session.v1.${Uri.encodeComponent(origin)}',
      _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
          );
  final String _key;
  final FlutterSecureStorage _storage;

  @override
  Future<AccountSession?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return AccountSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(AccountSession session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));
  @override
  Future<void> clear() => _storage.delete(key: _key);
}
