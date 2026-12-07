import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/app_dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../history_index.dart';
import '../widgets/trash_mark.dart';
import 'history_sheet.dart';

/// What the menu of a held capsule can do.
enum CapsuleMenuChoice {
  showOnMap,
  favourite,
  share,
  chooseSeveral,
  delete,
  leave,
}

/// The menu of a capsule held in "My capsules" (Figma page 22, "Capsule
/// menu" and "Capsule menu, by kind"): its title, where and when, then
/// what can be done with it. A waiting capsule cannot be shared; one still
/// being sent can only be chosen or deleted; a friend's capsule is left,
/// not deleted.
class CapsuleMenuSheet extends StatelessWidget {
  const CapsuleMenuSheet({
    super.key,
    required this.capsule,
    required this.standing,
    required this.isFavorite,
    required this.mine,
  });

  final Capsule capsule;
  final CapsuleStanding standing;
  final bool isFavorite;

  /// The user made it (false: a friend's capsule they are a co-author of).
  final bool mine;

  static Future<CapsuleMenuChoice?> show(
    BuildContext context, {
    required Capsule capsule,
    required CapsuleStanding standing,
    required bool isFavorite,
    required bool mine,
  }) => showEdgeSheet<CapsuleMenuChoice>(
    context,
    (_) => CapsuleMenuSheet(
      capsule: capsule,
      standing: standing,
      isFavorite: isFavorite,
      mine: mine,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final uploading = standing == CapsuleStanding.uploading;
    final at = HistoryIndex.momentOf(capsule);
    final place = capsule.placeName?.trim();
    void pick(CapsuleMenuChoice choice) => Navigator.of(context).pop(choice);
    final rows = [
      if (!uploading && capsule.location != null)
        RowV2(
          title: l10n.capsulesShowOnMap,
          leading: Image.asset(
            AppIcons.capsuleLocation,
            width: 28,
            height: 28,
            color: AppColors.brandGreen,
          ),
          arrow: false,
          onTap: () => pick(CapsuleMenuChoice.showOnMap),
        ),
      if (!uploading)
        RowV2(
          title: isFavorite
              ? l10n.historyRemoveFromFavorites
              : l10n.historyAddToFavorites,
          iconPath: AppIcons.capsuleFavorites,
          arrow: false,
          onTap: () => pick(CapsuleMenuChoice.favourite),
        ),
      if (!uploading && !standing.isWaiting)
        RowV2(
          title: l10n.capsulesShare,
          iconPath: AppIcons.share,
          arrow: false,
          onTap: () => pick(CapsuleMenuChoice.share),
        ),
      RowV2(
        title: l10n.historyChooseSeveral,
        iconPath: AppIcons.profileDone,
        arrow: false,
        onTap: () => pick(CapsuleMenuChoice.chooseSeveral),
      ),
      if (mine || uploading)
        RowV2(
          title: l10n.commonDelete,
          leading: Padding(
            padding: const EdgeInsets.all(2),
            child: TrashMark(color: palette.textPrimary),
          ),
          danger: true,
          arrow: false,
          onTap: () => pick(CapsuleMenuChoice.delete),
        )
      else
        RowV2(
          title: l10n.historyLeaveCapsule,
          leading: Padding(
            padding: const EdgeInsets.all(2),
            child: TrashMark(color: palette.textPrimary),
          ),
          danger: true,
          arrow: false,
          onTap: () => pick(CapsuleMenuChoice.leave),
        ),
    ];
    return HistorySheet(
      title: capsule.title,
      subtitle: [
        if (place != null && place.isNotEmpty) place,
        if (at != null) AppDates.medium(at, l10n.localeName),
      ].join(' · '),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        child: Column(
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 12,
                  endIndent: 12,
                  color: palette.divider,
                ),
              row,
            ],
          ],
        ),
      ),
    );
  }
}
