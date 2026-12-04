import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/world.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/app_image_cache.dart';
import '../../data/services/profile_image_cache.dart';
import '../users/user_directory.dart';
import 'passport_data.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';
import 'passport_stamps_page.dart';

/// You and a friend (Figma 7306:11), the first page of a friend's
/// Passport: both photos, how many countries you have in common, then
/// each of them with your towns on the left and theirs on the right as
/// small stamps, and a handwritten note when you were in the same town.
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

  /// Opens a town's sheet, in the style of the passport it is stamped in.
  final Future<void> Function(PassportTown town, WorldSummary whose) onTapTown;

  /// Countries the page has room for; more are counted on top.
  static const shownCountries = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final upper = friendName.toUpperCase();
    final myTowns = PassportData.towns(mine);
    final theirTowns = PassportData.towns(theirs);
    final shared = comparison.countries.take(shownCountries).toList();
    return PassportPaper(
      label: l10n.passportTogetherLabel(upper),
      number: 1,
      padding: EdgeInsets.zero,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 62.7,
            top: 48.5,
            child: Transform.rotate(
              angle: 4 * math.pi / 180,
              child: _Photo(uid: myUid),
            ),
          ),
          Positioned(
            left: 189.1,
            top: 43.2,
            child: Transform.rotate(
              angle: -4 * math.pi / 180,
              child: _Photo(uid: friendUid),
            ),
          ),
          Positioned(
            left: 150,
            top: 70,
            child: ExcludeSemantics(
              child: Text(
                '&',
                style: PassportStyles.handwriting.copyWith(
                  fontSize: 34,
                  height: 1.2,
                  color: AppColors.passportInk,
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 150,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                l10n
                    .passportCountriesInCommon(comparison.countries.length)
                    .toUpperCase(),
                maxLines: 1,
                style: PassportStyles.value.copyWith(fontSize: 13),
              ),
            ),
          ),
          if (shared.isNotEmpty) ...[
            Positioned(
              left: 26,
              top: 176,
              child: Text(l10n.passportYou, style: PassportStyles.label),
            ),
            Positioned(
              left: 186,
              right: 16,
              top: 176,
              child: Text(
                upper,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: PassportStyles.label,
              ),
            ),
            // Between your side and theirs.
            const Positioned(
              left: 164,
              top: 188,
              width: 0.8,
              height: 380,
              child: ColoredBox(color: AppColors.passportHairline),
            ),
            for (final (r, code) in shared.indexed)
              Positioned(
                left: 0,
                right: 0,
                top: 192 + r * 124.0,
                height: 124,
                child: _CountryRow(
                  name: countryName(code),
                  style: PassportData.styleOf(mine, code),
                  // One ink per country on this page: yours.
                  theirStyle: PassportData.styleOf(mine, code),
                  mine: [
                    for (final t in myTowns)
                      if (t.countryCode == code) t,
                  ].take(2).toList(),
                  theirs: [
                    for (final t in theirTowns)
                      if (t.countryCode == code) t,
                  ].take(2).toList(),
                  both: [
                    for (final t in comparison.towns)
                      if (t.countryCode == code) t.town,
                  ],
                  onTapMine: (t) => onTapTown(t, mine),
                  onTapTheirs: (t) => onTapTown(t, mine),
                ),
              ),
          ] else
            Positioned(
              left: 40,
              right: 40,
              top: 250,
              child: Text(
                l10n.passportNothingShared,
                textAlign: TextAlign.center,
                style: PassportStyles.handwriting.copyWith(
                  fontSize: 24,
                  color: AppColors.passportInk,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A holder's photo as a small print: 76 x 92, a 4 dp paper border, a
/// soft shadow.
class _Photo extends StatelessWidget {
  const _Photo({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final profile = context.select<UserDirectory, UserProfile?>(
      (d) => d.profile(uid),
    );
    final url = context.select<ProfileImageCache, String?>(
      (c) => c.url(uid, ProfileImageKind.profile, small: true),
    );
    final name = profile?.name ?? '';
    return Semantics(
      image: true,
      label: name.isEmpty ? null : context.l10n.profileStampLabel(name),
      child: Container(
        width: 76,
        height: 92,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.passportEdge,
          borderRadius: BorderRadius.circular(3),
          boxShadow: [
            BoxShadow(
              color: AppColors.mediaBlack.withValues(alpha: 0.15),
              offset: const Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: AppColors.passportHairline, width: 4),
        ),
        child: url == null
            ? Center(
                child: Text(
                  profile?.initial ?? '',
                  style: PassportStyles.title.copyWith(
                    fontSize: 30,
                    color: AppColors.passportHairline,
                  ),
                ),
              )
            : Image(
                image: AppImageCache.provider(url, width: 228),
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
      ),
    );
  }
}

/// One country you both have: its mark and name in its ink, your towns'
/// stamps on the left, theirs on the right, a note over theirs when you
/// were in the same town.
class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.name,
    required this.style,
    required this.theirStyle,
    required this.mine,
    required this.theirs,
    required this.both,
    required this.onTapMine,
    required this.onTapTheirs,
  });

  final String name;
  final PassportStampStyle style;
  final PassportStampStyle theirStyle;
  final List<PassportTown> mine;
  final List<PassportTown> theirs;
  final List<String> both;
  final void Function(PassportTown town) onTapMine;
  final void Function(PassportTown town) onTapTheirs;

  /// A stamp's place in the row: (left, top, lean in degrees).
  static const _mine = [(16.4, 29.3, 6.0), (93.3, 22.4, -6.0)];
  static const _theirs = [(182.8, 23.0, -5.0), (247.0, 28.8, 5.0)];

  Widget _stamp(
    PassportTown town,
    PassportStampStyle style,
    (double, double, double) place,
    void Function(PassportTown) onTap,
  ) {
    // Round stamps 66 wide; the wide ones as wide as they go.
    final full = PassportStamp.sizeOf(style.shape);
    final scale = math.min(66 / full.height, 74.5 / full.width);
    final size = full * scale;
    return Positioned(
      left: place.$1 + (66 - size.width) / 2,
      top: place.$2 + (66 - size.height) / 2,
      width: size.width,
      height: size.height,
      child: Semantics(
        button: true,
        label: '${town.town}. $name',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => onTap(town),
          child: Transform.rotate(
            angle: place.$3 * math.pi / 180,
            child: FittedBox(
              child: PassportTownStamp(
                town: town,
                style: style,
                countryName: name,
                compact: true,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: 26,
        top: 2,
        child: PassportCountryMark(style: style, size: 14),
      ),
      Positioned(
        left: 46,
        top: 0,
        width: 112,
        child: Text(
          name.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: PassportStyles.title.copyWith(
            fontSize: 15,
            height: 1.2,
            color: style.ink,
          ),
        ),
      ),
      for (final (i, town) in mine.indexed)
        _stamp(town, style, _mine[i], onTapMine),
      for (final (i, town) in theirs.indexed)
        _stamp(town, theirStyle, _theirs[i], onTapTheirs),
      if (both.isNotEmpty)
        Positioned(
          left: 195,
          right: 8,
          top: -3,
          child: Transform.rotate(
            angle: 3 * math.pi / 180,
            alignment: Alignment.centerLeft,
            child: Text(
              '${context.l10n.passportBothNote} ${both.first}',
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: PassportStyles.handwriting.copyWith(
                fontSize: 16,
                height: 1.2,
                color: AppColors.passportInk,
              ),
            ),
          ),
        ),
    ],
  );
}
