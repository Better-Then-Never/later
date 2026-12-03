import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/world.dart';
import 'passport_data.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';

/// The Passport's last page, your year (Figma page 19, Year): the year in
/// print, the countries of the year as a dated log, each in its own ink,
/// closed by one big exit stamp; the town with most capsules. The summary
/// keeps no towns or capsules per year, so a country's towns and capsules
/// are all of them.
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

  static const _rows = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = DateFormat('dd MMM', l10n.localeName);
    final countries = {for (final c in world.countries) c.code: c};
    final visits = [
      for (final v in year.visits)
        if (countries[v.code] case final c?) (v, c),
    ];
    final towns = visits.fold(0, (n, v) => n + v.$2.cities.length);
    final capsules = visits.fold(0, (n, v) => n + v.$2.capsules);
    // The town with most capsules among the year's countries.
    (String, int)? most;
    for (final (_, c) in visits) {
      for (final MapEntry(key: town, value: n) in c.cities.entries) {
        if (most == null || n > most.$2) most = (town, n);
      }
    }
    TextStyle cell({Color color = AppColors.passportPrint}) =>
        PassportStyles.value.copyWith(fontSize: 11, color: color);
    Widget header(String text, {TextAlign align = TextAlign.left}) =>
        Text(text.toUpperCase(), textAlign: align, style: PassportStyles.field);
    return PassportPaper(
      label: l10n.passportYearLabel,
      number: number,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          const Positioned(
            left: 26,
            width: 54,
            top: 82,
            height: 12,
            child: CustomPaint(painter: PassportMicroLines()),
          ),
          const Positioned(
            right: 18,
            width: 54,
            top: 82,
            height: 12,
            child: CustomPaint(painter: PassportMicroLines()),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 46,
            child: Text(
              '${year.year}',
              textAlign: TextAlign.center,
              style: PassportStyles.title.copyWith(fontSize: 64, height: 1.1),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 128,
            child: Text(
              l10n.passportYearInLater.toUpperCase(),
              textAlign: TextAlign.center,
              style: PassportStyles.field.copyWith(letterSpacing: 2.4),
            ),
          ),
          Positioned(
            left: 26,
            right: 22,
            top: 160,
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 18),
                    SizedBox(width: 62, child: header(l10n.passportDateLabel)),
                    Expanded(child: header(l10n.passportCountryLabel)),
                    SizedBox(
                      width: 44,
                      child: header(
                        l10n.passportTownsLabel,
                        align: TextAlign.right,
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: header(
                        l10n.passportCapsulesLabel,
                        align: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const PassportRule(margin: 4),
                for (final (v, c) in visits.take(_rows)) ...[
                  SizedBox(
                    height: 22,
                    child: Row(
                      children: [
                        _Mark(style: PassportData.styleOf(world, c.code)),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 62,
                          child: Text(switch (v.isNew ? c.first : c.last) {
                            final d? => day.format(d).toUpperCase(),
                            null => '—',
                          }, style: cell()),
                        ),
                        Expanded(
                          child: Text(
                            countryName(c.code).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: cell(
                              color: PassportData.styleOf(world, c.code).ink,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '${c.cities.length}',
                            textAlign: TextAlign.right,
                            style: cell(),
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            '${c.capsules}',
                            textAlign: TextAlign.right,
                            style: cell(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PassportRule(margin: 0),
                ],
              ],
            ),
          ),
          // The year's exit stamp.
          Positioned(
            left: 40,
            right: 36,
            top: 362,
            height: 112,
            child: Transform.rotate(
              angle: 0.05,
              child: _ExitStamp(
                year: '${year.year}',
                line: [
                  l10n.profileCountries(visits.length),
                  l10n.profileTowns(towns),
                ].join(' · '),
                capsules: l10n.worldCapsules(capsules),
                fresh: year.entered.isEmpty
                    ? null
                    : '${l10n.passportNewLabel}: '
                          '${year.entered.map(countryName).join(' · ')}',
              ),
            ),
          ),
          if (most != null)
            Positioned(
              left: 26,
              right: 22,
              top: 500,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.passportMostInOneTown.toUpperCase(),
                    style: PassportStyles.field,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${most.$1.toUpperCase()} · ${most.$2}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PassportStyles.value.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A country's mark in the log: a small ring in its ink (a square for the
/// rectangular stamps).
class _Mark extends StatelessWidget {
  const _Mark({required this.style});

  final PassportStampStyle style;

  @override
  Widget build(BuildContext context) {
    final square = style.shape == PassportStampShape.ticket;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(2) : null,
        border: Border.all(
          color: style.ink,
          width: style.shape == PassportStampShape.doubleRing ? 2.5 : 1.6,
        ),
      ),
    );
  }
}

/// The year's closing stamp: a big green frame, the year in print, what
/// the year held.
class _ExitStamp extends StatelessWidget {
  const _ExitStamp({
    required this.year,
    required this.line,
    required this.capsules,
    this.fresh,
  });

  final String year;
  final String line;
  final String capsules;
  final String? fresh;

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.stampGreen;
    TextStyle small() => const TextStyle(
      fontFamily: kAppFontFamily,
      fontSize: 9,
      height: 1.3,
      letterSpacing: 0.8,
      fontWeight: FontWeight.bold,
      color: ink,
    );
    return Opacity(
      opacity: PassportStamp.opacity,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: ink, width: 3),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: ink),
            borderRadius: BorderRadius.circular(2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  year,
                  style: PassportStyles.title.copyWith(
                    fontSize: 30,
                    height: 1.1,
                    color: ink,
                  ),
                ),
                Text(line.toUpperCase(), style: small()),
                Text(capsules.toUpperCase(), style: small()),
                if (fresh case final fresh?)
                  Text(fresh.toUpperCase(), style: small()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
