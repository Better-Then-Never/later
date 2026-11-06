import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../v2/card_v2.dart';

/// A card of settings rows (a [CardV2]) with a [GroupLabelV2] above it and
/// a grey note under it, 16 dp from the screen's edges and 14 dp above the
/// next section.
class OptionsSection extends StatelessWidget {
  const OptionsSection({
    super.key,
    this.title,
    this.trailing,
    this.footer,
    required this.children,
  });

  /// Upper-case label above the card; none for a card on its own.
  final String? title;

  /// On the right of the label ("This phone only").
  final Widget? trailing;

  /// Grey explanation under the card.
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?) GroupLabelV2(title, trailing: trailing),
        CardV2(child: Column(children: children)),
        if (footer case final footer?) OptionsNote(footer),
      ],
    ),
  );
}

/// The grey 13 sp note under a card.
class OptionsNote extends StatelessWidget {
  const OptionsNote(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(12, 8, 12, 0),
  });

  final String text;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Text(
      text,
      style: AppTextStyles.body.copyWith(
        fontSize: 13,
        height: 1.4,
        color: context.palette.textSecondary,
      ),
    ),
  );
}

/// The hairline between the rows of a card, from the words on.
class OptionsDivider extends StatelessWidget {
  const OptionsDivider({super.key, this.indent = 16});

  final double indent;

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: indent,
    color: context.palette.divider,
  );
}

/// A settings row with an on/off switch (Figma "SwitchRowV2"): the title
/// over a grey line, the switch on the right; a tap anywhere toggles it.
class OptionsSwitchRow extends StatelessWidget {
  const OptionsSwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.withDivider = true,
  });

  final String title;
  final String? subtitle;
  final bool value;

  /// Null disables the row.
  final ValueChanged<bool>? onChanged;
  final bool withDivider;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onChanged != null;
    return Column(
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: enabled ? () => onChanged!(!value) : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 16,
                            height: 1.25,
                            color: enabled
                                ? palette.textPrimary
                                : palette.iconMuted,
                          ),
                        ),
                        if (subtitle case final line?)
                          Text(
                            line,
                            style: AppTextStyles.body.copyWith(
                              fontSize: 13,
                              height: 1.25,
                              color: enabled
                                  ? palette.textSecondary
                                  : palette.iconMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppSwitch(value: value, onChanged: onChanged, compact: true),
                ],
              ),
            ),
          ),
        ),
        if (withDivider) const OptionsDivider(),
      ],
    );
  }
}

/// The app's switch: brand green when on, grey when off.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Without the 48 dp tap margin: for rows that toggle it on a tap anywhere.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.onAccent,
      activeTrackColor: AppColors.brandGreen,
      inactiveThumbColor: AppColors.onAccent,
      inactiveTrackColor: context.palette.disabled,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      materialTapTargetSize: compact
          ? MaterialTapTargetSize.shrinkWrap
          : MaterialTapTargetSize.padded,
    );
  }
}
