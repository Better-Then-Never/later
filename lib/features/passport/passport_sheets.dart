import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_routes.dart';
import '../../app/shell/selected_page.dart';
import '../../core/assets/app_assets.dart';
import '../../core/l10n/app_dates.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/capsule.dart';
import '../../data/models/world.dart';
import '../../shared/widgets/v2/card_v2.dart';
import '../history/history_page.dart';
import '../history/own_capsules_store.dart';
import '../map/map_focus.dart';
import '../profile/sheets/profile_sheet.dart';
import '../stamps/stamps.dart';
import 'passport_data.dart';
import 'passport_stamp.dart';
import 'passport_stamps_page.dart';

/// A town's stamp opened (Figma page 19, "Tap a stamp"), in the profile's
/// pop-up style: the stamp, the town, its country and first visit, its
/// capsules now; in your own Passport, See on map and Open capsules.
class PassportStampSheet extends StatelessWidget {
  const PassportStampSheet({
    super.key,
    required this.town,
    required this.style,
    required this.countryName,
    this.ownerId,
  });

  final PassportTown town;
  final PassportStampStyle style;
  final String countryName;

  /// The holder, when it is your own Passport: their capsules there are at
  /// hand.
  final String? ownerId;

  static Future<void> show(
    BuildContext context, {
    required PassportTown town,
    required PassportStampStyle style,
    required String countryName,
    String? ownerId,
  }) => ProfileSheet.show<void>(
    context,
    (_) => PassportStampSheet(
      town: town,
      style: style,
      countryName: countryName,
      ownerId: ownerId,
    ),
  );

  /// The holder's capsules in [town] that still exist, newest first.
  static List<Capsule> capsulesIn(
    List<Capsule> capsules,
    String ownerId,
    String town,
  ) => [
    for (final c in capsules)
      if (c.ownerId == ownerId && Stamps.townKey(c.placeName) == town) c,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = town.first;
    final owner = ownerId;
    final here = owner == null
        ? const <Capsule>[]
        : capsulesIn(
            context.watch<OwnCapsulesStore>().capsules,
            owner,
            town.town,
          );
    final onMap = here.where((c) => c.location != null).firstOrNull;
    return ProfileSheet(
      preview: ProfileSheetPreview(
        leading: SizedBox(
          width: 96,
          height: 96,
          child: FittedBox(
            child: PassportTownStamp(
              town: town,
              style: style,
              countryName: countryName,
            ),
          ),
        ),
        title: town.town,
        lines: [
          [
            countryName,
            if (first != null)
              l10n.passportFirstVisitOn(
                AppDates.medium(first, l10n.localeName),
              ),
          ].join(' · '),
          l10n.passportCapsulesThereNow(town.capsules),
        ],
      ),
      tiles: [
        if (onMap != null)
          ProfileSheetTile(
            icon: ProfileSheetIcons.pin(context),
            label: l10n.passportSeeOnMap,
            onTap: () {
              AppRoutes.backToRoot();
              selectedPageNotifier.value = AppTabs.map;
              context.read<MapFocus>().focus(onMap);
            },
          ),
        if (here.isNotEmpty)
          ProfileSheetTile(
            icon: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                AppIcons.navbarHistory,
                width: 28,
                height: 28,
                color: context.palette.icon,
              ),
            ),
            label: l10n.passportOpenCapsules,
            onTap: () {
              AppRoutes.backToRoot();
              selectedPageNotifier.value = AppTabs.history;
              HistoryPage.searchRequest.value = town.town;
            },
          ),
      ],
    );
  }
}

/// A visa opened: the country, its first entry, and its towns with their
/// capsules.
class PassportVisaSheet extends StatelessWidget {
  const PassportVisaSheet({
    super.key,
    required this.country,
    required this.style,
    required this.name,
  });

  final CountryVisit country;
  final PassportStampStyle style;
  final String name;

  static Future<void> show(
    BuildContext context, {
    required CountryVisit country,
    required PassportStampStyle style,
    required String name,
  }) => ProfileSheet.show<void>(
    context,
    (_) => PassportVisaSheet(country: country, style: style, name: name),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = country.first;
    final towns = country.towns;
    return ProfileSheet(
      preview: ProfileSheetPreview(
        leading: Container(
          width: 12,
          height: 56,
          decoration: BoxDecoration(
            color: style.ink,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        title: name,
        lines: [
          if (first != null)
            l10n.passportStampFirstIn(
              name,
              AppDates.medium(first, l10n.localeName),
            ),
          [
            l10n.profileTowns(country.cities.length),
            l10n.worldCapsules(country.capsules),
          ].join(' · '),
        ],
      ),
      tiles: const [],
      below: [
        if (towns.isNotEmpty)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.45,
            ),
            child: SingleChildScrollView(
              child: CardV2Rows(
                children: [
                  for (final town in towns)
                    RowV2(
                      leading: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: style.ink,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: town,
                      value: l10n.worldCapsules(country.cities[town]!),
                      arrow: false,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
