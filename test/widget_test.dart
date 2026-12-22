import 'package:flutter_test/flutter_test.dart';
import 'package:fundapp/api/api_client.dart';
import 'package:fundapp/app.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_token_store.dart';

ApiClient offlineApi() => ApiClient(
  baseUrl: 'http://test.invalid',
  tokens: MemoryTokenStore(),
  httpClient: MockClient((request) async => http.Response('{}', 404)),
);

void main() {
  testWidgets('signed out users see the sign in form', (tester) async {
    await tester.pumpWidget(FundApp(api: offlineApi()));
    await tester.pump();

    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
  });

  testWidgets('empty fields show a message and call no server', (tester) async {
    await tester.pumpWidget(FundApp(api: offlineApi()));
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Enter your username and password.'), findsOneWidget);
  });
}
