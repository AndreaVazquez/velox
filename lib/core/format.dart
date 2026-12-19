/// Number formatting for the current language.
///
/// Spanish follows RAE conventions: four-digit numbers are written together
/// (4582), longer ones are grouped with a narrow space (13 225), the decimal
/// separator is a comma and percentages carry a space (15 %). English uses
/// commas for thousands (4,582), a decimal point and no space (15%).
library;

import '../l10n/lang.dart';

const String kThinSpace = ' ';
const String kNbsp = ' ';
const String kMinus = '−';
const String kTimes = '×';
const String kDivide = '÷';

/// Decimal separator of the current language.
String get kDecimal => isEnglish ? '.' : ',';

String fmtInt(int n) {
  final digits = n.abs().toString();
  final String grouped;
  if (isEnglish) {
    grouped = digits.length <= 3 ? digits : _group(digits, ',');
  } else {
    grouped = digits.length <= 4 ? digits : _group(digits, kThinSpace);
  }
  return n < 0 ? '$kMinus$grouped' : grouped;
}

String _group(String digits, String sep) {
  final buf = StringBuffer();
  final head = digits.length % 3;
  if (head > 0) buf.write(digits.substring(0, head));
  for (var i = head; i < digits.length; i += 3) {
    if (buf.isNotEmpty) buf.write(sep);
    buf.write(digits.substring(i, i + 3));
  }
  return buf.toString();
}

/// Formats [value] with at most [decimals] decimals, dropping trailing zeros
/// unless [fixed] is true.
String fmtNum(num value, {int decimals = 2, bool fixed = false}) {
  if (value is int) return fmtInt(value);
  final fixedStr = value.abs().toStringAsFixed(decimals);
  final parts = fixedStr.split('.');
  var frac = parts.length > 1 ? parts[1] : '';
  if (!fixed) frac = frac.replaceAll(RegExp(r'0+$'), '');
  final whole = fmtInt(int.parse(parts[0]));
  final body = frac.isEmpty ? whole : '$whole$kDecimal$frac';
  final isZero = double.parse(fixedStr) == 0;
  return value < 0 && !isZero ? '$kMinus$body' : body;
}

/// "+3", "−2", "0".
String fmtSigned(int n) => n > 0 ? '+$n' : fmtInt(n);

/// "15 %" in Spanish, "15%" in English.
String fmtPct(num v) => isEnglish ? '${fmtNum(v)}%' : '${fmtNum(v)}$kNbsp%';

/// Whole or decimal euros: "80 €" / "€80".
String fmtEuro(num v) => isEnglish ? '€${fmtNum(v)}' : '${fmtNum(v)}$kNbsp€';

/// Cents with two decimals: "13,57 €" / "€13.57".
String fmtMoney(int cents) {
  final amount = '${fmtInt(cents ~/ 100)}$kDecimal${(cents % 100).toString().padLeft(2, '0')}';
  return isEnglish ? '€$amount' : '$amount$kNbsp€';
}

/// Seconds with one decimal: 3420 ms → "3,4 s" / "3.4 s".
String fmtSeconds(int ms) => '${fmtNum(ms / 1000, decimals: 1, fixed: true)}${kNbsp}s';

/// Returns an int when [v] has no fractional part, so answers like 47.0
/// behave as integers.
num normalize(double v) {
  final rounded = v.roundToDouble();
  return (v - rounded).abs() < 1e-9 ? rounded.toInt() : v;
}

/// Parses what the user typed on the keypad ("46,8" or "46.8").
num? parseTyped(String input) {
  if (input.isEmpty || input == ',' || input == '.') return null;
  return num.tryParse(input.replaceAll(',', '.'));
}

bool sameValue(num a, num b) => (a - b).abs() < 1e-6;

/// Formats keypad input for display, grouping the integer part.
String fmtTyped(String input) {
  if (input.isEmpty) return '';
  final cut = input.indexOf(RegExp(r'[.,]'));
  final whole = cut < 0 ? input : input.substring(0, cut);
  final rest = cut < 0 ? '' : '$kDecimal${input.substring(cut + 1)}';
  final grouped = whole.isEmpty ? '' : fmtInt(int.parse(whole));
  return '$grouped$rest';
}

const _spelledEs = ['cero', 'una', 'dos', 'tres', 'cuatro', 'cinco'];
const _spelledEn = ['zero', 'one', 'two', 'three', 'four', 'five'];

/// Spells small counts ("dos cifras", "two digits").
String spellCount(int n) {
  final words = isEnglish ? _spelledEn : _spelledEs;
  return n >= 0 && n < words.length ? words[n] : '$n';
}
