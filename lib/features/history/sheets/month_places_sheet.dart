import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../places/history_places.dart';
import '../widgets/history_sections.dart';
import 'history_sheet.dart';

/// "Where you were in November" (Figma page 22, "Places of the month
/// sheet"): the month's places, the newest first, each with its town and
/// how many capsules it has. It closes with the place that was tapped.
class MonthPlacesSheet extends StatefulWidget {
  const MonthPlacesSheet({super.key, required this.view, required this.month});

  final HistoryView view;
  final HistoryMonth month;

  /// How many places show before "Show more".
  static const shown = 7;

  static Future<HistoryPlace?> show(
    BuildContext context, {
    required HistoryView view,
    required HistoryMonth month,
  }) => showEdgeSheet<HistoryPlace>(
    context,
    (_) => MonthPlacesSheet(view: view, month: month),
  );

  @override
  State<MonthPlacesSheet> createState() => _MonthPlacesSheetState();
}

class _MonthPlacesSheetState extends State<MonthPlacesSheet> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final view = widget.view;
    final month = widget.month;
    final places = view.places.placesOf(month.capsules);
    final shown = _all ? places : places.take(MonthPlacesSheet.shown).toList();
    return HistorySheet(
      title: l10n.historyWhereYouWere(
        HistoryWords.monthName(month.month, l10n.localeName),
      ),
      subtitle: [
        '${l10n.historyPlacesCount(places.length)} '
            '${l10n.historyInTowns(month.towns.length)}',
        l10n.historyNewestFirst,
      ].join(' · '),
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Column(
          children: [
            for (final place in shown)
              Semantics(
                button: true,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(place),
                  child: SizedBox(
                    height: 60,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          PinCircle(color: place.capsules.first.color),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.body.copyWith(
                                    fontSize: 16,
                                    height: 1.2,
                                    fontWeight: FontWeight.bold,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  () {
                                    final waiting = place.capsules
                                        .where((c) => !view.mayOpen(c))
                                        .length;
                                    return [
                                      if (place.name != null) place.town,
                                      l10n.historyCapsulesCount(place.count),
                                      if (waiting > 0)
                                        l10n.historyWaitingCount(waiting),
                                    ].join(' · ');
                                  }(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.body.copyWith(
                                    fontSize: 12,
                                    height: 1.2,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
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
            if (places.length > shown.length)
              MoreRow(
                l10n.historyShowMorePlaces(places.length - shown.length),
                onTap: () => setState(() => _all = true),
                arrow: false,
              ),
          ],
        ),
      ),
    );
  }
}
