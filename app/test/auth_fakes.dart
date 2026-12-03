import 'package:connect_mobile/auth/auth_api.dart';
import 'package:connect_mobile/auth/auth_models.dart';
import 'package:connect_mobile/auth/session_store.dart';

const testCidn = '0123456789';
const testPassword = 'Cobalt river lantern 479!';
const testToken = 'abcdefghijklmnopqrstuvwxyz0123456789ABCDEFG';

AccountProfile testProfile([String username = 'alice']) => AccountProfile(
  accountId: '12345678-1234-4234-8234-123456789012',
  username: username,
  cidn: testCidn,
);
AccountSession testSession({String username = 'alice', DateTime? expiresAt}) =>
    AccountSession(
      token: testToken,
      expiresAt: expiresAt ?? DateTime.now().add(const Duration(days: 7)),
      profile: testProfile(username),
    );
RecoveryBundle testCodes() => RecoveryBundle(
  cidn: testCidn,
  codes: List.generate(
    10,
    (i) => '12345678-12345678-12345678-${i.toRadixString(16).padLeft(8, '0')}',
  ),
);

class MemorySessionStore implements SessionStore {
  AccountSession? value;
  bool failWrite = false;
  bool failRead = false;
  @override
  Future<AccountSession?> read() async {
    if (failRead) throw StateError('Storage unavailable');
    return value;
  }

  @override
  Future<void> write(AccountSession session) async {
    if (failWrite) throw StateError('Storage unavailable');
    value = session;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}

class FakeAuthApi extends AuthApi {
  String username = 'alice';
  String password = testPassword;
  bool revoked = false;
  bool offline = false;
  int registerCalls = 0;
  int profileCalls = 0;
  Future<AccountProfile> Function()? profileReply;

  void _available() {
    if (offline) throw const AuthFailure('network');
  }

  void _signedIn() {
    _available();
    if (revoked) throw const AuthFailure('unauthorized', status: 401);
  }

  void _password(String value) {
    _signedIn();
    if (value != password) throw const AuthFailure('unauthorized', status: 401);
  }

  @override
  Future<(AccountSession, RecoveryBundle)> register(
    String username,
    String password,
  ) async {
    _available();
    registerCalls++;
    this.username = username.toLowerCase();
    this.password = password;
    revoked = false;
    return (testSession(username: this.username), testCodes());
  }

  @override
  Future<AccountSession> login(String cidn, String password) async {
    _available();
    if (cidn != testCidn || password != this.password) {
      throw const AuthFailure('unauthorized', status: 401);
    }
    revoked = false;
    return testSession(username: username);
  }

  @override
  Future<AccountProfile> profile(String token) async {
    profileCalls++;
    if (profileReply != null) return profileReply!();
    _signedIn();
    return testProfile(username);
  }

  @override
  Future<AccountProfile> rename(String token, String username) async {
    _signedIn();
    this.username = username.toLowerCase();
    return testProfile(this.username);
  }

  @override
  Future<void> logout(String token) async {
    _signedIn();
    revoked = true;
  }

  @override
  Future<void> changePassword(
    String token,
    String current,
    String password,
  ) async {
    _password(current);
    this.password = password;
    revoked = true;
  }

  @override
  Future<RecoveryBundle> rotateCodes(
    String token,
    String cidn,
    String password,
  ) async {
    _password(password);
    return testCodes();
  }

  @override
  Future<RecoveryBundle> recover(String code, String password) async {
    _available();
    this.password = password;
    revoked = true;
    return testCodes();
  }
}
