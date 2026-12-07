import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../near_you.dart';
import '../pages/places_page.dart';
import '../widgets/capsule_square.dart';
import 'history_sheet.dart';

/// What was chosen in [TakeAgainSheet].
enum TakeAgainAction { showWay, takePhoto, open }

typedef TakeAgainChoice = ({TakeAgainAction action, Capsule capsule});

/// "Take it again" (Figma page 22, "Then and now"): a place the user is
/// near, its photo of every earlier year and an empty square for this
/// year's. The camera then opens with the first photo as a faint guide.
class TakeAgainSheet extends StatelessWidget {
  const TakeAgainSheet({super.key, required this.view, required this.spot});

  final HistoryView view;
  final NearSpot spot;

  /// Closer than this the user is at the place.
  static const here = 50.0;

  static Future<TakeAgainChoice?> show(
    BuildContext context, {
    required HistoryView view,
    required NearSpot spot,
  }) => showEdgeSheet<TakeAgainChoice>(
    context,
    (_) => TakeAgainSheet(view: view, spot: spot),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final first = spot.first;
    void choose(TakeAgainAction action, [Capsule? capsule]) =>
        Navigator.pop(context, (action: action, capsule: capsule ?? first));
    return HistorySheet(
      title: first.title,
      subtitle: l10n.historyAgainSubtitle(spot.place.label),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            HistorySheetButton(
              label: l10n.historyShowTheWay,
              onTap: () => choose(TakeAgainAction.showWay),
              solid: false,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HistorySheetButton(
                label: l10n.historyTakeYearPhoto,
                onTap: () => choose(TakeAgainAction.takePhoto),
                solid: true,
              ),
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 10.0;
              final side = (box.maxWidth - 40 - gap * 2) / 3;
              return SizedBox(
                height: side,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final capsule in spot.byYear) ...[
                      _YearSquare(
                        capsule: view.shown(capsule),
                        year: NearSpot.at(capsule)!.year,
                        now: view.now,
                        side: side,
                        onTap: () => choose(TakeAgainAction.open, capsule),
                      ),
                      const SizedBox(width: gap),
                    ],
                    _EmptyYear(
                      year: view.now.year,
                      side: side,
                      onTap: () => choose(TakeAgainAction.takePhoto),
                    ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Text(
              spot.metres < here
                  ? l10n.historyAgainHintHere
                  : l10n.historyAgainHint(
                      PlacesPage.distance(spot.metres, l10n),
                    ),
              style: AppTextStyles.body.copyWith(
                fontSize: 13,
                height: 1.4,
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A year's photo of the place with the year on its corner.
class _YearSquare extends StatelessWidget {
  const _YearSquare({
    required this.capsule,
    required this.year,
    required this.now,
    required this.side,
    required this.onTap,
  });

  final Capsule capsule;
  final int year;
  final DateTime now;
  final double side;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: '$year',
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          children: [
            CapsuleSquare(
              capsule: capsule,
              standing: CapsuleStanding.open,
              now: now,
              size: side,
              radius: 14,
            ),
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    '$year',
                    textScaler: TextScaler.noScaling,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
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
}

/// This year's square, still to take: light green with a dashed edge.
class _EmptyYear extends StatelessWidget {
  const _EmptyYear({
    required this.year,
    required this.side,
    required this.onTap,
  });

  final int year;
  final double side;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = AppTextStyles.body.copyWith(
      height: 1.2,
      fontWeight: FontWeight.bold,
      color: palette.accentText,
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          foregroundPainter: _DashedEdge(
            color: AppColors.brandGreen,
            radius: 14,
          ),
          child: Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: palette.selectedCapsule,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('+', style: style.copyWith(fontSize: 20)),
                const SizedBox(height: 2),
                Text('$year', style: style.copyWith(fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedEdge extends CustomPainter {
  _DashedEdge({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          Radius.circular(radius),
        ),
      );
    for (final PathMetric metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 10) {
        canvas.drawPath(metric.extractPath(at, at + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedEdge old) =>
      old.color != color || old.radius != radius;
}
