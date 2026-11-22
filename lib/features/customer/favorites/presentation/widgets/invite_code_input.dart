import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/app_input_decoration.dart';
import '../../../../../generated/l10n.dart';
import '../helpers/invite_code_input_formatter.dart';

class InviteCodeInput extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final bool enabled;

  const InviteCodeInput({
    super.key,
    required this.controller,
    required this.errorText,
    required this.onChanged,
    required this.onSubmitted,
    this.enabled = true,
  });

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty) return;

    controller.value = const InviteCodeInputFormatter().formatEditUpdate(
      controller.value,
      TextEditingValue(text: text),
    );
    onChanged(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: controller,
        enabled: enabled,
        autofocus: true,
        textAlign: TextAlign.center,
        textCapitalization: TextCapitalization.characters,
        textInputAction: TextInputAction.done,
        keyboardType: TextInputType.visiblePassword,
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: const [InviteCodeInputFormatter()],
        onChanged: onChanged,
        onSubmitted: (_) => onSubmitted(),
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: TextStyle(
          fontSize: 24.sp,
          letterSpacing: 6,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
        decoration: AppInputDecoration.build(context, S().inviteCodeHint)
            .copyWith(
              errorText: errorText,
              errorMaxLines: 3,
              suffixIcon: TextButton(
                onPressed: enabled ? _paste : null,
                child: Text(S().pasteInviteCode),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 18.h,
              ),
            ),
      ),
    );
  }
}
