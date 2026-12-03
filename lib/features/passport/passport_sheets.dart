import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_routes.dart';
import '../../app/shell/selected_page.dart';
import '../../core/l10n/app_dates.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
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

/// A town's stamp opened (Figma 7306:245), in the profile's pop-up style:
/// the stamp, the town, its country and first visit, its capsules now; in
/// your own Passport, See on map and Open capsules.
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
    final palette = context.palette;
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
    final stamp = PassportStamp.sizeOf(style.shape);
    return ProfileSheet(
      preview: Container(
        constraints: const BoxConstraints(minHeight: 136),
        padding: const EdgeInsets.fromLTRB(8, 14, 12, 14),
        decoration: BoxDecoration(
          color: palette.surfaceMuted.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              height: 108,
              child: Center(
                child: Transform.rotate(
                  angle: 6 * math.pi / 180,
                  child: SizedBox(
                    width: 108 * math.min(1, stamp.width / stamp.height),
                    height: 108 * math.min(1, stamp.height / stamp.width),
                    child: FittedBox(
                      child: PassportTownStamp(
                        town: town,
                        style: style,
                        countryName: countryName,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    town.town,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      countryName,
                      if (first != null)
                        l10n.passportFirstVisitOn(
                          AppDates.medium(first, l10n.localeName),
                        ),
                    ].join(' · '),
                    style: AppTextStyles.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.passportCapsulesThereNow(town.capsules),
                    style: AppTextStyles.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: palette.accentText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      tiles: [
        if (onMap != null)
          ProfileSheetTile(
            icon: Align(
              alignment: Alignment.centerLeft,
              child: CustomPaint(
                size: const Size(22, 32),
                painter: _PinIcon(palette.icon),
              ),
            ),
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
              child: CustomPaint(
                size: const Size(28, 32),
                painter: _CardsIcon(palette.icon),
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

/// The map pin of "See on map" (22 x 32), a hole in its head.
class _PinIcon extends CustomPainter {
  const _PinIcon(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final r = w / 2;
    final pin = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(r, size.height)
      ..cubicTo(r * 0.2, size.height * 0.62, 0, r * 1.7, 0, r)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..cubicTo(w, r * 1.7, w - r * 0.2, size.height * 0.62, r, size.height)
      ..close()
      ..addOval(Rect.fromCircle(center: Offset(r, r), radius: r * 0.36));
    canvas.drawPath(pin, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PinIcon old) => old.color != color;
}

/// The stacked cards of "Open capsules": two outlined cards, one over the
/// other.
class _CardsIcon extends CustomPainter {
  const _CardsIcon(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    RRect card(double x, double y) => RRect.fromRectAndRadius(
      Rect.fromLTWH(x + 1.1, y + 1.1, 19.8, 23.8),
      const Radius.circular(4),
    );
    final front = card(0, 0);
    canvas
      ..save()
      // The back card shows only where the front one is not.
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(Offset.zero & size),
          Path()..addRRect(front.inflate(1.1)),
        ),
      )
      ..drawRRect(card(6, 6), line)
      ..restore()
      ..drawRRect(front, line);
  }

  @override
  bool shouldRepaint(_CardsIcon old) => old.color != color;
}

/// A visa opened: the country in its ink, its first entry, its towns with
/// their capsules.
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
        leading: PassportCountryMark(style: style, size: 44),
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
                      leading: PassportCountryMark(style: style, size: 16),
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
