import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/world.dart';
import 'passport_data.dart';
import 'passport_feel.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';

/// A page of visas (Figma 7294:14, on light paper): two countries, each a
/// visa sticker in its own ink, with its first towns stamped across its
/// lower edge.
class PassportVisasPage extends StatelessWidget {
  const PassportVisasPage({
    super.key,
    required this.countries,
    required this.world,
    required this.number,
    required this.countryName,
    required this.onTap,
  });

  final List<CountryVisit> countries;
  final WorldSummary world;
  final int number;
  final String Function(String code) countryName;
  final void Function(CountryVisit country) onTap;

  /// Where the visas sit on the page.
  static const _tops = [44.0, 318.0];

  /// A visa's towns pressed over it: (left, below the visa's top, lean in
  /// degrees), for the upper and the lower visa (from the design).
  static const _stamps = [
    [(26.0, 146.0, -10.0), (140.0, 160.0, 6.0)],
    [(172.0, 140.0, 7.0), (48.0, 160.0, -6.0)],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PassportPaper(
      label: l10n.passportVisasLabel,
      number: number,
      padding: EdgeInsets.zero,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < countries.length && i < _tops.length; i++) ...[
            Positioned(
              left: 12,
              right: 12,
              top: _tops[i],
              height: 190,
              child: PassportVisa(
                country: countries[i],
                name: countryName(countries[i].code),
                style: PassportData.styleOf(world, countries[i].code),
                onTap: () => onTap(countries[i]),
              ),
            ),
            for (final (j, town) in _firstTowns(countries[i]).indexed)
              Positioned(
                left: _stamps[i][j].$1,
                top: _tops[i] + _stamps[i][j].$2,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: _stamps[i][j].$3 * math.pi / 180,
                    child: _Pressed(
                      style: PassportData.styleOf(world, countries[i].code),
                      town: town,
                      date: _day(context, countries[i], town),
                      count: l10n.worldCapsules(countries[i].cities[town] ?? 0),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// The first two towns stamped in [country], earliest first.
  static List<String> _firstTowns(CountryVisit country) {
    final never = DateTime(9999);
    final towns = country.towns;
    final order = {for (final (i, t) in towns.indexed) t: i};
    towns.sort((a, b) {
      final byDay = (country.cityFirst[a] ?? never).compareTo(
        country.cityFirst[b] ?? never,
      );
      return byDay != 0 ? byDay : order[a]!.compareTo(order[b]!);
    });
    return towns.take(2).toList();
  }

  static String _day(BuildContext context, CountryVisit country, String town) {
    final day = country.cityFirst[town] ?? country.first;
    return day == null ? '' : PassportData.day(day, context.l10n.localeName);
  }
}

/// A town's stamp at the size it is pressed over a visa (100 dp round).
class _Pressed extends StatelessWidget {
  const _Pressed({
    required this.style,
    required this.town,
    required this.date,
    required this.count,
  });

  final PassportStampStyle style;
  final String town;
  final String date;
  final String count;

  static const _scale = 100 / 122;

  @override
  Widget build(BuildContext context) {
    final size = PassportStamp.sizeOf(style.shape) * _scale;
    return SizedBox.fromSize(
      size: size,
      child: FittedBox(
        child: PassportStamp(
          style: style,
          town: town,
          date: date,
          count: count,
        ),
      ),
    );
  }
}

/// One country's visa (Figma 7294:43): a sticker tinted in its ink, the
/// band down its left edge with VISA and the name up it, fine lines along
/// its top, the name in print, its first entry and latest visit, its
/// towns and capsules, a holographic strip, a machine line with its
/// towns.
class PassportVisa extends StatelessWidget {
  const PassportVisa({
    super.key,
    required this.country,
    required this.name,
    required this.style,
    this.onTap,
  });

  final CountryVisit country;
  final String name;
  final PassportStampStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = style.ink;
    final first = country.first;
    final last = country.last;
    String day(DateTime? d) =>
        d == null ? '—' : PassportData.day(d, l10n.localeName);
    final label = PassportStyles.field.copyWith(
      fontSize: 7,
      letterSpacing: 0.98,
    );
    final value = PassportStyles.value.copyWith(fontSize: 13, height: 1.15);
    Widget field(double left, double top, String name, String text) =>
        Positioned(
          left: left,
          top: top,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name.toUpperCase(), style: label),
              Text(text, maxLines: 1, softWrap: false, style: value),
            ],
          ),
        );
    return Semantics(
      button: onTap != null,
      label: [
        name,
        if (first != null) PassportData.day(first, l10n.localeName),
        l10n.profileTowns(country.cities.length),
        l10n.worldCapsules(country.capsules),
      ].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: AppColors.mediaBlack.withValues(alpha: 0.12),
                offset: const Offset(0, 1),
                blurRadius: 3,
              ),
            ],
          ),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.passportPaperLight,
              borderRadius: BorderRadius.circular(8),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ink, width: 0.8),
            ),
            child: Stack(
              children: [
                // White, tinted in the ink from the top left.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(-0.9, -1),
                        end: const Alignment(0.9, 1),
                        colors: [
                          Color.alphaBlend(
                            ink.withValues(alpha: 0.1),
                            AppColors.onAccent.withValues(alpha: 0.6),
                          ),
                          Color.alphaBlend(
                            ink.withValues(alpha: 0.02),
                            AppColors.onAccent.withValues(alpha: 0.6),
                          ),
                        ],
                        stops: const [0, 0.833],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 33.2,
                  right: 34,
                  top: 7.7,
                  height: 29,
                  child: CustomPaint(
                    painter: PassportMicroLines.visa(
                      color: ink.withValues(alpha: 0.55),
                    ),
                  ),
                ),
                // The band, VISA and the name up it.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 25.2,
                  child: ColoredBox(
                    color: ink.withValues(alpha: 0.88),
                    child: Align(
                      alignment: const Alignment(0, 0.82),
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Text(
                          '${l10n.passportVisa} · ${name.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          style: const TextStyle(
                            fontFamily: kAppFontFamily,
                            fontSize: 9,
                            height: 1.2,
                            letterSpacing: 2.7,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 35.2,
                  right: 40,
                  top: 37,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      name.toUpperCase(),
                      maxLines: 1,
                      style: PassportStyles.title.copyWith(
                        fontSize: 28,
                        height: 1.2,
                        color: ink,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 37.2,
                  top: 73.2,
                  child: Text(
                    '${l10n.passportVisa} · ${country.code}',
                    style: const TextStyle(
                      fontFamily: kAppFontFamily,
                      fontSize: 8.5,
                      height: 1.2,
                      letterSpacing: 1.87,
                      fontWeight: FontWeight.bold,
                      color: AppColors.passportInk,
                    ),
                  ),
                ),
                field(35.2, 93.2, l10n.passportFirstEntry, day(first)),
                field(149.2, 93.2, l10n.passportLastVisit, day(last)),
                field(
                  35.2,
                  123.2,
                  l10n.passportTownsLabel,
                  '${country.cities.length}',
                ),
                field(
                  149.2,
                  123.2,
                  l10n.passportCapsulesLabel,
                  '${country.capsules}',
                ),
                // The holographic strip.
                const Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  width: 20,
                  child: _HoloStrip(),
                ),
                Positioned(
                  left: 35.2,
                  right: 34,
                  top: 167.2,
                  child: ExcludeSemantics(
                    child: Text(
                      PassportData.mrz([
                        'V<${country.code}',
                        ...country.towns,
                      ], length: 36),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      softWrap: false,
                      style: PassportStyles.mrz.copyWith(
                        fontSize: 8.5,
                        height: 1.2,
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

/// A visa's holographic strip: pink, blue, yellow, violet, sliding as the
/// phone tilts.
class _HoloStrip extends StatelessWidget {
  const _HoloStrip();

  @override
  Widget build(BuildContext context) {
    final shift = (PassportSheen.of(context) - 0.5) * 1.2;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(0, -1 + shift),
          end: Alignment(0, 1 + shift),
          tileMode: TileMode.mirror,
          colors: [
            AppColors.holoPink.withValues(alpha: 0.35),
            AppColors.holoBlue.withValues(alpha: 0.4),
            AppColors.holoYellow.withValues(alpha: 0.35),
            AppColors.holoViolet.withValues(alpha: 0.35),
          ],
          stops: const [0, 0.33, 0.66, 1],
        ),
      ),
    );
  }
}
