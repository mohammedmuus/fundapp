import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundapp/api/api_client.dart';
import 'package:fundapp/api/token_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/memory_token_store.dart';

const baseUrl = 'http://test.invalid';
const subscriptions = '/api/v1/subscriptions/';

http.Response jsonResponse(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('login saves both tokens', () async {
    final store = MemoryTokenStore();
    final api = ApiClient(
      baseUrl: baseUrl,
      tokens: store,
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/login/');
        return jsonResponse({'access': 'a1', 'refresh': 'r1'}, 200);
      }),
    );

    await api.login('client1', 'practice');

    final saved = await store.read();
    expect(saved?.access, 'a1');
    expect(saved?.refresh, 'r1');
  });

  test('wrong password throws and saves nothing', () async {
    final store = MemoryTokenStore();
    final api = ApiClient(
      baseUrl: baseUrl,
      tokens: store,
      httpClient: MockClient(
        (request) async => jsonResponse({'detail': 'No active account'}, 401),
      ),
    );

    await expectLater(
      api.login('client1', 'wrong'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
    expect(await store.read(), isNull);
  });

  test('two expired requests share one refresh and both retry', () async {
    final store = MemoryTokenStore(const Tokens(access: 'old', refresh: 'r1'));
    var refreshCalls = 0;
    final api = ApiClient(
      baseUrl: baseUrl,
      tokens: store,
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/refresh/') {
          refreshCalls += 1;
          return jsonResponse({'access': 'new', 'refresh': 'r2'}, 200);
        }
        if (request.headers['Authorization'] == 'Bearer new') {
          return jsonResponse({
            'count': 0,
            'next': null,
            'previous': null,
            'results': <Object>[],
          }, 200);
        }
        return jsonResponse({'detail': 'expired'}, 401);
      }),
    );

    final results = await Future.wait([
      api.getJson(subscriptions),
      api.getJson(subscriptions),
    ]);

    expect(results, hasLength(2));
    expect(refreshCalls, 1);
    expect((await store.read())?.refresh, 'r2');
  });

  test('rejected refresh clears tokens and ends the session', () async {
    final store = MemoryTokenStore(const Tokens(access: 'old', refresh: 'r1'));
    final api = ApiClient(
      baseUrl: baseUrl,
      tokens: store,
      httpClient: MockClient(
        (request) async => jsonResponse({'detail': 'expired'}, 401),
      ),
    );

    await expectLater(
      api.getJson(subscriptions),
      throwsA(isA<SessionExpired>()),
    );
    expect(await store.read(), isNull);
  });
}
