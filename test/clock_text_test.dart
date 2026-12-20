import 'package:flutter_test/flutter_test.dart';
import 'package:sunrise/timer/clock_text.dart';

void main() {
  test('formatClock rounds up and adds hours when needed', () {
    expect(formatClock(const Duration(milliseconds: 1)), '0:01');
    expect(formatClock(const Duration(minutes: 9, seconds: 5)), '9:05');
    expect(formatClock(const Duration(hours: 1, seconds: 3)), '1:00:03');
  });

  test('digits fill from the right', () {
    expect(ClockDigits.display('5'), '0:05');
    expect(ClockDigits.display('1230'), '12:30');
    expect(ClockDigits.display('13000'), '1:30:00');
    expect(ClockDigits.parse('1230'), const Duration(minutes: 12, seconds: 30));
    expect(ClockDigits.parse('13000'), const Duration(hours: 1, minutes: 30));
    expect(ClockDigits.parse('90'), const Duration(minutes: 1, seconds: 30));
    expect(ClockDigits.parse(''), isNull);
  });

  test('the formatter adds colons, drops leading zeros and backspaces', () {
    final f = ClockDigitsFormatter();
    String type(String before, String after) => f
        .formatEditUpdate(
          TextEditingValue(text: before),
          TextEditingValue(text: after),
        )
        .text;
    expect(type('', '1'), '0:01');
    expect(type('0:01', '0:012'), '0:12');
    expect(type('0:12', '0:123'), '1:23');
    expect(type('1:23', '1:2'), '0:12');
    expect(type('', '0'), '');
    expect(type('12:34:56', '12:34:567'), '12:34:56');
  });
}
