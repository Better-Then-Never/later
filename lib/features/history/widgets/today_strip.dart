import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../history_index.dart';
import '../near_you.dart';
import '../on_this_day.dart';
import 'capsule_square.dart';

/// "Today" at the top of "My capsules": cards that swipe sideways, each one
/// thing to do today. First the capsules that are yours to open (wrapped,
/// held open right here), then the ones made on this day in earlier years.
class TodayStrip extends StatelessWidget {
  const TodayStrip({
    super.key,
    required this.yours,
    required this.memories,
    required this.now,
    required this.shown,
    required this.onUnwrap,
    required this.onOpen,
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

  /// A wrapped capsule was held open.
  final void Function(Capsule capsule) onUnwrap;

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = <Widget>[
      for (final capsule in yours)
        _UnwrapCard(
          key: ValueKey('yours-${capsule.id}'),
          capsule: capsule,
          now: now,
          onUnwrap: () => onUnwrap(capsule),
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
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(top: 2, bottom: 12),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => cards[i],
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

/// A capsule that is yours to open, wrapped: press and hold and the ring
/// around its seal fills, with ticks you can feel; let go early and it
/// winds back. Full, it opens. A tap opens it the usual way (wrapped, to be
/// held open there); so does a screen reader's double tap.
class _UnwrapCard extends StatefulWidget {
  const _UnwrapCard({
    super.key,
    required this.capsule,
    required this.now,
    required this.onUnwrap,
    required this.onTap,
  });

  final Capsule capsule;
  final DateTime now;
  final VoidCallback onUnwrap;
  final VoidCallback onTap;

  @override
  State<_UnwrapCard> createState() => _UnwrapCardState();
}

class _UnwrapCardState extends State<_UnwrapCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold =
      AnimationController(
          vsync: this,
          duration: AppMotion.holdToOpen,
          reverseDuration: AppMotion.holdWindBack,
        )
        ..addListener(_tick)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _done();
        });
  Offset? _downAt;
  double _lastTick = 0;
  bool _opened = false;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _tick() {
    if (_hold.status != AnimationStatus.forward) return;
    // A tick every tenth of the way, closer to the end a firmer one.
    if (_hold.value - _lastTick >= 0.1) {
      _lastTick = _hold.value;
      unawaited(
        _hold.value > 0.75
            ? HapticFeedback.lightImpact()
            : HapticFeedback.selectionClick(),
      );
    }
  }

  void _down(PointerDownEvent event) {
    if (_opened) return;
    _downAt = event.position;
    _lastTick = _hold.value;
    unawaited(_hold.forward());
  }

  void _move(PointerMoveEvent event) {
    // A drag is the strip scrolling, not a hold.
    final at = _downAt;
    if (at != null && (event.position - at).distance > kTouchSlop) _up();
  }

  void _up() {
    _downAt = null;
    if (!_opened && _hold.status == AnimationStatus.forward) {
      unawaited(_hold.reverse());
    }
  }

  void _done() {
    if (_opened) return;
    _opened = true;
    unawaited(HapticFeedback.heavyImpact());
    widget.onUnwrap();
    // Ready again if the user comes back to it still wrapped.
    _hold.value = 0;
    _opened = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final capsule = widget.capsule;
    final now = widget.now;
    final openAt = capsule.openAt?.toLocal();
    final left = capsule.createdAt;
    final waited = left == null ? 0 : now.difference(left).inDays;
    final today = openAt != null && DateUtils.isSameDay(openAt, now);
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: (_) => _up(),
      onPointerCancel: (_) => _up(),
      child: AnimatedBuilder(
        animation: _hold,
        builder: (context, _) => _TodayCard(
          accent: true,
          square: CapsuleSquare(
            capsule: capsule,
            standing: CapsuleStanding.yours,
            now: now,
            size: TodayStrip._photo,
            radius: 14,
            // Empty until it is held: the ring is the hold here.
            ringProgress: _hold.value,
          ),
          line: today
              ? l10n.historyTodayOpens(waited)
              : l10n.historyTodayYours(waited),
          title: capsule.title,
          action: l10n.historyTodayHold,
          onTap: widget.onTap,
        ),
      ),
    );
  }
}
