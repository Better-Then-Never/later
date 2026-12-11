import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../sheets/year_picture_sheet.dart';
import '../widgets/history_sections.dart';
import 'month_page.dart';
import 'year_page.dart';

/// The years before the newest one (Figma page 22, "Other years"): each
/// with eight of its photos as squares and a row that opens it.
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
        final palette = context.palette;
        return ListView(
          clipBehavior: Clip.none,
          padding: view.padding.copyWith(top: 8),
          children: [
            for (final year in years) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${year.year}',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 26,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _counts(year, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          height: 1.2,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CardV2(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.historyYearInSquares('${year.year}'),
                              style: AppTextStyles.body.copyWith(
                                fontSize: 16,
                                height: 1.2,
                                fontWeight: FontWeight.bold,
                                color: palette.textPrimary,
                              ),
                            ),
                            if (_canShare(year, view))
                              Text(
                                l10n.historyYearToKeep,
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 12,
                                  height: 1.3,
                                  color: palette.textSecondary,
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
                              for (final c in _spread(year, view, squares))
                                view.tile(c, side, radius: 10),
                            ],
                          );
                        },
                      ),
                      if (_canShare(year, view))
                        Semantics(
                          button: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => YearPictureSheet.show(
                              Navigator.of(
                                context,
                                rootNavigator: true,
                              ).context,
                              view: view,
                              year: year,
                            ),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 40),
                              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                '${l10n.historyShareIt}  →',
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 13,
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
              ),
              const SizedBox(height: 10),
              CardV2(
                child: HistoryLinkRow(
                  title: l10n.historyOpenYear('${year.year}'),
                  hint: [
                    l10n.historyMonthsCount(year.months.length),
                    _counts(year, l10n),
                  ].join(' · '),
                  onTap: () => view.push(YearPage(year: year.year)),
                ),
              ),
              const SizedBox(height: 8),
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
