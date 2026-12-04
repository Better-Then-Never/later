import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/world.dart';
import 'passport_data.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';

/// The Passport's last page, your year (Figma 7306:283): the year in
/// print over a band of fine lines, the year's countries as a dated log,
/// each with its own mark and ink, closed by one big exit stamp; the town
/// with most capsules. The summary keeps no towns or capsules per year,
/// so a country's towns and capsules are all of them.
class PassportYearPage extends StatelessWidget {
  const PassportYearPage({
    super.key,
    required this.year,
    required this.world,
    required this.number,
    required this.countryName,
  });

  final PassportYear year;
  final WorldSummary world;
  final int number;
  final String Function(String code) countryName;

  /// Rows the log has room for.
  static const rows = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = DateFormat('dd MMM', l10n.localeName);
    final countries = {for (final c in world.countries) c.code: c};
    // In the order of the days shown: a new country's first visit, an
    // old one's latest.
    DateTime shown(PassportYearVisit v, CountryVisit c) =>
        (v.isNew ? c.first : c.last) ?? DateTime(year.year, v.month);
    final visits = [
      for (final v in year.visits)
        if (countries[v.code] case final c?) (v, c),
    ]..sort((a, b) => shown(a.$1, a.$2).compareTo(shown(b.$1, b.$2)));
    final towns = visits.fold(0, (n, v) => n + v.$2.cities.length);
    final capsules = visits.fold(0, (n, v) => n + v.$2.capsules);
    // The town with most capsules among the year's countries.
    (String, int)? most;
    for (final (_, c) in visits) {
      for (final MapEntry(key: town, value: n) in c.cities.entries) {
        if (n > 0 && (most == null || n > most.$2)) most = (town, n);
      }
    }
    final header = PassportStyles.field;
    final cell = PassportStyles.value.copyWith(fontSize: 12.5, height: 1.2);
    return PassportPaper(
      label: l10n.passportYearLabel,
      number: number,
      padding: EdgeInsets.zero,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: 30,
            top: 56.5,
            width: 268,
            height: 49,
            child: CustomPaint(painter: PassportMicroLines.band()),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 34,
            child: Text(
              '${year.year}',
              textAlign: TextAlign.center,
              style: PassportStyles.title.copyWith(fontSize: 72, height: 1.2),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 122,
            child: Text(
              l10n.passportYearInLater.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: kAppFontFamily,
                fontSize: 9,
                height: 1.2,
                letterSpacing: 3.6,
                fontWeight: FontWeight.bold,
                color: AppColors.passportInk,
              ),
            ),
          ),
          Positioned(
            left: 46,
            top: 158,
            child: Text(l10n.passportFirstVisitLabel, style: header),
          ),
          Positioned(
            left: 118,
            top: 158,
            child: Text(l10n.passportCountryLabel, style: header),
          ),
          Positioned(
            right: 328 - 250,
            top: 158,
            child: Text(l10n.passportTownsLabel, style: header),
          ),
          Positioned(
            right: 328 - 300,
            top: 158,
            child: Text(l10n.passportCapsShort, style: header),
          ),
          for (final (i, (v, c)) in visits.take(rows).indexed) ...[
            Positioned(
              left: 22,
              top: 176.0 + i * 30,
              child: PassportCountryMark(
                style: PassportData.styleOf(world, c.code),
                size: 16,
              ),
            ),
            Positioned(
              left: 46,
              top: 176.0 + i * 30,
              child: Text(switch (v.isNew ? c.first : c.last) {
                final d? => day.format(d).toUpperCase(),
                null => '—',
              }, style: cell),
            ),
            Positioned(
              left: 118,
              top: 176.0 + i * 30,
              width: 100,
              child: Text(
                countryName(c.code).toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: cell.copyWith(
                  color: PassportData.styleOf(world, c.code).ink,
                ),
              ),
            ),
            Positioned(
              left: 222,
              width: 28,
              top: 176.0 + i * 30,
              child: Text(
                '${c.cities.length}',
                textAlign: TextAlign.center,
                style: cell,
              ),
            ),
            Positioned(
              left: 270,
              width: 28,
              top: 176.0 + i * 30,
              child: Text(
                '${c.capsules}',
                textAlign: TextAlign.center,
                style: cell,
              ),
            ),
            Positioned(
              left: 22,
              top: 198.0 + i * 30,
              width: 282,
              height: 0.8,
              child: const ColoredBox(color: AppColors.passportHairline),
            ),
          ],
          // The year's exit stamp.
          Positioned(
            left: 39,
            top: 364,
            width: 236,
            height: 124,
            child: Transform.rotate(
              angle: 6 * math.pi / 180,
              child: _ExitStamp(
                year: '${year.year}',
                lines: [
                  [
                    l10n.profileCountries(visits.length),
                    l10n.profileTowns(towns),
                  ].join(' · '),
                  l10n.passportCapsulesLeft(capsules),
                  if (year.entered.isNotEmpty)
                    '${l10n.passportNewLabel}: '
                        '${year.entered.map(countryName).join(' · ')}',
                ],
              ),
            ),
          ),
          if (most != null) ...[
            Positioned(
              left: 26,
              top: 512,
              child: Text(l10n.passportMostInOneTown, style: header),
            ),
            Positioned(
              left: 26,
              right: 22,
              top: 522,
              child: Text(
                '${most.$1.toUpperCase()} · ${most.$2}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PassportStyles.value.copyWith(fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The year's closing stamp (236 x 124): a green frame, a thin one inside
/// it, the year in print, what the year held.
class _ExitStamp extends StatelessWidget {
  const _ExitStamp({required this.year, required this.lines});

  final String year;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.stampGreen;
    return MediaQuery.withNoTextScaling(
      child: Opacity(
        opacity: PassportStamp.opacity,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: ink, width: 3),
            borderRadius: BorderRadius.circular(6),
          ),
          padding: const EdgeInsets.all(2),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: ink),
              borderRadius: BorderRadius.circular(3),
            ),
            padding: const EdgeInsets.fromLTRB(8, 3, 8, 0),
            child: Column(
              children: [
                Text(
                  year,
                  style: PassportStyles.title.copyWith(
                    fontSize: 32,
                    height: 1.2,
                    letterSpacing: 1.28,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 1),
                for (final line in lines)
                  SizedBox(
                    height: 12.8,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        line.toUpperCase(),
                        maxLines: 1,
                        style: const TextStyle(
                          fontFamily: kAppFontFamily,
                          fontSize: 9.5,
                          height: 1.2,
                          letterSpacing: 0.76,
                          fontWeight: FontWeight.bold,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
