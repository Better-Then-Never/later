import 'package:flutter/material.dart';

import '../../core/l10n/app_dates.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/world.dart';
import 'passport_data.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';

/// A page of visas (Figma page 19, A4): two countries, each a visa sticker
/// in its own ink, with the first of its towns stamped across the edge.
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
  static const _tops = [46.0, 316.0];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PassportPaper(
      label: l10n.passportVisasLabel,
      number: number,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          for (var i = 0; i < countries.length && i < _tops.length; i++) ...[
            Positioned(
              left: 14,
              right: 12,
              top: _tops[i],
              height: 226,
              child: PassportVisa(
                country: countries[i],
                name: countryName(countries[i].code),
                style: PassportData.styleOf(world, countries[i].code),
                onTap: () => onTap(countries[i]),
              ),
            ),
            if (_firstTown(countries[i]) case final town?)
              Positioned(
                left: i.isEven ? 26 : 178,
                top: _tops[i] + 150,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: i.isEven ? -0.12 : 0.1,
                    child: Transform.scale(
                      scale: 0.72,
                      alignment: Alignment.topLeft,
                      child: PassportStamp(
                        style: PassportData.styleOf(world, countries[i].code),
                        town: town,
                        date: _firstDay(context, countries[i], town),
                        count: l10n.worldCapsules(
                          countries[i].cities[town] ?? 0,
                        ),
                        small: true,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String? _firstTown(CountryVisit country) {
    if (country.cities.isEmpty) return null;
    final towns = country.towns;
    final never = DateTime(9999);
    return towns.reduce(
      (a, b) =>
          (country.cityFirst[b] ?? never).isBefore(
            country.cityFirst[a] ?? never,
          )
          ? b
          : a,
    );
  }

  static String _firstDay(
    BuildContext context,
    CountryVisit country,
    String town,
  ) {
    final day = country.cityFirst[town] ?? country.first;
    return day == null ? '' : AppDates.medium(day, context.l10n.localeName);
  }
}

/// One country's visa: a sticker tinted in its ink, the band down its left
/// edge, the country's name printed large, its first entry and latest
/// visit, its towns and capsules, a machine line with its towns.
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
        d == null ? '—' : AppDates.medium(d, l10n.localeName).toUpperCase();
    final inLater = [
      l10n.profileTowns(country.cities.length),
      l10n.worldCapsules(country.capsules),
    ].join(' · ');
    Widget field(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: PassportStyles.field),
        const SizedBox(height: 1),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: PassportStyles.value.copyWith(fontSize: 13),
        ),
      ],
    );
    return Semantics(
      button: onTap != null,
      label: [
        name,
        if (first != null) AppDates.medium(first, l10n.localeName),
        inLater,
      ].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              ink.withValues(alpha: 0.06),
              AppColors.passportPaperLight,
            ),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: ink.withValues(alpha: 0.7), width: 1.2),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 34,
                right: 0,
                top: 8,
                height: 26,
                child: CustomPaint(
                  painter: PassportMicroLines(
                    color: ink.withValues(alpha: 0.25),
                  ),
                ),
              ),
              // The holographic strip down the right edge.
              Positioned(
                right: 6,
                top: 8,
                bottom: 8,
                width: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.holoPink.withValues(alpha: 0.6),
                        AppColors.holoBlue.withValues(alpha: 0.6),
                        AppColors.holoYellow.withValues(alpha: 0.6),
                        AppColors.holoPink.withValues(alpha: 0.6),
                      ],
                    ),
                  ),
                ),
              ),
              // The band, with VISA · NAME up it.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 22,
                child: ColoredBox(
                  color: ink,
                  child: Center(
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: Text(
                        '${l10n.passportVisa} · ${name.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: kAppFontFamily,
                          fontSize: 8,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 36,
                right: 24,
                top: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        name.toUpperCase(),
                        maxLines: 1,
                        style: PassportStyles.title.copyWith(
                          fontSize: 30,
                          height: 1.1,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.passportVisa} · ${country.code}',
                      style: PassportStyles.field.copyWith(color: ink),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: field(l10n.passportFirstEntry, day(first)),
                        ),
                        Expanded(
                          child: field(l10n.passportLastVisit, day(last)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: field(
                            l10n.passportTownsLabel,
                            '${country.cities.length}',
                          ),
                        ),
                        Expanded(
                          child: field(
                            l10n.passportCapsulesLabel,
                            '${country.capsules}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 36,
                right: 24,
                bottom: 10,
                child: ExcludeSemantics(
                  child: Text(
                    PassportData.mrz([
                      'V<${country.code}',
                      ...country.towns,
                    ], length: 40),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: PassportStyles.mrz.copyWith(
                      fontSize: 9,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
