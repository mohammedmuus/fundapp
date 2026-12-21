import 'package:flutter_test/flutter_test.dart';
import 'package:fundapp/main.dart';

void main() {
  testWidgets('home screen shows the environment', (tester) async {
    await tester.pumpWidget(const FundApp());

    expect(find.text('FundApp'), findsOneWidget);
    expect(find.text('Environment: dev'), findsOneWidget);
  });
}
