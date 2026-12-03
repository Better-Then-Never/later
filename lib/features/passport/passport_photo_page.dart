import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_dates.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/world.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/app_image_cache.dart';
import '../../data/services/profile_image_cache.dart';
import 'passport_data.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';

/// The Passport's data page (Figma page 19, P2 data page): under a
/// laminate that shines as the phone tilts, the holder's photo, name,
/// username, home town and first stamp, their countries, towns and
/// capsules, their signature; the first country stamped across the
/// laminate's edge; the machine-readable lines at the foot.
class PassportPhotoPage extends StatelessWidget {
  const PassportPhotoPage({
    super.key,
    required this.uid,
    required this.profile,
    required this.world,
    required this.countryName,
    this.sheen = 0.5,
  });

  final String uid;
  final UserProfile? profile;
  final WorldSummary world;
  final String Function(String code) countryName;

  /// Where the laminate catches the light (0..1).
  final double sheen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = this.profile;
    final name = PassportData.splitName(profile?.name ?? '');
    final username = profile?.username ?? '';
    final homeTown = profile?.homeTown.trim() ?? '';
    final capsules = profile?.stats.capsules ?? 0;
    final since = PassportData.since(world);
    final first = world.countries.isEmpty ? null : world.countries.first;
    final firstDay = first?.first;
    final signature = [
      if (name.given.isNotEmpty) name.given.split(' ').first,
      if (name.hasSurname) '${name.surname.characters.first}.',
    ].join(' ');
    final fields = <(String, String)>[
      if (name.hasSurname) ...[
        (l10n.passportSurname, name.surname.toUpperCase()),
        (l10n.passportGivenNames, name.given.toUpperCase()),
      ] else if (name.given.isNotEmpty)
        (l10n.passportName, name.given.toUpperCase()),
      if (username.isNotEmpty) (l10n.passportUsername, '@$username'),
      if (homeTown.isNotEmpty) (l10n.passportHomeTown, homeTown.toUpperCase()),
      if (since != null)
        (
          l10n.passportFirstStamp,
          AppDates.medium(since, l10n.localeName).toUpperCase(),
        ),
    ];
    return PassportPaper(
      number: 1,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            left: 26,
            top: 22,
            child: Text(
              l10n.passportCoverBrand,
              style: PassportStyles.title.copyWith(
                fontSize: 12,
                letterSpacing: 3.6,
              ),
            ),
          ),
          Positioned(
            left: 96,
            right: 60,
            top: 26,
            child: Text(
              l10n.passportPhotoLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PassportStyles.label.copyWith(
                fontSize: 7.5,
                letterSpacing: 1.2,
              ),
            ),
          ),
          // The laminate over the holder's details.
          Positioned(
            left: 12,
            top: 46,
            width: 304,
            height: 330,
            child: _Laminate(sheen: sheen),
          ),
          Positioned(
            left: 26,
            top: 62,
            width: 104,
            height: 134,
            child: _HolderPhoto(uid: uid, profile: profile),
          ),
          Positioned(
            left: 146,
            top: 60,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (field, value) in fields)
                  PassportField(name: field, value: value),
              ],
            ),
          ),
          // A faint second copy of the photo, as passports print one.
          Positioned(
            left: 264,
            top: 214,
            width: 40,
            height: 52,
            child: Opacity(
              opacity: 0.28,
              child: _HolderPhoto(uid: uid, profile: profile, faint: true),
            ),
          ),
          const Positioned(
            left: 26,
            top: 220,
            width: 220,
            child: PassportRule(margin: 0),
          ),
          Positioned(
            left: 26,
            top: 230,
            width: 228,
            child: Row(
              children: [
                PassportNumber(
                  value: world.countryCount,
                  name: l10n.passportCountriesLabel,
                ),
                PassportNumber(
                  value: world.cityCount,
                  name: l10n.passportTownsLabel,
                ),
                PassportNumber(
                  value: capsules,
                  name: l10n.passportCapsulesLabel,
                ),
              ],
            ),
          ),
          Positioned(
            left: 26,
            top: 292,
            child: Text(
              l10n.passportSignature.toUpperCase(),
              style: PassportStyles.field,
            ),
          ),
          if (signature.isNotEmpty)
            Positioned(
              left: 30,
              top: 300,
              width: 150,
              child: ExcludeSemantics(
                child: Transform.rotate(
                  angle: -0.07,
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(signature, style: PassportStyles.handwriting),
                  ),
                ),
              ),
            ),
          const Positioned(
            left: 26,
            top: 348,
            width: 150,
            child: PassportRule(margin: 0),
          ),
          // The first country, stamped across the laminate's edge.
          if (first != null && firstDay != null)
            Positioned(
              left: 180,
              top: 342,
              child: Transform.rotate(
                angle: 0.21,
                child: PassportStamp(
                  style: PassportData.styleOf(world, first.code),
                  town: countryName(first.code),
                  date: AppDates.medium(firstDay, l10n.localeName),
                  count: l10n.passportFirstEntry,
                  small: true,
                ),
              ),
            ),
          Positioned(
            left: 18,
            right: 12,
            top: 500,
            child: _Mrz(
              lines: [
                'P<LTR${PassportData.mrz([name.surname, name.given], length: 34)}',
                PassportData.mrz([
                  username,
                  '$capsules'.padLeft(2, '0'),
                  '${world.countryCount}'.padLeft(2, '0'),
                  '${world.cityCount}'.padLeft(2, '0'),
                ], length: 39),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The holder's photo, square-cut like a passport's; their initial on
/// paper while it loads or when there is none.
class _HolderPhoto extends StatelessWidget {
  const _HolderPhoto({
    required this.uid,
    required this.profile,
    this.faint = false,
  });

  final String uid;
  final UserProfile? profile;
  final bool faint;

  @override
  Widget build(BuildContext context) {
    final url = context.select<ProfileImageCache, String?>(
      (c) => c.url(uid, ProfileImageKind.profile, small: faint),
    );
    return ExcludeSemantics(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.passportEdge,
          borderRadius: BorderRadius.circular(faint ? 2 : 3),
          border: Border.all(color: AppColors.passportHairline),
        ),
        child: url == null
            ? Center(
                child: Text(
                  profile?.initial ?? '',
                  style: PassportStyles.title.copyWith(
                    fontSize: faint ? 18 : 40,
                    color: AppColors.passportHairline,
                  ),
                ),
              )
            : Image(
                image: AppImageCache.provider(url, width: faint ? 120 : 312),
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
      ),
    );
  }
}

/// The laminate: a clear sheet with a rainbow sheen that moves with
/// [sheen].
class _Laminate extends StatelessWidget {
  const _Laminate({required this.sheen});

  final double sheen;

  @override
  Widget build(BuildContext context) {
    final shift = (sheen - 0.5) * 1.6;
    return IgnorePointer(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.onAccent),
          color: AppColors.onAccent.withValues(alpha: 0.25),
        ),
        foregroundDecoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1 + shift, -1),
            end: Alignment(1 + shift, 1),
            colors: [
              AppColors.holoPink.withValues(alpha: 0),
              AppColors.holoPink.withValues(alpha: 0.2),
              AppColors.holoBlue.withValues(alpha: 0.24),
              AppColors.holoYellow.withValues(alpha: 0.2),
              AppColors.holoBlue.withValues(alpha: 0),
            ],
            stops: const [0, 0.25, 0.42, 0.58, 0.83],
          ),
        ),
      ),
    );
  }
}

/// The machine-readable lines at the foot of a page, shrunk to its width.
class _Mrz extends StatelessWidget {
  const _Mrz({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines)
            Text(line, maxLines: 1, softWrap: false, style: PassportStyles.mrz),
        ],
      ),
    ),
  );
}
