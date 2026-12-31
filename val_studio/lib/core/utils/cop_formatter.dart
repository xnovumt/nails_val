class CopFormatter {
  /// Formats a numeric amount in Colombian Pesos using dot thousands separators,
  /// e.g. 140000 -> "$140.000" (or "$140.000 COP" when [withCurrency] is true).
  static String format(num amount, {bool withCurrency = false}) {
    final rounded = amount.round();
    final isNegative = rounded < 0;
    final digits = rounded.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && (remaining - 1) % 3 == 0) {
        buffer.write('.');
      }
    }

    final prefix = isNegative ? '-\$' : '\$';
    final suffix = withCurrency ? ' COP' : '';
    return '$prefix${buffer.toString()}$suffix';
  }
}
