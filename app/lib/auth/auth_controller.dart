import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_api.dart';
import 'auth_models.dart';
import 'session_store.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required this.api,
    required this.store,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;
  final AuthApi api;
  final SessionStore store;
  final DateTime Function() _now;
  AccountSession? _session;
  AccountSession? get session => _session;
  RecoveryBundle? pendingCodes;
  String? loginCidn;
  String? message;
  String? warning;
  String? startupError;
  bool initializing = true;
  bool busy = false;
  bool _validating = false;
  bool _disposed = false;
  int _epoch = 0;
  Timer? _expiry;
  Future<void>? _storageTail;

  // Expiry may clear storage while a new login is starting. Preserve operation
  // order so an old deletion can never erase the newly saved session.
  Future<T> _storage<T>(Future<T> Function() action) {
    final result = (_storageTail ?? Future<void>.value()).then((_) => action());
    _storageTail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    if (busy || _disposed) return;
    initializing = true;
    startupError = null;
    _emit();
    try {
      final stored = await _storage(store.read);
      if (_disposed) return;
      if (stored == null) return;
      loginCidn = stored.profile.cidn;
      if (!stored.expiresAt.isAfter(_now())) {
        await _loseSession();
        return;
      }
      try {
        final profile = await api.profile(stored.token);
        if (!_disposed) await _accept(stored.withProfile(profile));
      } on AuthFailure catch (error) {
        if (error.status == 401) {
          await _loseSession();
        } else {
          startupError = 'Could not verify your saved session. Check your connection and retry.';
        }
      }
    } catch (_) {
      startupError = 'Could not open secure session storage. Unlock your device and retry.';
    } finally {
      initializing = false;
      _emit();
    }
  }

  Future<T> _mutate<T>(Future<T> Function() action) async {
    if (busy || initializing || _disposed) throw const AuthFailure('busy');
    busy = true;
    _epoch++; // Ignore profile checks started before this mutation.
    _emit();
    try {
      return await action();
    } finally {
      busy = false;
      _emit();
    }
  }

  Future<void> _accept(AccountSession value) async {
    if (_disposed) return;
    if (!value.expiresAt.isAfter(_now())) {
      throw const AuthFailure('session_expired');
    }
    _expiry?.cancel();
    _session = value;
    loginCidn = value.profile.cidn;
    message = null;
    warning = null;
    try {
      await _storage(() => store.write(value));
    } catch (_) {
      // Keep signup's returned codes accessible even if device storage fails.
      warning = 'This session could not be saved securely. You will need to log in after restarting the app.';
    }
    if (!_disposed && _session?.token == value.token) {
      final remaining = value.expiresAt.difference(_now());
      if (remaining <= Duration.zero) {
        await _loseSession();
        return;
      }
      _expiry = Timer(remaining, () {
        unawaited(_loseSession());
      });
    }
  }

  Future<void> _loseSession({String? notice}) async {
    _epoch++;
    _expiry?.cancel();
    _session = null;
    message = notice ?? const AuthFailure('session_expired').message;
    warning = null;
    _emit();
    try {
      await _storage(store.clear);
    } catch (_) {
      warning = 'The saved session could not be removed. It must be verified again at next launch.';
    }
    _emit();
  }

  Future<void> register(String username, String password) => _mutate(() async {
    final (session, codes) = await api.register(username, password);
    if (_disposed) return;
    pendingCodes = codes;
    await _accept(session);
  });

  Future<void> login(String cidn, String password) => _mutate(() async {
    final session = await api.login(cidn, password);
    if (_disposed) return;
    pendingCodes = null;
    await _accept(session);
  });

  Future<void> recover(String code, String password) => _mutate(() async {
    final codes = await api.recover(code, password);
    if (_disposed) return;
    pendingCodes = codes;
    loginCidn = codes.cidn;
    message = 'Account recovered. Log in with your CIDN and new password.';
  });

  void acknowledgeCodes() {
    pendingCodes = null;
    _emit();
  }

  AccountSession _requireSession() {
    final current = _session;
    if (current == null || !current.expiresAt.isAfter(_now())) {
      unawaited(_loseSession());
      throw const AuthFailure('session_expired');
    }
    return current;
  }

  Future<T> _authorized<T>(
    Future<T> Function(AccountSession) action, {
    bool passwordRequired = false,
  }) async {
    final current = _requireSession();
    try {
      final result = await action(current);
      if (_disposed || _session?.token != current.token) {
        throw const AuthFailure('session_expired');
      }
      return result;
    } on AuthFailure catch (error) {
      if (error.status == 401 && _session?.token == current.token) {
        if (passwordRequired) {
          // Password endpoints use 401 for BOTH bad passwords and revoked sessions.
          // Verify the session before deciding to sign the user out.
          try {
            await api.profile(current.token);
          } on AuthFailure catch (check) {
            if (check.status == 401 && _session?.token == current.token) {
              await _loseSession();
            }
          }
        } else {
          await _loseSession();
        }
      }
      rethrow;
    }
  }

  Future<void> rename(String username) => _mutate(() async {
    final profile = await _authorized((s) => api.rename(s.token, username));
    await _accept(_requireSession().withProfile(profile));
  });

  Future<void> changePassword(String current, String password) =>
      _mutate(() async {
        await _authorized(
          (s) => api.changePassword(s.token, current, password),
          passwordRequired: true,
        );
        await _loseSession(
          notice: 'Password changed. Log in again with your new password.',
        );
      });

  Future<void> rotateCodes(String password) => _mutate(() async {
    final codes = await _authorized(
      (s) => api.rotateCodes(s.token, s.profile.cidn, password),
      passwordRequired: true,
    );
    pendingCodes = codes;
  });

  Future<void> logout() => _mutate(() async {
    try {
      await _authorized((s) => api.logout(s.token));
    } on AuthFailure catch (error) {
      if (error.status != 401) rethrow;
    }
    pendingCodes = null;
    await _loseSession(notice: 'You have logged out.');
  });

  Future<void> validateSession() async {
    if (initializing || busy || _validating || _disposed || _session == null) {
      return;
    }
    final current = _session!;
    if (!current.expiresAt.isAfter(_now())) {
      await _loseSession();
      return;
    }
    final epoch = _epoch;
    _validating = true;
    try {
      final profile = await api.profile(current.token);
      if (!_disposed && epoch == _epoch && _session?.token == current.token) {
        _session = current.withProfile(profile);
        // Profile refresh never extends the server's absolute expiry.
        if (warning?.startsWith('Could not verify') ?? false) warning = null;
        _emit();
      }
    } on AuthFailure catch (error) {
      if (!_disposed && epoch == _epoch && _session?.token == current.token) {
        if (error.status == 401) {
          await _loseSession();
        } else {
          warning = 'Could not verify your session. Check your connection.';
          _emit();
        }
      }
    } finally {
      _validating = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _expiry?.cancel();
    pendingCodes = null;
    _session = null;
    super.dispose();
  }
}
