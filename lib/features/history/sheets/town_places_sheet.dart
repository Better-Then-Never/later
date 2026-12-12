import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../places/history_places.dart';
import '../widgets/history_sections.dart';
import 'history_sheet.dart';

/// "Places in Warszawa" (Figma page 24, B2): every place of a town, the
/// one with the most capsules first, and "All places" above them. It
/// closes with the place that was tapped (a null name: all of them).
class TownPlacesSheet extends StatelessWidget {
  const TownPlacesSheet({
    super.key,
    required this.town,
    required this.places,
    required this.waiting,
    this.selected,
  });

  final String town;

  /// Named places, the one with the most capsules first.
  final List<HistoryPlace> places;
  final String? selected;

  /// How many of a place's capsules still wait.
  final int Function(HistoryPlace place) waiting;

  static Future<({String? name})?> show(
    BuildContext context, {
    required String town,
    required List<HistoryPlace> places,
    required int Function(HistoryPlace place) waiting,
    String? selected,
  }) => showEdgeSheet<({String? name})>(
    context,
    (_) => TownPlacesSheet(
      town: town,
      places: places,
      waiting: waiting,
      selected: selected,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    Widget row({
      required Widget mark,
      required String title,
      required String hint,
      required String? name,
    }) => Semantics(
      button: true,
      selected: name == selected,
      child: InkWell(
        onTap: () => Navigator.of(context).pop((name: name)),
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                mark,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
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
                        hint,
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
                if (name == selected) ...[
                  const SizedBox(width: 12),
                  Image.asset(
                    AppIcons.profileDone,
                    width: 22,
                    height: 22,
                    color: AppColors.brandGreen,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final all = places.fold(0, (sum, p) => sum + p.count);
    return HistorySheet(
      title: l10n.historyPlacesIn(town),
      subtitle: [
        l10n.historyPlacesCount(places.length),
        l10n.historyMostFirst,
      ].join(' · '),
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Column(
          children: [
            row(
              mark: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.background,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${places.length}',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              title: l10n.historyAllPlaces,
              hint: l10n.historyCapsulesCount(all),
              name: null,
            ),
            for (final place in places)
              row(
                mark: PinCircle(color: place.capsules.first.color),
                title: place.name!,
                hint: [
                  l10n.historyCapsulesCount(place.count),
                  if (waiting(place) case final n when n > 0)
                    l10n.historyWaitingCount(n),
                ].join(' · '),
                name: place.name,
              ),
          ],
        ),
      ),
    );
  }
}
