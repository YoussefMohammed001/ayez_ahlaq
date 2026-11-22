class InviteCodeParser {
  const InviteCodeParser._();

  static const int minLength = 4;
  static const int maxLength = 12;

  static String normalize(String raw) {
    var text = raw.trim();
    if (text.contains('/')) {
      final path = text.split(RegExp(r'[?#]')).first;
      final segments = path.split('/').where((segment) => segment.isNotEmpty);
      if (segments.isNotEmpty) text = segments.last;
    }
    return text.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  }

  static bool isComplete(String code) =>
      code.length >= minLength && code.length <= maxLength;
}
