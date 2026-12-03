import 'dart:convert';
import 'dart:io';

import 'package:connect_mobile/auth/auth_api.dart';
import 'package:connect_mobile/auth/auth_models.dart';
import 'package:connect_mobile/auth/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_fakes.dart';

void main() {
  late HttpServer server;
  late AuthApi api;
  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    api = AuthApi(baseUrl: Uri.parse('http://127.0.0.1:${server.port}'));
  });
  tearDown(() async {
    await server.close(force: true);
  });

  test('all eight v1 account endpoints send contract JSON and bearer headers over HTTP', () async {
    final calls = <(String, String, Map<String, dynamic>, String?)>[];
    server.listen((request) async {
      final raw = await utf8.decoder.bind(request).join();
      final body = raw.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;
      calls.add((
        request.method,
        request.uri.path,
        body,
        request.headers.value('authorization'),
      ));
      expect(request.uri.hasQuery, isFalse);
      final payload = switch ((request.method, request.uri.path)) {
        ('POST', '/v1/accounts') => {
          ...testSession().toJson(),
          'recovery_codes': testCodes().codes,
        },
        ('POST', '/v1/sessions') => testSession().toJson(),
        ('GET', '/v1/me') || ('PATCH', '/v1/me') => testProfile().toJson(),
        ('POST', '/v1/recovery') => {
          'cidn': testCidn,
          'recovery_codes': testCodes().codes,
        },
        ('POST', '/v1/me/recovery-codes') => {
          'recovery_codes': testCodes().codes,
        },
        _ => <String, dynamic>{},
      };
      request.response.statusCode = request.uri.path == '/v1/accounts'
          ? 201
          : payload.isEmpty
          ? 204
          : 200;
      request.response.headers.contentType = ContentType.json;
      if (payload.isNotEmpty) request.response.write(jsonEncode(payload));
      await request.response.close();
    });
    final store = MemorySessionStore();
    final auth = AuthController(api: api, store: store);
    addTearDown(auth.dispose);
    await auth.initialize();
    await auth.register('alice', testPassword);
    expect(auth.pendingCodes!.codes.length, 10);
    auth.acknowledgeCodes();
    await auth.rename('alice');
    await auth.validateSession();
    await auth.rotateCodes(testPassword);
    auth.acknowledgeCodes();
    await auth.changePassword(testPassword, testPassword);
    expect(auth.session, isNull);
    await auth.recover(testCodes().codes.first, testPassword);
    expect(auth.session, isNull);
    auth.acknowledgeCodes();
    await auth.login(testCidn, testPassword);
    await auth.logout();
    expect(calls.map((r) => '${r.$1} ${r.$2}'), [
      'POST /v1/accounts',
      'PATCH /v1/me',
      'GET /v1/me',
      'POST /v1/me/recovery-codes',
      'POST /v1/me/password',
      'POST /v1/recovery',
      'POST /v1/sessions',
      'DELETE /v1/sessions/current',
    ]);
    expect(calls[0].$3, {'username': 'alice', 'password': testPassword});
    expect(calls[1].$3, {'username': 'alice'});
    expect(calls[3].$3, {'current_password': testPassword});
    expect(calls[4].$3, {
      'current_password': testPassword,
      'new_password': testPassword,
    });
    expect(calls[5].$3, {
      'recovery_code': testCodes().codes.first,
      'new_password': testPassword,
    });
    expect(calls[6].$3, {'cidn': testCidn, 'password': testPassword});
    for (final index in [0, 5, 6]) {
      expect(calls[index].$4, isNull);
    }
    for (final index in [1, 2, 3, 4, 7]) {
      expect(calls[index].$4, 'Bearer $testToken');
    }
  });

  for (final (status, code) in [
    (400, 'invalid_request'),
    (401, 'unauthorized'),
    (409, 'conflict'),
    (429, 'rate_limited'),
    (503, 'unavailable'),
    (504, 'unavailable'),
  ]) {
    test(
      'HTTP $status becomes a safe error even with HTML or sensitive response content',
      () async {
        server.listen((request) async {
          request.response.statusCode = status;
          request.response.headers.set('retry-after', '60');
          request.response.write('<html>secret server details</html>');
          await request.response.close();
        });
        await expectLater(
          api.login(testCidn, testPassword),
          throwsA(
            isA<AuthFailure>()
                .having((e) => e.code, 'code', code)
                .having((e) => e.status, 'status', status)
                .having(
                  (e) => e.toString().contains('secret'),
                  'redaction',
                  isFalse,
                ),
          ),
        );
      },
    );
  }

  test('redirects are rejected instead of forwarding authorization', () async {
    var calls = 0;
    server.listen((request) async {
      calls++;
      request.response.statusCode = 302;
      request.response.headers.set('location', '/redirect-target');
      await request.response.close();
    });
    await expectLater(api.profile(testToken), throwsA(isA<AuthFailure>()));
    expect(calls, 1);
  });

  test('slow responses time out without retrying a mutation', () async {
    var calls = 0;
    server.listen((request) {
      calls++;
    });
    final short = AuthApi(
      baseUrl: api.baseUrl,
      timeout: const Duration(milliseconds: 80),
    );
    await expectLater(
      short.register('alice', testPassword),
      throwsA(isA<AuthFailure>().having((e) => e.code, 'code', 'timeout')),
    );
    expect(calls, 1);
  });

  test('oversized and malformed successful responses are rejected', () async {
    var calls = 0;
    server.listen((request) async {
      request.response.write(
        calls++ == 0 ? 'x' * 65537 : jsonEncode({'token': 'invalid'}),
      );
      await request.response.close();
    });
    await expectLater(
      api.login(testCidn, testPassword),
      throwsA(isA<AuthFailure>()),
    );
    await expectLater(
      api.login(testCidn, testPassword),
      throwsA(isA<AuthFailure>()),
    );
  });

  test(
    'remote HTTP and origins with credentials, paths or queries are rejected',
    () {
      for (final value in [
        'http://example.com',
        'https://user:password@example.com',
        'https://example.com/v1',
        'https://example.com?token=secret',
      ]) {
        expect(() => AuthApi(baseUrl: Uri.parse(value)), throwsArgumentError);
      }
    },
  );

  test('validation preserves zeros, rejects repeated CIDNs, accepts Unicode passwords', () {
    expect(cidnError('0123456789'), isNull);
    expect(cidnError('1111111111'), isNotNull);
    expect(cidnError('1234'), isNotNull);
    expect(newPasswordError('🦉' * 15), isNull);
    expect(newPasswordError('x' * 129), isNotNull);
    expect(recoveryCodeError(testCodes().codes.first.toUpperCase()), isNull);
  });
  test('untrusted HTTPS certificates are rejected', () async {
    final temp = await Directory.systemTemp.createTemp('connect-tls-test-');
    final cert = '${temp.path}/server.crt';
    final key = '${temp.path}/server.key';
    final generated = await Process.run('openssl', [
      'req',
      '-x509',
      '-newkey',
      'rsa:2048',
      '-nodes',
      '-days',
      '1',
      '-subj',
      '/CN=localhost',
      '-keyout',
      key,
      '-out',
      cert,
    ]);
    expect(generated.exitCode, 0);
    final context = SecurityContext()
      ..useCertificateChain(cert)
      ..usePrivateKey(key);
    final tls = await HttpServer.bindSecure(
      InternetAddress.loopbackIPv4,
      0,
      context,
    );
    addTearDown(() async {
      await tls.close(force: true);
      await temp.delete(recursive: true);
    });
    tls.listen((request) async {
      await request.response.close();
    }, onError: (Object _) {});
    final secureApi = AuthApi(
      baseUrl: Uri.parse('https://localhost:${tls.port}'),
    );
    await expectLater(
      secureApi.profile(testToken),
      throwsA(isA<AuthFailure>().having((e) => e.code, 'code', 'network')),
    );
  });
}
