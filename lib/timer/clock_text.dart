import 'package:flutter/services.dart';

/// Formats [d] as m:ss, or h:mm:ss from an hour up. Rounds up, so it reads
/// 0:00 only when time is really up.
String formatClock(Duration d) {
  final totalSeconds = (d.inMilliseconds / 1000).ceil();
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds ~/ 60) % 60;
  final seconds = totalSeconds % 60;
  return hours > 0
      ? '$hours:${_two(minutes)}:${_two(seconds)}'
      : '$minutes:${_two(seconds)}';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Typed time entry that fills from the right, like a microwave: the last
/// two digits are seconds, the two before are minutes, the rest are hours.
/// So "5" is 0:05, "1230" is 12:30 and "13000" is 1:30:00.
abstract final class ClockDigits {
  static const maxDigits = 6;

  /// The digits as they should be shown while typing, or '' for none.
  static String display(String digits) {
    if (digits.isEmpty) return '';
    final (h, m, s) = _split(digits);
    return h.isEmpty ? '${int.parse(m)}:$s' : '${int.parse(h)}:$m:$s';
  }

  /// The digits as a duration, or null for none. Minutes and seconds above
  /// 59 carry over, so "90" is 1:30.
  static Duration? parse(String digits) {
    if (digits.isEmpty) return null;
    final (h, m, s) = _split(digits);
    return Duration(
      hours: h.isEmpty ? 0 : int.parse(h),
      minutes: int.parse(m),
      seconds: int.parse(s),
    );
  }

  static (String, String, String) _split(String digits) {
    final padded = digits.padLeft(3, '0');
    final s = padded.substring(padded.length - 2);
    final rest = padded.substring(0, padded.length - 2);
    final m = rest.length <= 2 ? rest : rest.substring(rest.length - 2);
    final h = rest.length <= 2 ? '' : rest.substring(0, rest.length - 2);
    return (h, m, s);
  }
}

/// Keeps a text field to at most [ClockDigits.maxDigits] digits, shown with
/// colons as [ClockDigits.display] lays them out, cursor at the end.
class ClockDigitsFormatter extends TextInputFormatter {
  /// The bare digits of a formatted value.
  static String digitsOf(String text) => text.replaceAll(RegExp(r'\D'), '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = digitsOf(newValue.text).replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > ClockDigits.maxDigits) {
      digits = digits.substring(0, ClockDigits.maxDigits);
    }
    final text = ClockDigits.display(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
