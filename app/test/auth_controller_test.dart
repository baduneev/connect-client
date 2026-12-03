import 'dart:async';

import 'package:connect_mobile/auth/auth_api.dart';
import 'package:connect_mobile/auth/auth_controller.dart';
import 'package:connect_mobile/auth/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_fakes.dart';

class DelayedClearStore extends MemorySessionStore {
  final deleting = Completer<void>();
  final allowDelete = Completer<void>();
  @override
  Future<void> clear() async {
    deleting.complete();
    await allowDelete.future;
    await super.clear();
  }
}

void main() {
  late FakeAuthApi api;
  late MemorySessionStore store;
  late AuthController auth;
  setUp(() {
    api = FakeAuthApi();
    store = MemorySessionStore();
    auth = AuthController(api: api, store: store);
  });
  tearDown(() {
    auth.dispose();
  });

  test(
    'signup preserves leading zeros and requires recovery-code acknowledgement',
    () async {
      await auth.initialize();
      await auth.register('Alice', testPassword);
      expect(auth.session!.profile.cidn, '0123456789');
      expect(auth.session!.profile.username, 'alice');
      expect(auth.pendingCodes!.codes.length, 10);
      expect(store.value!.token, testToken);
      auth.acknowledgeCodes();
      expect(auth.pendingCodes, isNull);
    },
  );

  test(
    'restart verifies stored session and preserves absolute expiry',
    () async {
      final expiry = DateTime.now().add(const Duration(hours: 2));
      store.value = testSession(expiresAt: expiry);
      await auth.initialize();
      expect(api.profileCalls, 1);
      expect(auth.session!.expiresAt, expiry);
      await auth.rename('new_name');
      await auth.validateSession();
      expect(auth.session!.profile.username, 'new_name');
      expect(auth.session!.expiresAt, expiry);
    },
  );

  test(
    'expired and revoked stored sessions are removed before showing home',
    () async {
      store.value = testSession(
        expiresAt: DateTime.now().subtract(const Duration(seconds: 1)),
      );
      await auth.initialize();
      expect(api.profileCalls, 0);
      expect(auth.session, isNull);
      expect(store.value, isNull);
      store.value = testSession();
      api.revoked = true;
      await auth.initialize();
      expect(auth.session, isNull);
      expect(store.value, isNull);
    },
  );

  test(
    'network errors at startup allow retry without deleting saved session',
    () async {
      store.value = testSession();
      api.offline = true;
      await auth.initialize();
      expect(auth.session, isNull);
      expect(auth.startupError, isNotNull);
      expect(store.value, isNotNull);
      api.offline = false;
      await auth.initialize();
      expect(auth.session, isNotNull);
      expect(auth.startupError, isNull);
    },
  );

  test(
    'wrong current password keeps valid session; revoked session signs out',
    () async {
      store.value = testSession();
      await auth.initialize();
      await expectLater(
        auth.changePassword('wrong', testPassword),
        throwsA(isA<AuthFailure>()),
      );
      expect(auth.session, isNotNull);
      await expectLater(auth.rotateCodes('wrong'), throwsA(isA<AuthFailure>()));
      expect(auth.session, isNotNull);
      api.revoked = true;
      await expectLater(
        auth.rotateCodes(testPassword),
        throwsA(isA<AuthFailure>()),
      );
      expect(auth.session, isNull);
      expect(store.value, isNull);
    },
  );

  test(
    'password change clears session and requires login with new password',
    () async {
      store.value = testSession();
      await auth.initialize();
      await auth.changePassword(testPassword, 'A different river lantern 823!');
      expect(auth.session, isNull);
      expect(store.value, isNull);
      await auth.login(testCidn, 'A different river lantern 823!');
      expect(auth.session, isNotNull);
    },
  );

  test(
    'code replacement keeps expiry; recovery returns CIDN without logging in',
    () async {
      store.value = testSession();
      await auth.initialize();
      final expiry = auth.session!.expiresAt;
      await auth.rotateCodes(testPassword);
      expect(auth.pendingCodes, isNotNull);
      expect(auth.session!.expiresAt, expiry);
      auth.acknowledgeCodes();
      await auth.logout();
      await auth.recover(testCodes().codes.first, testPassword);
      expect(auth.session, isNull);
      expect(auth.loginCidn, testCidn);
      expect(auth.pendingCodes, isNotNull);
    },
  );

  test(
    'periodic check detects other-device login, outage does not sign out',
    () async {
      store.value = testSession();
      await auth.initialize();
      api.offline = true;
      await auth.validateSession();
      expect(auth.session, isNotNull);
      expect(auth.warning, isNotNull);
      api.offline = false;
      api.revoked = true;
      await auth.validateSession();
      expect(auth.session, isNull);
      expect(store.value, isNull);
    },
  );

  test('secure-storage failure never loses signup recovery codes', () async {
    store.failWrite = true;
    await auth.initialize();
    await auth.register('alice', testPassword);
    expect(auth.warning, isNotNull);
    expect(auth.pendingCodes, isNotNull);
    expect(auth.session, isNotNull);
    expect(store.value, isNull);
  });

  test(
    'secure-storage read failure does not silently start a new session',
    () async {
      store.failRead = true;
      await auth.initialize();
      expect(auth.startupError, isNotNull);
      expect(auth.session, isNull);
    },
  );

  test('late profile failure cannot sign out a newer login', () async {
    store.value = testSession();
    await auth.initialize();
    final reply = Completer<AccountProfile>();
    api.profileReply = () => reply.future;
    final oldCheck = auth.validateSession();
    await auth.logout();
    await auth.login(testCidn, testPassword);
    reply.completeError(const AuthFailure('unauthorized', status: 401));
    await oldCheck;
    expect(auth.session, isNotNull);
  });

  testWidgets('session expires while app remains open', (tester) async {
    store.value = testSession(
      expiresAt: DateTime.now().add(const Duration(seconds: 2)),
    );
    await auth.initialize();
    expect(auth.session, isNotNull);
    await tester.pump(const Duration(seconds: 3));
    expect(auth.session, isNull);
  });

  test(
    'an old pending storage deletion cannot erase a subsequent login',
    () async {
      auth.dispose();
      final delayed = DelayedClearStore()..value = testSession();
      auth = AuthController(api: api, store: delayed);
      await auth.initialize();
      api.revoked = true;
      final checking = auth.validateSession();
      await delayed.deleting.future;
      final login = auth.login(testCidn, testPassword);
      delayed.allowDelete.complete();
      await checking;
      await login;
      expect(auth.session, isNotNull);
      expect(delayed.value, isNotNull);
    },
  );
}
