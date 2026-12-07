import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/app_dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../data/models/geo_position.dart';
import '../../capsules/opening/capsule_locks.dart';
import '../../capsules/opening/capsule_openings.dart';
import '../../map/current_location.dart';
import '../../map/widgets/capsule_info_panel.dart';
import '../../users/user_directory.dart';
import '../capsule_labels.dart';
import '../history_index.dart';
import 'capsule_square.dart';

/// How [capsule] stands for the signed-in user at [now], from the locks
/// and the unwrapped capsules [context] has (by its date alone without
/// them, as in tests).
CapsuleStanding capsuleStandingAt(
  BuildContext context,
  Capsule capsule,
  DateTime now,
) {
  // Without the locks nobody opened a place capsule at its spot.
  final mayOpen =
      CapsuleLocks.maybeOf(context)?.mayOpen(capsule, now) ??
      (capsule.isOpen(now) && !capsule.opensHere);
  var wrapped = false;
  if (mayOpen && !capsule.pending) {
    try {
      final uid = context.select<SessionController, String?>((s) => s.uid);
      wrapped = context.select<CapsuleOpenings, bool>(
        (o) => o.isWrapped(capsule, uid, now),
      );
    } on ProviderNotFoundException {
      wrapped = false;
    }
  }
  return CapsuleStanding.of(capsule, now, mayOpen: mayOpen, wrapped: wrapped);
}

/// One capsule in "My capsules" (Figma page 22, "Every row kind"): its
/// square, the title, a grey line (the town, the day, who it was made
/// with), a state line in the map card's words, and on the right its pin
/// and the heart.
///
/// 92 dp tall at the normal text size. The time left is as of [now]: the
/// page passes a clock that moves once a minute.
class HistoryCapsuleRow extends StatelessWidget {
  const HistoryCapsuleRow({
    super.key,
    required this.capsule,
    required this.now,
    required this.isFavorite,
    required this.onFavoriteTap,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.waitingForWifi = false,
    this.where,
  });

  final Capsule capsule;
  final DateTime now;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;

  /// An uploading capsule waits for Wi-Fi, not for any connection.
  final bool waitingForWifi;

  /// In place of the town in the grey line (the place, on a town's page).
  final String? where;

  static const double square = 68;
  static const double padding = 12;

  /// Where the hairline between two rows starts: past the square.
  static const double dividerIndent = padding + square + 12;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final standing = capsuleStandingAt(context, capsule, now);
    final shown = CapsuleLocks.shown(context, capsule, now);
    final state = _stateOf(context, standing);
    final waiting = standing.isWaiting;
    return Semantics(
      button: onTap != null,
      selected: isSelected,
      child: Material(
        color: isSelected ? palette.selectedCapsule : palette.surface,
        child: Stack(
          children: [
            InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              child: Padding(
                padding: const EdgeInsets.all(padding),
                child: Row(
                  children: [
                    CapsuleSquare(
                      capsule: shown,
                      standing: standing,
                      now: now,
                      size: square,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            capsule.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _style(16, palette.textPrimary, bold: true),
                          ),
                          const SizedBox(height: 2),
                          FitLine(
                            _metaOf(context, standing),
                            style: _style(12, palette.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Image.asset(
                                state.icon,
                                width: 14,
                                height: 14,
                                excludeFromSemantics: true,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: FitLine(
                                  state.words,
                                  style: _style(
                                    13,
                                    waiting ||
                                            standing ==
                                                CapsuleStanding.uploading
                                        ? palette.textPrimary
                                        : palette.accentText,
                                    bold: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          AppIcons.capsulePin(capsule.color.name),
                          width: 22,
                          height: 22,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: 10),
                        // Taps land on the target over it (below).
                        ExcludeSemantics(child: HeartMark(on: isFavorite)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // The heart's 44 dp target, centred on the heart.
            PositionedDirectional(
              end: padding + 11 - 22,
              bottom: 0,
              top: 0,
              width: 44,
              child: Align(
                alignment: const Alignment(0, 0.67),
                child: SizedBox.square(
                  dimension: 44,
                  child: Semantics(
                    button: true,
                    label: isFavorite
                        ? l10n.historyRemoveFromFavorites
                        : l10n.historyAddToFavorites,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onFavoriteTap,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static TextStyle _style(double size, Color color, {bool bold = false}) =>
      AppTextStyles.body.copyWith(
        fontSize: size,
        height: 1.2,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: color,
      );

  static String _join(List<String?> parts) => [
    for (final part in parts)
      if (part != null && part.isNotEmpty) part,
  ].join(' · ');

  /// "Kraków · left 12 Nov 2026 · Friends", "Warszawa · 3 Dec 2026 · with
  /// Bob, Ola": the longest first, then shorter ones for a narrow phone.
  List<String> _metaOf(BuildContext context, CapsuleStanding standing) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final town = where ?? capsule.placeName?.trim();
    final made = HistoryIndex.momentOf(capsule);
    final who = capsule.privacy.whoLabel(l10n);
    final long = made == null ? null : AppDates.medium(made, locale);
    final short = made == null ? null : AppDates.compact(made, locale, now);
    switch (standing) {
      case CapsuleStanding.uploading:
        final at = made ?? now;
        final day = DateUtils.isSameDay(at, now)
            ? l10n.historyRowToday(DateFormat.Hm(locale).format(at))
            : AppDates.medium(at, locale);
        return [
          _join([town, day, who]),
          _join([town, day]),
        ];
      case CapsuleStanding.waitsDay ||
          CapsuleStanding.waitsDayThere ||
          CapsuleStanding.waitsThere ||
          CapsuleStanding.yours:
        String? left(String? day) =>
            day == null ? null : l10n.historyRowLeft(day);
        return [
          _join([town, left(long), who]),
          _join([town, left(short), who]),
          _join([town, left(short)]),
        ];
      case CapsuleStanding.open:
        final openAt = capsule.openAt?.toLocal();
        final kind = CapsuleLockKind.of(capsule);
        if (short != null &&
            openAt != null &&
            (kind == CapsuleLockKind.day || kind == CapsuleLockKind.both)) {
          // It waited for a day: both days, short.
          final opened = l10n.historyRowOpened(
            AppDates.compact(openAt, locale, now),
          );
          return [
            _join([town, l10n.historyRowLeft(short), opened]),
            _join([town, opened]),
          ];
        }
        final names = _friendsOf(context);
        final friends = names == null ? null : l10n.historyRowWith(names);
        return [
          _join([town, long, friends]),
          _join([town, short, friends]),
          _join([town, short]),
        ];
    }
  }

  /// The first names of the others who made it; null alone, or while the
  /// names load.
  String? _friendsOf(BuildContext context) {
    final String? me;
    try {
      me = context.select<SessionController, String?>((s) => s.uid);
    } on ProviderNotFoundException {
      return null;
    }
    final others = [
      if (capsule.ownerId != me) capsule.ownerId,
      for (final id in capsule.coAuthors)
        if (id != me) id,
    ];
    if (others.isEmpty) return null;
    try {
      final names = context.select<UserDirectory, String>(
        (d) => [
          for (final id in others) d.profile(id)?.name.split(' ').first ?? '',
        ].where((n) => n.isNotEmpty).join(', '),
      );
      return names.isEmpty ? null : names;
    } on ProviderNotFoundException {
      return null;
    }
  }

  ({String icon, List<String> words}) _stateOf(
    BuildContext context,
    CapsuleStanding standing,
  ) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final who = capsule.privacy.whoLabel(l10n);
    switch (standing) {
      case CapsuleStanding.uploading:
        return (
          icon: AppIcons.friendsPending,
          words: [
            waitingForWifi
                ? l10n.historyWaitingWifi
                : l10n.historyWaitingUpload,
          ],
        );
      case CapsuleStanding.waitsDay:
        final openAt = capsule.openAt!.toLocal();
        final time = CapsuleInfoPanel.formatDuration(
          capsule.timeUntilOpen(now),
          l10n,
        );
        return (
          icon: AppIcons.capsuleTimer,
          words: [
            l10n.historyStateOpensInOn(time, AppDates.medium(openAt, locale)),
            l10n.historyStateOpensInOn(
              time,
              AppDates.compact(openAt, locale, now),
            ),
            l10n.mapCapsuleOpensIn(time),
          ],
        );
      case CapsuleStanding.waitsDayThere:
        final openAt = capsule.openAt!.toLocal();
        final away = _away(context);
        final short = l10n.mapCapsuleOpensOnHere(
          AppDates.compact(openAt, locale, now),
        );
        return (
          icon: AppIcons.capsuleTimer,
          words: [
            _join([
              l10n.mapCapsuleOpensOnHere(AppDates.medium(openAt, locale)),
              away,
            ]),
            _join([short, away]),
            short,
          ],
        );
      case CapsuleStanding.waitsThere:
        final metres = _metres(context);
        final there = metres != null && metres <= CapsuleInfoPanel.openRadius;
        final headline = there
            ? l10n.mapCapsuleYouAreHere
            : capsule.openAt == null
            ? l10n.mapCapsuleBeThere
            : l10n.mapCapsuleReadyToOpen;
        return (
          icon: AppIcons.capsuleLocation,
          words: [
            _join([headline, CapsuleInfoPanel.awayLabel(metres, l10n)]),
            headline,
          ],
        );
      case CapsuleStanding.yours:
        return (
          icon: AppIcons.profileDone,
          words: [
            _join([l10n.mapCapsuleYoursToOpen, who]),
            l10n.mapCapsuleYoursToOpen,
          ],
        );
      case CapsuleStanding.open:
        final (label, day) = switch (CapsuleLockKind.of(capsule)) {
          CapsuleLockKind.none || CapsuleLockKind.place => (null, null),
          _ => CapsuleInfoPanel.openedLabel(capsule, now, l10n),
        };
        // "Opened yesterday"; an older day is in the grey line already.
        final words = label != null && day == null
            ? label
            : l10n.historyStateOpen;
        return (
          icon: AppIcons.profileDone,
          words: [
            _join([words, who]),
            words,
          ],
        );
    }
  }

  double? _metres(BuildContext context) {
    final spot = capsule.location;
    if (spot == null) return null;
    try {
      final me = context.select<CurrentLocation, GeoPosition?>(
        (l) => l.position,
      );
      return me?.distanceTo(spot);
    } on ProviderNotFoundException {
      return null;
    }
  }

  String? _away(BuildContext context) =>
      CapsuleInfoPanel.awayLabel(_metres(context), context.l10n);
}

/// The heart of a capsule: an outline, or red when it is a favourite.
class HeartMark extends StatelessWidget {
  const HeartMark({super.key, required this.on, this.size = 20});

  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (on)
          Padding(
            padding: EdgeInsets.all(size * 0.12),
            child: const SizedBox.expand(
              child: CustomPaint(painter: _HeartFill(AppColors.capsuleRed)),
            ),
          ),
        Image.asset(
          AppIcons.capsuleFavorites,
          width: size,
          height: size,
          excludeFromSemantics: true,
        ),
      ],
    ),
  );
}

/// The red inside of the heart, under its outline.
class _HeartFill extends CustomPainter {
  const _HeartFill(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, h * 0.95)
      ..cubicTo(w * 0.1, h * 0.66, 0, h * 0.45, 0, h * 0.3)
      ..cubicTo(0, h * 0.02, w * 0.38, -h * 0.02, w * 0.5, h * 0.22)
      ..cubicTo(w * 0.62, -h * 0.02, w, h * 0.02, w, h * 0.3)
      ..cubicTo(w, h * 0.45, w * 0.9, h * 0.66, w * 0.5, h * 0.95)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HeartFill old) => old.color != color;
}

/// One line of a row: the first of [candidates] that fits (they go from
/// the longest to the shortest), or the last one with an ellipsis.
class FitLine extends StatelessWidget {
  const FitLine(this.candidates, {super.key, required this.style});

  final List<String> candidates;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final base = DefaultTextStyle.of(context).style.merge(style);
    return LayoutBuilder(
      builder: (context, box) {
        var words = candidates.last;
        final seen = <String>{};
        for (final candidate in candidates) {
          if (!seen.add(candidate)) continue;
          final painter = TextPainter(
            text: TextSpan(text: candidate, style: base),
            maxLines: 1,
            textDirection: direction,
            textScaler: scaler,
          )..layout();
          final fits = painter.width <= box.maxWidth;
          painter.dispose();
          if (fits) {
            words = candidate;
            break;
          }
        }
        return Text(
          words,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }
}
