import 'package:flutter_test/flutter_test.dart';
import 'package:fundapp/util/format.dart';

void main() {
  test('formats shillings with thousands separators and keeps cents', () {
    expect(formatTzs('150000.00'), 'TZS 150,000.00');
    expect(formatTzs('99000000'), 'TZS 99,000,000');
    expect(formatTzs('500.50'), 'TZS 500.50');
    expect(formatTzs('-1250.00'), 'TZS -1,250.00');
  });
}
