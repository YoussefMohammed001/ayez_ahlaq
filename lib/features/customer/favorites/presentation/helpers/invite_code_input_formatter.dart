import 'package:flutter/services.dart';
import '../../domain/services/invite_code_parser.dart';

class InviteCodeInputFormatter extends TextInputFormatter {
  const InviteCodeInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned = InviteCodeParser.normalize(newValue.text);
    final limited = cleaned.length > InviteCodeParser.maxLength
        ? cleaned.substring(0, InviteCodeParser.maxLength)
        : cleaned;

    return TextEditingValue(
      text: limited,
      selection: TextSelection.collapsed(offset: limited.length),
    );
  }
}
