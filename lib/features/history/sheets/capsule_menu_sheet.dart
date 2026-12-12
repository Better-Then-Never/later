import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/app_dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../profile/sheets/profile_sheet.dart';
import '../history_index.dart';
import '../widgets/capsule_square.dart';
import '../widgets/trash_mark.dart';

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
    Widget icon(String path, {Color? color}) => Align(
      alignment: Alignment.centerLeft,
      child: Image.asset(
        path,
        width: 28,
        height: 28,
        color: color ?? palette.icon,
      ),
    );
    const bin = Align(
      alignment: Alignment.centerLeft,
      child: TrashMark(color: AppColors.danger),
    );
    // The profile's pop-up style (Figma page 18, 2A; owner, 12 Dec): the
    // capsule on top, what can be done with it as tiles, the ending in red.
    return ProfileSheet(
      preview: ProfileSheetPreview(
        leading: CapsuleSquare(
          capsule: capsule,
          standing: standing,
          now: DateTime.now(),
          size: 72,
          radius: 14,
        ),
        title: capsule.title,
        lines: [
          if (place != null && place.isNotEmpty) place,
          if (at != null) AppDates.medium(at, l10n.localeName),
        ],
      ),
      tiles: [
        if (!uploading && capsule.location != null)
          ProfileSheetTile(
            icon: icon(AppIcons.capsuleLocation),
            label: l10n.capsulesShowOnMap,
            onTap: () => pick(CapsuleMenuChoice.showOnMap),
          ),
        if (!uploading)
          ProfileSheetTile(
            icon: icon(AppIcons.capsuleFavorites),
            label: isFavorite
                ? l10n.historyRemoveFromFavorites
                : l10n.historyAddToFavorites,
            onTap: () => pick(CapsuleMenuChoice.favourite),
          ),
        // A link to the capsule, never the photo itself (owner, 12 Dec); a
        // private capsule's link would open for nobody, so it has none.
        if (!uploading &&
            !standing.isWaiting &&
            capsule.privacy != CapsulePrivacy.private)
          ProfileSheetTile(
            icon: icon(AppIcons.shareBlack),
            label: l10n.capsulesShare,
            onTap: () => pick(CapsuleMenuChoice.share),
          ),
        ProfileSheetTile(
          icon: icon(AppIcons.profileDone),
          label: l10n.historyChooseSeveral,
          onTap: () => pick(CapsuleMenuChoice.chooseSeveral),
        ),
        if (mine || uploading)
          ProfileSheetTile(
            icon: bin,
            label: l10n.commonDelete,
            danger: true,
            onTap: () => pick(CapsuleMenuChoice.delete),
          )
        else
          ProfileSheetTile(
            icon: bin,
            label: l10n.historyLeaveCapsule,
            danger: true,
            onTap: () => pick(CapsuleMenuChoice.leave),
          ),
      ],
    );
  }
}
