import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../history_scaffold.dart';
import '../widgets/choice_segments.dart';
import '../widgets/history_sections.dart';
import 'history_sheet.dart';

/// A year, and one of its months or the whole of it (a null month).
typedef MonthPick = ({int year, int? month});

/// "Pick a month" (Figma page 22, "Month and year picker"): the years as
/// chips, the chosen year's twelve months as squares, and a button to the
/// whole year. It closes with what was picked.
class MonthPickerSheet extends StatefulWidget {
  const MonthPickerSheet({super.key, required this.view, required this.year});

  final HistoryView view;

  /// The year it opens on.
  final int year;

  static Future<MonthPick?> show(
    BuildContext context, {
    required HistoryView view,
    required int year,
  }) => showEdgeSheet<MonthPick>(
    context,
    (_) => MonthPickerSheet(view: view, year: year),
  );

  @override
  State<MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<MonthPickerSheet> {
  late int _year = widget.year;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final palette = context.palette;
    final view = widget.view;
    final years = view.index.years;
    final year = view.index.yearOf(_year) ?? years.first;
    final first = year == years.last ? year.months.last : null;
    return HistorySheet(
      title: l10n.historyPickMonth,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Semantics(
          button: true,
          child: Material(
            color: palette.background,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () =>
                  Navigator.of(context).pop((year: year.year, month: null)),
              child: SizedBox(
                height: 42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.historySeeWholeYear('${year.year}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          height: 1.2,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Image.asset(
                      AppIcons.goHere,
                      width: 16,
                      height: 16,
                      excludeFromSemantics: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          ChoiceSegments<int>(
            values: [for (final y in years) (y.year, '${y.year}')],
            selected: year.year,
            onChanged: (y) => setState(() => _year = y),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              [
                '${year.year}',
                l10n.historyCapsulesCount(year.count),
                if (first != null)
                  l10n.historyFirstOneIn(
                    HistoryWords.monthName(first.month, locale),
                  ),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontSize: 12,
                height: 1.2,
                color: palette.textSecondary,
              ),
            ),
          ),
          MonthGrid(
            year: year,
            now: view.now,
            sayNone: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            cover: view.cover,
            onMonth: (month) => Navigator.of(
              context,
            ).pop((year: month.year, month: month.month)),
          ),
        ],
      ),
    );
  }
}
