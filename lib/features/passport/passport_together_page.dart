import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/world.dart';
import '../../shared/widgets/user/user_stamp.dart';
import 'passport_data.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';
import 'passport_stamps_page.dart';

/// You and a friend (Figma page 19, You & Bob), the first page of a
/// friend's Passport: both of you, the countries you both have, each with
/// your towns on the left and theirs on the right as stamps, a note in the
/// margin when you were in the same town; what only one of you has.
class PassportTogetherPage extends StatelessWidget {
  const PassportTogetherPage({
    super.key,
    required this.myUid,
    required this.friendUid,
    required this.friendName,
    required this.comparison,
    required this.mine,
    required this.theirs,
    required this.countryName,
    required this.onTapTown,
  });

  final String myUid;
  final String friendUid;

  /// The friend's first name.
  final String friendName;
  final PassportComparison comparison;
  final WorldSummary mine;
  final WorldSummary theirs;
  final String Function(String code) countryName;
  final void Function(PassportTown town, int index) onTapTown;

  /// Countries shown as rows; more are counted in the line under them.
  static const shownCountries = 3;

  /// Stamps per side in a row.
  static const _perSide = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final upper = friendName.toUpperCase();
    final myTowns = PassportData.towns(mine);
    final theirTowns = PassportData.towns(theirs);
    String list(List<String> codes) =>
        codes.isEmpty ? l10n.passportNone : codes.map(countryName).join(', ');
    final shared = comparison.countries.take(shownCountries).toList();
    return PassportPaper(
      label: l10n.passportTogetherLabel(upper),
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // The two of you.
          Positioned(
            left: 0,
            right: 0,
            top: 44,
            height: 92,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UserStamp(userId: myUid, size: 76, tilt: -5),
                const SizedBox(width: 14),
                Text(
                  '&',
                  style: PassportStyles.title.copyWith(
                    fontSize: 30,
                    color: AppColors.passportInk,
                  ),
                ),
                const SizedBox(width: 14),
                UserStamp(userId: friendUid, size: 76, tilt: 4),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 16,
            top: 144,
            child: Text(
              l10n
                  .passportTogetherBoth(
                    l10n.profileCountries(comparison.countries.length),
                    l10n.profileTowns(comparison.towns.length),
                  )
                  .toUpperCase(),
              textAlign: TextAlign.center,
              style: PassportStyles.value.copyWith(fontSize: 11.5),
            ),
          ),
          if (shared.isNotEmpty) ...[
            Positioned(
              left: 26,
              top: 172,
              child: Text(l10n.passportYou, style: PassportStyles.field),
            ),
            Positioned(
              left: 172,
              top: 172,
              child: Text(upper, style: PassportStyles.field),
            ),
            // The line between your side and theirs.
            const Positioned(
              left: 164,
              top: 172,
              bottom: 64,
              width: 0.6,
              child: ColoredBox(color: AppColors.passportHairline),
            ),
            for (var r = 0; r < shared.length; r++)
              Positioned(
                left: 18,
                right: 12,
                top: 188 + r * 112.0,
                height: 108,
                child: _CountryRow(
                  code: shared[r],
                  name: countryName(shared[r]),
                  style: PassportData.styleOf(mine, shared[r]),
                  mine: [
                    for (final t in myTowns)
                      if (t.countryCode == shared[r]) t,
                  ].take(_perSide).toList(),
                  theirs: [
                    for (final t in theirTowns)
                      if (t.countryCode == shared[r]) t,
                  ].take(_perSide).toList(),
                  both: [
                    for (final t in comparison.towns)
                      if (t.countryCode == shared[r]) t.town,
                  ],
                  onTap: (town) =>
                      onTapTown(town, comparison.towns.indexOf(town)),
                ),
              ),
          ] else
            Positioned(
              left: 26,
              right: 18,
              top: 200,
              child: Text(
                l10n.passportNothingShared,
                textAlign: TextAlign.center,
                style: PassportStyles.quote,
              ),
            ),
          Positioned(
            left: 26,
            right: 18,
            bottom: 26,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Only(
                  label: l10n.passportOnlyYou,
                  value: list(comparison.onlyMine),
                ),
                const SizedBox(height: 4),
                _Only(
                  label: l10n.passportOnlyThem(upper),
                  value: list(comparison.onlyTheirs),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One country you both have: its name in its ink, your towns and theirs.
class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.code,
    required this.name,
    required this.style,
    required this.mine,
    required this.theirs,
    required this.both,
    required this.onTap,
  });

  final String code;
  final String name;
  final PassportStampStyle style;
  final List<PassportTown> mine;
  final List<PassportTown> theirs;

  /// Towns you were both in: a note in their margin.
  final List<String> both;
  final void Function(PassportTown town) onTap;

  @override
  Widget build(BuildContext context) {
    Widget stamps(List<PassportTown> towns) => Row(
      children: [
        for (final (i, town) in towns.indexed)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Semantics(
              button: true,
              label: '${town.town}. $name',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => onTap(town),
                child: SizedBox(
                  width: 66,
                  height: 66,
                  child: Transform.rotate(
                    angle: i.isEven ? -0.08 : 0.1,
                    child: FittedBox(
                      child: PassportTownStamp(
                        town: town,
                        style: style,
                        countryName: name,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return Stack(
      children: [
        Positioned(
          left: 8,
          top: 0,
          child: Text(
            name.toUpperCase(),
            style: PassportStyles.title.copyWith(
              fontSize: 13,
              color: style.ink,
            ),
          ),
        ),
        Positioned(left: 8, top: 22, child: stamps(mine)),
        Positioned(left: 154, top: 22, child: stamps(theirs)),
        if (both.isNotEmpty)
          Positioned(
            left: 154,
            right: 0,
            top: 0,
            child: Text(
              '${context.l10n.passportBothNote} ${both.first}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PassportStyles.quote.copyWith(
                fontSize: 15,
                color: AppColors.passportInk,
              ),
            ),
          ),
      ],
    );
  }
}

class _Only extends StatelessWidget {
  const _Only({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$label  ', style: PassportStyles.field),
        TextSpan(
          text: value,
          style: PassportStyles.value.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    ),
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
  );
}
