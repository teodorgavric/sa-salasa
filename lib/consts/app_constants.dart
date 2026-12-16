class AppConstants {
  static const String appName = 'Sa salaša';

  static const String logoPath = 'assets/images/logo.png';
  static const String appIconPath = 'assets/images/app_icon.png';

  // 1200 -> "1.200 din", 99.5 -> "99,50 din"
  static String formatPrice(double price) {
    final negative = price < 0;
    final fixed = price.abs().toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts[0];
    final decimals = parts[1];

    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write('.');
      buffer.write(whole[i]);
    }

    final sign = negative ? '-' : '';
    final suffix = decimals == '00' ? '' : ',$decimals';
    return '$sign$buffer$suffix din';
  }

  // Srpska množina: 1 proizvod, 2 proizvoda, 5 proizvoda (11–14 su "many").
  static String plural(int count, String one, String few, String many) {
    final lastTwo = count % 100;
    final last = count % 10;
    if (last == 1 && lastTwo != 11) return '$count $one';
    if (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)) {
      return '$count $few';
    }
    return '$count $many';
  }

  // 2026-12-09 17:05 -> "09.12.2026. 17:05"
  static String formatDateTime(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}.${two(date.month)}.${date.year}. '
        '${two(date.hour)}:${two(date.minute)}';
  }

  // Poslednjih 6 znakova id-ja, npr. "#A1B2C3".
  static String shortOrderNumber(String orderId) {
    final short = orderId.length > 6
        ? orderId.substring(orderId.length - 6)
        : orderId;
    return '#${short.toUpperCase()}';
  }
}
