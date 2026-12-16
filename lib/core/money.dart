/// Formats [value] as Philippine pesos with grouped thousands and no
/// trailing decimals: 48250 -> ₱48,250, -1240 -> −₱1,240.
String formatPeso(num value) {
  final negative = value < 0;
  final cents = (value.abs() * 100).round();
  final whole = (cents ~/ 100).toString();
  final centavos = cents % 100;

  final buffer = StringBuffer(groupThousands(whole));
  final formatted =
      centavos == 0 ? '₱$buffer' : '₱$buffer.${centavos.toString().padLeft(2, '0')}';
  return negative ? '−$formatted' : formatted;
}

/// Groups a run of digits in threes: 1234567 -> 1,234,567.
String groupThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
