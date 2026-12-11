import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/v2/card_v2.dart';

/// Frame of every settings page: the white header card with a back arrow
/// (and a word such as "Save" on the right), a grey line saying what the
/// page is for, the scrolling cards 12 dp under the header, and a
/// full-width pill at the end when the page has one action.
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.title,
    this.description,
    required this.children,
    this.trailing,
    this.canGoBack = true,
    this.buttonText,
    this.onButton,
    this.busy = false,
    this.destructive = false,
  });

  final String title;
  final String? description;
  final List<Widget> children;

  /// On the right of the title (a [PageHeaderTextButton]).
  final Widget? trailing;

  /// Off on a page one cannot leave (Complete profile).
  final bool canGoBack;

  /// The pill at the end (e.g. "Send confirmation link"); none when null.
  final String? buttonText;
  final VoidCallback? onButton;
  final bool busy;

  /// The pill deletes something (red).
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      body: Column(
        children: [
          PageHeaderV2(
            title: title,
            onBack: canGoBack ? () => Navigator.of(context).maybePop() : null,
            backLabel: context.l10n.commonBack,
            trailing: trailing,
          ),
          ExpandedUnderHeader(
            child: ListView(
              clipBehavior: Clip.none,
              padding: EdgeInsets.fromLTRB(
                0,
                12,
                0,
                MediaQuery.paddingOf(context).bottom + 40,
              ),
              children: [
                if (description case final words?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                    child: Text(
                      words,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 15,
                        height: 1.33,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ...children,
                if (buttonText case final label?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: PillV2(
                        label: label,
                        onTap: onButton,
                        danger: destructive,
                        busy: busy,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grey explanatory text between the cards of a settings page.
class SettingsNote extends StatelessWidget {
  const SettingsNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      OptionsNote(text, padding: const EdgeInsets.fromLTRB(28, 0, 28, 14));
}

/// A card with only words: the note of a page that has nothing to change
/// (Email and Password of a Google account).
class SettingsTextCard extends StatelessWidget {
  const SettingsTextCard(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
    child: CardV2(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        style: AppTextStyles.body.copyWith(
          fontSize: 14,
          height: 1.35,
          color: context.palette.textSecondary,
        ),
      ),
    ),
  );
}

/// One option of a single choice (theme, starting camera): a green check
/// marks the selected one.
class SettingsChoiceRow extends StatelessWidget {
  const SettingsChoiceRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.withDivider = true,
    this.soon = false,
  });

  final String title;

  /// A grey line under the title (what the option means).
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool withDivider;

  /// Not yet: "Soon" instead of the tick, and no tap.
  final bool soon;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        selected: selected,
        child: RowV2(
          title: title,
          subtitle: subtitle,
          onTap: soon ? null : onTap,
          arrow: false,
          value: soon ? context.l10n.settingsSoon : null,
          trailing: selected && !soon
              ? Image.asset(
                  AppIcons.profileDone,
                  width: 22,
                  color: AppColors.brandGreen,
                )
              : null,
        ),
      ),
      if (withDivider) const OptionsDivider(),
    ],
  );
}
