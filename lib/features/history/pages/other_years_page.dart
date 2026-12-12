import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../sheets/history_sheet.dart';
import '../sheets/year_picture_sheet.dart';
import 'month_page.dart';
import 'year_page.dart';

/// The years before the newest one (Figma page 22, "Other years"): each
/// one card (Figma page 24, D): its photos as squares, a green button that
/// opens it and the way to share it as one picture (owner, 12 Dec: the
/// squares and "Open 2025" were two separate things).
class OtherYearsPage extends StatelessWidget {
  const OtherYearsPage({super.key});

  /// Squares of a year's card: two rows of four.
  static const squares = 8;

  /// [count] capsules spread evenly over [year], those that may be seen
  /// first (a year of only waiting ones shows them wrapped).
  static List<Capsule> _spread(HistoryYear year, HistoryView view, int count) {
    final all = year.capsules.toList();
    final open = all.where(view.mayOpen).toList();
    final from = open.length >= count ? open : all;
    if (from.length <= count) return from;
    return [for (var i = 0; i < count; i++) from[i * from.length ~/ count]];
  }

  /// A year has a picture to share once it has open photos to fill a row.
  static bool _canShare(HistoryYear year, HistoryView view) =>
      YearPicture.photos(view, year).length >= 4;

  static List<HistoryYear> _years(HistoryView view) =>
      view.index.years.skip(1).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: l10n.historyOtherYears,
      subtitle: (view) {
        final years = _years(view);
        return [
          l10n.historyCapsulesCount(years.fold(0, (sum, y) => sum + y.count)),
          l10n.historyYearsCount(years.length),
        ].join(' · ');
      },
      scope: (view) => [for (final y in _years(view)) ...y.capsules],
      body: (context, view) {
        final years = _years(view);
        if (years.isEmpty) return const GoneFromHistory();
        return ListView(
          clipBehavior: Clip.none,
          padding: view.padding.copyWith(top: 8),
          children: [
            for (final year in years) ...[
              _YearCard(
                year: year,
                counts: [
                  _counts(year, l10n),
                  l10n.historyMonthsCount(year.months.length),
                ].join(' · '),
                capsules: _spread(year, view, squares),
                view: view,
                onOpen: () => view.push(YearPage(year: year.year)),
                onShare: !_canShare(year, view)
                    ? null
                    : () => YearPictureSheet.show(
                        Navigator.of(context, rootNavigator: true).context,
                        view: view,
                        year: year,
                      ),
              ),
              const SizedBox(height: 14),
            ],
          ],
        );
      },
    );
  }

  static String _counts(HistoryYear year, AppLocalizations l10n) => [
    l10n.historyCapsulesCount(year.count),
    if (year.townCount > 0) l10n.historyTownsCount(year.townCount),
  ].join(' · ');
}

/// One year: its number and counts, eight squares, "Open 2025" and
/// sharing.
class _YearCard extends StatelessWidget {
  const _YearCard({
    required this.year,
    required this.counts,
    required this.capsules,
    required this.view,
    required this.onOpen,
    required this.onShare,
  });

  final HistoryYear year;
  final String counts;
  final List<Capsule> capsules;
  final HistoryView view;
  final VoidCallback onOpen;

  /// Null while the year has too few open photos for a picture.
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final more = year.count - capsules.length;
    return CardV2(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${year.year}',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 30,
                            height: 1.1,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          counts,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13,
                            height: 1.2,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onShare != null)
                    Semantics(
                      button: true,
                      label: l10n.historyShareYear('${year.year}'),
                      excludeSemantics: true,
                      child: Material(
                        color: palette.background,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onShare,
                          child: SizedBox.square(
                            dimension: 44,
                            child: Center(
                              child: Image.asset(
                                AppIcons.share,
                                width: 22,
                                height: 22,
                                color: palette.icon,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (context, box) {
                const gap = 8.0;
                final side = (box.maxWidth - gap * 3) / 4;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final (i, c) in capsules.indexed)
                      if (more > 0 && i == capsules.length - 1)
                        // The rest of the year behind the last square.
                        GestureDetector(
                          onTap: onOpen,
                          child: Stack(
                            children: [
                              IgnorePointer(
                                child: view.tile(c, side, radius: 10),
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.mediaScrim,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '+${more + 1}',
                                      textScaler: TextScaler.noScaling,
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 15,
                                        height: 1.2,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onAccent,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        view.tile(c, side, radius: 10),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            HistorySheetButton(
              label: '${l10n.historyOpenYear('${year.year}')}  →',
              onTap: onOpen,
              solid: true,
            ),
            if (onShare != null)
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onShare,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.only(top: 4),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.historyShareYear('${year.year}'),
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: palette.accentText,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
