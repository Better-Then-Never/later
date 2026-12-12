import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../achievements/streak_flame.dart';
import '../history_index.dart';
import '../near_you.dart';
import '../on_this_day.dart';
import 'capsule_square.dart';

/// "Today" at the top of "My capsules": cards that swipe sideways, each one
/// thing to do today. First the capsules that are yours to open (wrapped: a
/// tap leads to the map, where they are opened), the ones opened today, the
/// places nearby, then the ones made on this day in earlier years. The row
/// is never empty (Figma page 24, F; owner, 12 Dec): a streak that ends
/// tonight comes first, with no capsule left today there is an invitation
/// to leave one, today's capsule shows once it is left, and the next one to
/// open ends the row.
class TodayStrip extends StatelessWidget {
  const TodayStrip({
    super.key,
    required this.yours,
    required this.memories,
    required this.now,
    required this.shown,
    required this.onYours,
    required this.onOpen,
    this.opened = const [],
    this.near = const [],
    this.onNear,
    this.distance,
    this.streak = 0,
    this.streakAtRisk = false,
    this.leftToday,
    this.leftTodayStanding = CapsuleStanding.open,
    this.onLeave,
    this.next,
    this.nextStanding = CapsuleStanding.waitsDay,
    this.onNext,
  });

  /// The streak in days (0: none), and whether it ends tonight unless a
  /// capsule is left today.
  final int streak;
  final bool streakAtRisk;

  /// The capsule left today (the newest), and how it stands.
  final Capsule? leftToday;
  final CapsuleStanding leftTodayStanding;

  /// To the camera, from the cards that ask for today's capsule.
  final VoidCallback? onLeave;

  /// The waiting capsule whose day comes soonest.
  final Capsule? next;
  final CapsuleStanding nextStanding;
  final void Function(Capsule capsule)? onNext;

  /// May be opened and never unwrapped, the newest first.
  final List<Capsule> yours;

  /// Made on today's date in earlier years, open.
  final List<Capsule> memories;
  final DateTime now;

  /// A capsule with its photo when it may show it (CapsuleLocks).
  final Capsule Function(Capsule capsule) shown;

  /// A tap on a wrapped capsule: to the map, where it is opened.
  final void Function(Capsule capsule) onYours;

  /// Their day came today and they have been opened: shown with the photo.
  final List<Capsule> opened;

  /// A tap on a card.
  final void Function(Capsule capsule) onOpen;

  /// Places close to the phone with a photo of an earlier year and none of
  /// this one: "Take it again".
  final List<NearSpot> near;
  final void Function(NearSpot spot)? onNear;

  /// Metres as words ("350 m").
  final String Function(double metres)? distance;

  static const _photo = 152.0;
  static const _width = _photo + 16;

  /// The strip's height at the phone's text size: the photo, three lines
  /// (12, 16 and 13 sp) and the card's padding.
  static double heightFor(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return 8 +
        _photo +
        8 +
        (scaler.scale(12) + scaler.scale(16) + scaler.scale(13)) * 1.2 +
        2 +
        12 +
        // The green edge of an "Opens today" card, and the room around the
        // cards (2 above, 12 under for the shadow), rounded up.
        4 +
        16;
  }

  /// "Waited 25 days", or that its day is today.
  String _waited(AppLocalizations l10n, Capsule capsule) {
    final openAt = capsule.openAt?.toLocal();
    final left = capsule.createdAt;
    final waited = left == null ? 0 : now.difference(left).inDays;
    return openAt != null && DateUtils.isSameDay(openAt, now)
        ? l10n.historyTodayOpens(waited)
        : l10n.historyTodayYours(waited);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Whole hours to midnight, the one that has begun counted.
    final hours = (24 - now.hour).clamp(1, 24);
    final nextDay = next?.openAt?.toLocal();
    final leftTodayOpen = leftTodayStanding == CapsuleStanding.open;
    final cards = <Widget>[
      if (leftToday == null && streakAtRisk && streak > 0)
        _TodayCard(
          key: const ValueKey('streak'),
          edge: AppColors.warningOrange,
          square: _Tinted(
            color: AppColors.warningOrange,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const StreakFlame(size: 58),
                const SizedBox(height: 6),
                Text(
                  '$streak',
                  textScaler: TextScaler.noScaling,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 26,
                    height: 1.1,
                    fontWeight: FontWeight.bold,
                    color: context.palette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          line: l10n.historyStreakEnds(hours),
          title: l10n.historyStreakKeep,
          action: l10n.historyLeaveToday,
          onTap: () => onLeave?.call(),
        ),
      for (final capsule in yours)
        _TodayCard(
          key: ValueKey('yours-${capsule.id}'),
          edge: AppColors.brandGreen,
          square: CapsuleSquare(
            capsule: capsule,
            standing: CapsuleStanding.yours,
            now: now,
            size: _photo,
            radius: 14,
          ),
          line: _waited(l10n, capsule),
          title: capsule.title,
          action: l10n.historyTodayOnMap,
          onTap: () => onYours(capsule),
        ),
      for (final capsule in opened)
        _TodayCard(
          key: ValueKey('opened-${capsule.id}'),
          square: CapsuleSquare(
            capsule: shown(capsule),
            standing: CapsuleStanding.open,
            now: now,
            size: _photo,
            radius: 14,
          ),
          tag: l10n.historyOpenedToday,
          line: _waited(l10n, capsule),
          title: capsule.title,
          action: l10n.historyTodayOpenIt,
          onTap: () => onOpen(capsule),
        ),
      if (leftToday == null && !(streakAtRisk && streak > 0))
        _TodayCard(
          key: const ValueKey('leave'),
          square: _Tinted(
            color: AppColors.brandGreen,
            child: Center(
              child: Image.asset(
                AppIcons.cameraFull,
                width: 64,
                height: 64,
                color: context.palette.icon,
              ),
            ),
          ),
          line: l10n.historyNothingToday,
          title: l10n.historyLeaveHere,
          action: l10n.historyOpenCamera,
          onTap: () => onLeave?.call(),
        ),
      for (final spot in near)
        _TodayCard(
          key: ValueKey('near-${spot.first.id}'),
          square: CapsuleSquare(
            capsule: shown(spot.first),
            standing: CapsuleStanding.open,
            now: now,
            size: _photo,
            radius: 14,
          ),
          tag: l10n.historyNearFromYou(
            distance?.call(spot.metres) ?? '${spot.metres.round()}',
          ),
          greenTag: true,
          line: l10n.historyStoodHere(spot.yearsAgo(now)),
          title: spot.first.title,
          action: l10n.historyTakeAgain,
          onTap: () => onNear?.call(spot),
        ),
      for (final capsule in memories)
        _TodayCard(
          key: ValueKey('day-${capsule.id}'),
          square: CapsuleSquare(
            capsule: shown(capsule),
            standing: CapsuleStanding.open,
            now: now,
            size: _photo,
            radius: 14,
          ),
          tag: l10n.historyOnThisDay,
          line: switch ((
            l10n.historyYearsAgo(OnThisDay.yearsAgo(capsule, now)),
            capsule.placeName?.trim(),
          )) {
            (final ago, final town?) when town.isNotEmpty =>
              l10n.historyOnThisDayWhere(ago, town),
            (final ago, _) => ago,
          },
          title: capsule.title,
          action: l10n.historyTodayOpenIt,
          onTap: () => onOpen(capsule),
        ),
      if (leftToday case final capsule?)
        _TodayCard(
          key: ValueKey('left-${capsule.id}'),
          square: CapsuleSquare(
            capsule: shown(capsule),
            standing: leftTodayStanding,
            now: now,
            size: _photo,
            radius: 14,
          ),
          tag: l10n.historyLeftToday,
          line: streak > 0 && !streakAtRisk
              ? l10n.historyStreakSafe(streak)
              : l10n.historyTodayLabel,
          greenLine: streak > 0 && !streakAtRisk,
          title: capsule.title,
          action: leftTodayOpen
              ? l10n.historyTodayOpenIt
              : l10n.historyTodayOnMap,
          onTap: () => leftTodayOpen ? onOpen(capsule) : onYours(capsule),
        ),
      if ((next, nextDay) case (final capsule?, final day?))
        _TodayCard(
          key: ValueKey('next-${capsule.id}'),
          square: CapsuleSquare(
            capsule: shown(capsule),
            standing: nextStanding,
            now: now,
            size: _photo,
            radius: 14,
          ),
          line: l10n.historyNextToOpen(
            DateFormat.MMMd(l10n.localeName).format(day),
          ),
          title: capsule.title,
          action: l10n.historySeeWaiting,
          onTap: () => onNext?.call(capsule),
        ),
    ];
    return SizedBox(
      height: heightFor(context),
      // All the cards are built at once and each keeps its own picture: a
      // card built as it scrolled into view (a capsule not opened yet draws
      // a whole pattern) held the row back for a moment (owner, 12 Dec).
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(top: 2, bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, card) in cards.indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              RepaintBoundary(key: card.key, child: card),
            ],
          ],
        ),
      ),
    );
  }
}

/// One card of the strip: a square, a small line, the title and a green
/// action.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    super.key,
    required this.square,
    required this.line,
    required this.title,
    required this.action,
    required this.onTap,
    this.tag,
    this.greenTag = false,
    this.edge,
    this.greenLine = false,
  });

  final Widget square;
  final String line;
  final String title;
  final String action;
  final VoidCallback onTap;

  /// A white pill on the photo's corner ("On this day").
  final String? tag;

  /// The pill is green with white words ("350 m from you").
  final bool greenTag;

  /// An edge in this colour and a bold first line: green for a capsule
  /// that is yours to open, orange for a streak that ends tonight.
  final Color? edge;

  /// The first line is green and bold without an edge ("Streak safe").
  final bool greenLine;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = edge != null;
    TextStyle style(double size, Color color, {bool bold = true}) =>
        AppTextStyles.body.copyWith(
          fontSize: size,
          height: 1.2,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color,
        );
    return AppPressable(
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: TodayStrip._width + (accent ? 4 : 0),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(AppRadii.m),
              border: edge == null ? null : Border.all(color: edge!, width: 2),
              boxShadow: AppShadows.card(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    square,
                    if (tag case final words?)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: greenTag
                                ? AppColors.brandGreen
                                : palette.surface,
                            borderRadius: BorderRadius.circular(AppRadii.s),
                          ),
                          child: Text(
                            words,
                            textScaler: TextScaler.noScaling,
                            style: style(
                              12,
                              greenTag
                                  ? AppColors.onAccent
                                  : palette.textPrimary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style(
                          12,
                          edge == AppColors.warningOrange
                              ? AppColors.warningOrange
                              : accent || greenLine
                              ? palette.accentText
                              : palette.textSecondary,
                          bold: accent || greenLine,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style(16, palette.textPrimary),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '$action  →',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style(13, palette.accentText),
                      ),
                    ],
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

/// The square of a card without a photo: a soft tint with a drawing in it.
class _Tinted extends StatelessWidget {
  const _Tinted({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: TodayStrip._photo,
    height: TodayStrip._photo,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );
}
