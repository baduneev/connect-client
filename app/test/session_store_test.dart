import 'package:connect_mobile/auth/session_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('secure record restores session, excludes codes/passwords, and is scoped to API origin', () async {
    final store = SecureSessionStore('https://connect.example');
    await store.write(testSession());
    final records = await const FlutterSecureStorage().readAll();
    expect(records.length, 1);
    final saved = records.values.single;
    expect(saved.contains('recovery_codes'), isFalse);
    expect(saved.contains(testPassword), isFalse);
    expect((await store.read())!.profile.cidn, testCidn);
    expect(
      await SecureSessionStore('https://different.example').read(),
      isNull,
    );
    await store.clear();
    expect(await store.read(), isNull);
  });

  test(
    'corrupted secure record is removed without exposing its contents',
    () async {
      final store = SecureSessionStore('https://connect.example');
      await store.write(testSession());
      final storage = const FlutterSecureStorage();
      final key = (await storage.readAll()).keys.single;
      await storage.write(key: key, value: 'malformed secret');
      expect(await store.read(), isNull);
      expect(await storage.readAll(), isEmpty);
    },
  );
}
