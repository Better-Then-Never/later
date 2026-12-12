import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../history_index.dart';
import '../near_you.dart';
import '../on_this_day.dart';
import 'capsule_square.dart';

/// "Today" at the top of "My capsules": cards that swipe sideways, each one
/// thing to do today. First the capsules that are yours to open (wrapped: a
/// tap leads to the map, where they are opened), the ones opened today, the
/// places nearby, then the ones made on this day in earlier years.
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
  });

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
    final cards = <Widget>[
      for (final capsule in yours)
        _TodayCard(
          key: ValueKey('yours-${capsule.id}'),
          accent: true,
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
    this.accent = false,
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

  /// A green edge and a green first line: it is yours to open.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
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
              border: accent
                  ? Border.all(color: AppColors.brandGreen, width: 2)
                  : null,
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
                          accent ? palette.accentText : palette.textSecondary,
                          bold: accent,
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
