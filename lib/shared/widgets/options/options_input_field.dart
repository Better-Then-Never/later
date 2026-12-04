import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../v2/card_v2.dart';
import 'options_section.dart';

/// The "Fields card" of the settings pages: one card holding the
/// [OptionsInputField]s, hairlines between them, a grey note under it.
class OptionsFieldCard extends StatelessWidget {
  const OptionsFieldCard({super.key, required this.children, this.footer});

  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardV2Rows(indent: 16, children: children),
        if (footer case final footer?) OptionsNote(footer),
      ],
    ),
  );
}

/// One field of an [OptionsFieldCard]: a small grey label over the typed
/// words (shown once there are any; the hint before), and under them the
/// [status] line and the "11 / 30" counter when there is a [maxLength].
class OptionsInputField extends StatelessWidget {
  const OptionsInputField({
    super.key,
    required this.controller,
    required this.hintText,
    this.label,
    this.prefix,
    this.status,
    this.obscureText = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hintText;

  /// Over the typed words; the hint when null.
  final String? label;

  /// Grey words before the typed ones ("@").
  final String? prefix;

  /// Under the field, left of the counter ("@alice is free").
  final Widget? status;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Most characters the field takes (the rules' limit); none when null.
  final int? maxLength;
  final int? minLines;
  final int? maxLines;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final words = AppTextStyles.body.copyWith(
      fontSize: 16,
      color: palette.textPrimary,
    );
    final small = AppTextStyles.body.copyWith(
      fontSize: 12,
      height: 1.2,
      color: palette.textSecondary,
    );
    // Compact and steady (owner, 3 Dec: the fields had room all around and
    // grew when typing began): the label is always there, the counter on
    // its line, the status under the words only when there is one.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final max = maxLength;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(label ?? hintText, style: small)),
                  if (max != null)
                    Text(
                      context.l10n.commonCharCounter(
                        value.text.characters.length,
                        max,
                      ),
                      style: small.copyWith(color: palette.textTertiary),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (prefix case final prefix?)
                    Text(
                      prefix,
                      style: words.copyWith(color: palette.textSecondary),
                    ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      obscureText: obscureText,
                      enableSuggestions: !obscureText,
                      autocorrect: !obscureText,
                      keyboardType: keyboardType,
                      autofillHints: autofillHints,
                      textInputAction: textInputAction,
                      textCapitalization: textCapitalization,
                      onChanged: onChanged,
                      onSubmitted: onSubmitted,
                      maxLength: maxLength,
                      minLines: minLines,
                      maxLines: maxLines,
                      autofocus: autofocus,
                      cursorColor: AppColors.brandGreen,
                      style: words,
                      decoration: InputDecoration(
                        hintText: hintText,
                        hintStyle: words.copyWith(color: palette.textMuted),
                        // The counter is drawn on the label's line instead.
                        counterText: '',
                        isCollapsed: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 2),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
              if (status case final status?)
                Padding(padding: const EdgeInsets.only(top: 3), child: status),
            ],
          ),
        );
      },
    );
  }
}
