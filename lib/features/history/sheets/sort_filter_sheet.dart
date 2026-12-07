import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../capsule_labels.dart';
import '../history_controller.dart';
import '../history_index.dart';
import '../widgets/choice_segments.dart';
import 'history_sheet.dart';

/// "Sort and filter" of "My capsules" (Figma page 22): the order, then
/// what to keep (state, what opens it, who sees it, who made it, the pin's
/// colour, favourites). It changes a draft; the green button says how many
/// capsules that leaves and puts the draft on the page.
class SortFilterSheet extends StatefulWidget {
  const SortFilterSheet({
    super.key,
    required this.controller,
    required this.count,
  });

  final HistoryController controller;

  /// How many capsules of the page [draft] would show.
  final int Function(HistoryController draft) count;

  static Future<void> show(
    BuildContext context, {
    required HistoryController controller,
    required int Function(HistoryController draft) count,
  }) => showEdgeSheet<void>(
    context,
    (_) => SortFilterSheet(controller: controller, count: count),
  );

  @override
  State<SortFilterSheet> createState() => _SortFilterSheetState();
}

class _SortFilterSheetState extends State<SortFilterSheet> {
  late final HistoryController _draft = widget.controller.draft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _apply() {
    widget.controller.copyChoices(_draft);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _draft,
    builder: (context, _) {
      final l10n = context.l10n;
      final palette = context.palette;
      final d = _draft;
      final any = l10n.historyFilterAny;
      return HistorySheet(
        title: l10n.historySortTitle,
        footer: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              _SheetButton(
                label: l10n.historyReset,
                onTap: d.resetAll,
                solid: false,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SheetButton(
                  label: l10n.historyShowCount(widget.count(d)),
                  onTap: _apply,
                  solid: true,
                ),
              ),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Label(l10n.historySortBy),
              // The newest first is how the page already is.
              ChoiceSegments<HistorySort>(
                values: [
                  (HistorySort.none, l10n.historySortShortNewest),
                  (HistorySort.oldest, l10n.historySortShortOldest),
                  (HistorySort.closest, l10n.historySortShortNearest),
                  (HistorySort.farthest, l10n.historySortShortFarthest),
                ],
                selected: d.sort == HistorySort.newest
                    ? HistorySort.none
                    : d.sort,
                onChanged: d.setSort,
              ),
              _Label(l10n.historyFilterState),
              ChoiceSegments<HistoryStateFilter?>(
                values: [
                  (null, any),
                  (HistoryStateFilter.waiting, l10n.historyWaitingTitle),
                  (HistoryStateFilter.opened, l10n.historyChipOpened),
                ],
                selected: d.stateFilter,
                onChanged: d.setStateFilter,
              ),
              _Label(l10n.historyFilterOpens),
              ChoiceSegments<CapsuleLockKind?>(
                values: [
                  (null, any),
                  for (final kind in CapsuleLockKind.values)
                    (kind, kind.label(l10n)),
                ],
                selected: d.lockFilter,
                onChanged: d.setLockFilter,
              ),
              _Label(l10n.historyFilterWho),
              ChoiceSegments<CapsulePrivacy?>(
                values: [
                  (null, any),
                  for (final privacy in const [
                    CapsulePrivacy.public,
                    CapsulePrivacy.friends,
                    CapsulePrivacy.private,
                  ])
                    (privacy, privacy.whoLabel(l10n)),
                ],
                selected: d.privacyFilter,
                onChanged: d.setPrivacyFilter,
              ),
              _Label(l10n.historyFilterMade),
              ChoiceSegments<HistoryMadeFilter?>(
                values: [
                  (null, any),
                  (HistoryMadeFilter.alone, l10n.historyMadeAlone),
                  (HistoryMadeFilter.withFriends, l10n.historyMadeWithFriends),
                ],
                selected: d.madeFilter,
                onChanged: d.setMadeFilter,
              ),
              _Label(l10n.historyFilterPinColour),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final color in const [
                      CapsuleColor.red,
                      CapsuleColor.orange,
                      CapsuleColor.yellow,
                      CapsuleColor.green,
                      CapsuleColor.blue,
                      CapsuleColor.purple,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _PinChoice(
                          color: color,
                          selected: d.colorFilter == color,
                          // A second tap takes it off.
                          onTap: () => d.setColorFilter(
                            d.colorFilter == color ? null : color,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                toggled: d.favoritesOnly,
                child: InkWell(
                  onTap: () => d.setFavoritesOnly(!d.favoritesOnly),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 2, 20, 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.historyFavouritesOnly,
                            style: AppTextStyles.body.copyWith(
                              fontSize: 16,
                              height: 1.25,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        ExcludeSemantics(
                          child: AppSwitch(
                            value: d.favoritesOnly,
                            onChanged: d.setFavoritesOnly,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// A small grey label above a row of choices.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
    child: Text(
      text.toUpperCase(),
      style: AppTextStyles.body.copyWith(
        fontSize: 12,
        height: 1.2,
        letterSpacing: 0.96,
        fontWeight: FontWeight.bold,
        color: context.palette.textSecondary,
      ),
    ),
  );
}

/// A pin colour to keep: its pin on a grey circle, ringed green when on.
class _PinChoice extends StatelessWidget {
  const _PinChoice({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final CapsuleColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: color.localizedLabel(context.l10n),
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.standard),
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.palette.background,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? AppColors.brandGreen
                : AppColors.brandGreen.withValues(alpha: 0),
            width: 2,
          ),
        ),
        child: Image.asset(
          AppIcons.capsulePin(color.name),
          width: 24,
          height: 24,
        ),
      ),
    ),
  );
}

/// A button at the bottom of the sheet, 48 dp: green, or white with a
/// grey edge.
class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.onTap,
    required this.solid,
  });

  final String label;
  final VoidCallback onTap;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: Material(
        color: solid ? AppColors.brandGreen : palette.surface,
        shape: StadiumBorder(
          side: solid
              ? BorderSide.none
              : BorderSide(color: palette.divider, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 48,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.bold,
                color: solid ? AppColors.onAccent : palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
