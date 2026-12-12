import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/app_dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../data/models/capsule.dart';
import '../../profile/sheets/profile_sheet.dart';
import '../history_index.dart';
import '../widgets/history_sections.dart';

/// What the menu of a held town or place closes with.
enum PlaceMenuChoice { showOnMap, allCapsules }

/// The menu of a held place chip (Figma page 24, A3), in the profile's
/// pop-up style: the place on top, then what can be done as tiles.
class PlaceMenuSheet extends StatelessWidget {
  const PlaceMenuSheet({
    super.key,
    required this.name,
    required this.capsules,
    required this.waiting,
    required this.shade,
    this.town,
  });

  /// The colour of its dot.
  final int shade;

  final String name;

  /// The town a place is in (null for a town itself).
  final String? town;

  /// Newest first.
  final List<Capsule> capsules;
  final int waiting;

  static Future<PlaceMenuChoice?> show(
    BuildContext context, {
    required String name,
    required List<Capsule> capsules,
    required int waiting,
    required int shade,
    String? town,
  }) => ProfileSheet.show<PlaceMenuChoice>(
    context,
    (_) => PlaceMenuSheet(
      name: name,
      town: town,
      capsules: capsules,
      waiting: waiting,
      shade: shade,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = capsules.isEmpty
        ? null
        : HistoryIndex.momentOf(capsules.first);
    Widget icon(String path, {Color? color}) => Align(
      alignment: Alignment.centerLeft,
      child: Image.asset(path, width: 28, height: 28, color: color),
    );
    return ProfileSheet(
      preview: ProfileSheetPreview(
        leading: PinCircle(shade: shade, size: 72),
        title: name,
        lines: [
          [
            if (town != null && town != name) town!,
            l10n.historyCapsulesCount(capsules.length),
            if (waiting > 0) l10n.historyWaitingCount(waiting),
          ].join(' · '),
          if (last != null)
            l10n.historyLastOne(AppDates.medium(last, l10n.localeName)),
        ],
      ),
      tiles: [
        if (capsules.any((c) => c.location != null))
          ProfileSheetTile(
            icon: icon(AppIcons.capsuleLocation, color: context.palette.icon),
            label: l10n.capsulesShowOnMap,
            onTap: () => Navigator.of(context).pop(PlaceMenuChoice.showOnMap),
          ),
        ProfileSheetTile(
          icon: icon(AppIcons.navbarHistory),
          label: l10n.historyAllCapsulesHere,
          onTap: () => Navigator.of(context).pop(PlaceMenuChoice.allCapsules),
        ),
      ],
    );
  }
}
