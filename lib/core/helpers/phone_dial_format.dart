class PhoneDialFormat {
  const PhoneDialFormat._();

  static const _countryCode = '20';

  static String? international(String? raw) {
    final digits = raw?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    if (digits.isEmpty) return null;
    if (digits.startsWith('00')) return digits.substring(2);
    if (digits.startsWith(_countryCode)) return digits;
    if (digits.startsWith('0')) return '$_countryCode${digits.substring(1)}';
    return '$_countryCode$digits';
  }

  static Uri? dialUri(String? raw) {
    final number = international(raw);
    return number == null ? null : Uri.parse('tel:+$number');
  }
}
