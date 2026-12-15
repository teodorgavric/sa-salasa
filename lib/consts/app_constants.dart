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
}
