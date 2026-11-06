import 'package:flutter/material.dart';

import '../../../app/router/app_page_route.dart';
import '../v2/card_v2.dart';
import 'options_section.dart';

/// A row of a settings card: a [RowV2] (title, grey line, value on the
/// right, an arrow when it opens something) over a hairline.
class OptionsSettingsRow extends StatelessWidget {
  const OptionsSettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.value,
    this.trailing,
    this.leadingIconPath,
    this.tintLeadingIcon = false,
    this.danger = false,
    this.withDivider = true,
    this.onTap,
    this.navigateTo,
  });

  final String title;
  final String? subtitle;

  /// The grey line in another colour (red for a warning).
  final Color? subtitleColor;

  /// Grey words on the right ("On", "@alice").
  final String? value;

  /// Instead of the value (a switch, a turned arrow).
  final Widget? trailing;
  final String? leadingIconPath;

  /// Paints a coloured picture in the row's ink (the black icons' look).
  final bool tintLeadingIcon;

  /// Red words without an arrow (Log out, Delete account).
  final bool danger;
  final bool withDivider;
  final VoidCallback? onTap;

  /// The page the row pushes; [onTap] otherwise.
  final Widget? navigateTo;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      RowV2(
        title: title,
        subtitle: subtitle,
        subtitleColor: subtitleColor,
        value: value,
        trailing: trailing,
        iconPath: leadingIconPath,
        tint: tintLeadingIcon,
        danger: danger,
        arrow: !danger,
        onTap: navigateTo != null
            ? () => Navigator.push(context, appRoute<void>(navigateTo!))
            : onTap,
      ),
      if (withDivider) const OptionsDivider(),
    ],
  );
}
