import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../notifications/notification_texts.dart';
import '../creation/creation_draft.dart';

/// The camera's zoom in numbers (camera rework, Figma page 26): the steps
/// offered, what a drag along the ruler means and how a zoom is written.
abstract final class CameraZoom {
  /// Beyond this the picture is mostly noise.
  static const most = 10.0;

  /// The ruler's width of one doubling (1× to 2×).
  static const doubling = 96.0;

  /// The steps to tap: the widest the camera has when it is wider than 1×
  /// (the wide lens), then 1, 2 and 5 as far as the camera goes.
  static List<double> stops(double min, double max) => [
    if (min < 0.95) min,
    for (final stop in const [1.0, 2.0, 5.0])
      if (stop >= min - 0.01 && stop <= max + 0.01) stop,
  ];

  /// The zoom after dragging the ruler [dx] from [from]: to the left zooms
  /// in, evenly per doubling.
  static double dragged(double from, double dx, double min, double max) =>
      (from * math.pow(2, -dx / doubling)).clamp(min, max).toDouble();

  /// ".5", "1", "2.4".
  static String label(double zoom) {
    final tenths = (zoom * 10).round();
    if (tenths < 10) return '.$tenths';
    return tenths % 10 == 0 ? '${tenths ~/ 10}' : '${tenths / 10}';
  }
}

/// The zoom over the bottom of the picture: the steps as numbers (a tap
/// jumps to one), opening into a ruler while it is dragged or the picture is
/// pinched. Repaints alone: the zoom is listened to here, not by the page.
class CameraZoomControl extends StatefulWidget {
  const CameraZoomControl({
    super.key,
    required this.zoom,
    required this.pinching,
    required this.min,
    required this.max,
    required this.semanticLabel,
    required this.onZoom,
    required this.onJump,
  });

  final ValueListenable<double> zoom;

  /// The picture is being pinched: the ruler shows.
  final ValueListenable<bool> pinching;
  final double min;
  final double max;
  final String Function(String zoom) semanticLabel;

  /// While the ruler is dragged.
  final ValueChanged<double> onZoom;

  /// A tap on a step.
  final ValueChanged<double> onJump;

  @override
  State<CameraZoomControl> createState() => _CameraZoomControlState();
}

class _CameraZoomControlState extends State<CameraZoomControl> {
  bool _dragging = false;
  double _from = 1;
  double _dx = 0;
  Timer? _fold;

  @override
  void dispose() {
    _fold?.cancel();
    super.dispose();
  }

  void _start(DragStartDetails _) {
    _fold?.cancel();
    _from = widget.zoom.value;
    _dx = 0;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _dragging = true);
  }

  void _update(DragUpdateDetails details) {
    _dx += details.delta.dx;
    widget.onZoom(CameraZoom.dragged(_from, _dx, widget.min, widget.max));
  }

  void _end([DragEndDetails? _]) {
    _fold?.cancel();
    _fold = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _dragging = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stops = CameraZoom.stops(widget.min, widget.max);
    return GestureDetector(
      // Beside the numbers the picture under it still takes taps and pinches.
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _start,
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: _end,
      child: ListenableBuilder(
        listenable: Listenable.merge([widget.zoom, widget.pinching]),
        builder: (context, _) {
          final zoom = widget.zoom.value;
          final open = _dragging || widget.pinching.value;
          return AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.fast),
            child: open
                ? _Ruler(
                    key: const ValueKey('ruler'),
                    zoom: zoom,
                    min: widget.min,
                    max: widget.max,
                    marks: [...stops, if (widget.max > 5.5) widget.max],
                  )
                : _Stops(
                    key: const ValueKey('stops'),
                    stops: stops,
                    zoom: zoom,
                    label: widget.semanticLabel,
                    onSelected: widget.onJump,
                  ),
          );
        },
      ),
    );
  }
}

class _Stops extends StatelessWidget {
  const _Stops({
    super.key,
    required this.stops,
    required this.zoom,
    required this.label,
    required this.onSelected,
  });

  final List<double> stops;
  final double zoom;
  final String Function(String zoom) label;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) {
    final nearest = stops.reduce(
      (a, b) => (a - zoom).abs() <= (b - zoom).abs() ? a : b,
    );
    return SizedBox(
      height: 92,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final stop in stops)
              Semantics(
                button: true,
                selected: stop == nearest,
                label: label(CameraZoom.label(stop)),
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(stop),
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: Text(
                        stop == nearest
                            ? '${CameraZoom.label(zoom)}×'
                            : CameraZoom.label(stop),
                        style: TextStyle(
                          fontFamily: kAppFontFamily,
                          fontSize: stop == nearest ? 17 : 15,
                          fontWeight: FontWeight.bold,
                          color: stop == nearest
                              ? AppColors.placeYellow
                              : AppColors.onMedia,
                          shadows: const [
                            Shadow(color: AppColors.mediaScrim, blurRadius: 6),
                          ],
                        ),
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

class _Ruler extends StatelessWidget {
  const _Ruler({
    super.key,
    required this.zoom,
    required this.min,
    required this.max,
    required this.marks,
  });

  final double zoom;
  final double min;
  final double max;
  final List<double> marks;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 92,
    width: double.infinity,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${CameraZoom.label(zoom)}×',
          style: const TextStyle(
            fontFamily: kAppFontFamily,
            fontSize: 26,
            height: 1.1,
            fontWeight: FontWeight.bold,
            color: AppColors.placeYellow,
            shadows: [Shadow(color: AppColors.mediaScrim, blurRadius: 8)],
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 58,
          width: double.infinity,
          child: CustomPaint(
            painter: _RulerPainter(
              zoom: zoom,
              min: min,
              max: max,
              marks: marks,
            ),
          ),
        ),
      ],
    ),
  );
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.zoom,
    required this.min,
    required this.max,
    required this.marks,
  });

  final double zoom;
  final double min;
  final double max;
  final List<double> marks;

  static double _log2(double v) => math.log(v) / math.ln2;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.width / 2;
    final at = _log2(zoom);
    double x(double value) =>
        centre + (_log2(value) - at) * CameraZoom.doubling;
    // Fades towards the edges.
    double fade(double dx) =>
        (1 - ((dx - centre).abs() / centre)).clamp(0.0, 1.0);
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.mediaScrim);
    final first = (_log2(min) * 8).ceil();
    final last = (_log2(max) * 8).floor();
    for (var k = first; k <= last; k++) {
      final dx = centre + (k / 8 - at) * CameraZoom.doubling;
      if (dx < 0 || dx > size.width) continue;
      canvas.drawLine(
        Offset(dx, 16),
        Offset(dx, 28),
        Paint()
          ..color = AppColors.onMedia.withValues(alpha: 0.55 * fade(dx))
          ..strokeWidth = 1.5,
      );
    }
    for (final mark in marks) {
      final dx = x(mark);
      if (dx < 0 || dx > size.width) continue;
      final alpha = fade(dx).clamp(0.25, 1.0);
      canvas.drawLine(
        Offset(dx, 8),
        Offset(dx, 30),
        Paint()
          ..color = AppColors.onMedia.withValues(alpha: alpha)
          ..strokeWidth = 2,
      );
      final text = TextPainter(
        text: TextSpan(
          text: CameraZoom.label(mark),
          style: TextStyle(
            fontFamily: kAppFontFamily,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.onMedia.withValues(alpha: alpha),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(dx - text.width / 2, 36));
    }
    canvas.drawLine(
      Offset(centre, 3),
      Offset(centre, 34),
      Paint()
        ..color = AppColors.placeYellow
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.zoom != zoom || old.min != min || old.max != max;
}

/// Lines of thirds over the picture.
class CameraGridLines extends StatelessWidget {
  const CameraGridLines({super.key});

  @override
  Widget build(BuildContext context) =>
      const IgnorePointer(child: CustomPaint(painter: _GridPainter()));
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.onMedia.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (final t in const [1 / 3, 2 / 3]) {
      canvas
        ..drawLine(
          Offset(size.width * t, 0),
          Offset(size.width * t, size.height),
          line,
        )
        ..drawLine(
          Offset(0, size.height * t),
          Offset(size.width, size.height * t),
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

/// A round 44 dp button of the camera's top bar: its sign (or [text]) white,
/// yellow on a faint disc when [on].
class CameraTopButton extends StatelessWidget {
  const CameraTopButton({
    super.key,
    required this.label,
    required this.on,
    required this.onTap,
    this.text,
    this.sign,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;
  final String? text;
  final CameraSign? sign;

  @override
  Widget build(BuildContext context) {
    final color = on ? AppColors.placeYellow : AppColors.onMedia;
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on
                ? AppColors.onMedia.withValues(alpha: 0.16)
                : AppColors.onMedia.withValues(alpha: 0),
          ),
          child: text != null
              ? Text(
                  text!,
                  style: TextStyle(
                    fontFamily: kAppFontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                )
              : CustomPaint(
                  size: const Size.square(24),
                  painter: _SignPainter(sign!, color),
                ),
        ),
      ),
    );
  }
}

/// The signs drawn for [CameraTopButton].
enum CameraSign { grid, timer }

class _SignPainter extends CustomPainter {
  const _SignPainter(this.sign, this.color);

  final CameraSign sign;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final s = size.width;
    switch (sign) {
      case CameraSign.grid:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(2, 2, s - 4, s - 4),
            const Radius.circular(3),
          ),
          pen,
        );
        for (final t in const [1 / 3, 2 / 3]) {
          final p = 2 + (s - 4) * t;
          canvas
            ..drawLine(Offset(p, 2), Offset(p, s - 2), pen)
            ..drawLine(Offset(2, p), Offset(s - 2, p), pen);
        }
      case CameraSign.timer:
        final centre = Offset(s / 2, s / 2 + 2);
        canvas
          ..drawCircle(centre, s / 2 - 4, pen)
          ..drawLine(centre, centre + Offset(0, -(s / 2 - 8)), pen)
          ..drawLine(Offset(s / 2 - 3, 2), Offset(s / 2 + 3, 2), pen);
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.sign != sign || old.color != color;
}

/// The unfinished capsule beside the shutter: its photo with a yellow dot.
/// There is only ever one; a tap opens [CameraDraftCard].
class CameraDraftThumb extends StatelessWidget {
  const CameraDraftThumb({super.key, required this.draft, required this.onTap});

  final CreationDraft draft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.capsulesDraftTitle,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox.square(
        dimension: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.onMedia, width: 2.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.file(
                File(draft.imagePath),
                fit: BoxFit.cover,
                cacheWidth: 160,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned(
              top: 1,
              right: 1,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.placeYellow,
                  border: Border.all(color: AppColors.mediaBlack, width: 2.5),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The unfinished capsule, opened from its photo by the shutter: the photo,
/// its title, when it was left and when it opens; continue it or delete it.
class CameraDraftCard extends StatelessWidget {
  const CameraDraftCard({
    super.key,
    required this.draft,
    required this.now,
    required this.onContinue,
    required this.onDelete,
  });

  final CreationDraft draft;
  final DateTime now;
  final VoidCallback onContinue;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final title = draft.title.trim();
    final left = draft.savedAt ?? draft.capturedAt;
    final line = [
      if (left != null) NotificationTexts.time(left, now, l10n: l10n),
      if (draft.openAt case final at?)
        l10n.capsulesDraftOpens(AppDates.medium(at, l10n.localeName)),
    ].join(' · ');
    Widget button(
      String text, {
      required Color fill,
      required Color color,
      required VoidCallback onTap,
      String? label,
    }) => Semantics(
      button: true,
      label: label ?? text,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontFamily: kAppFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: AppColors.mediaScrim,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2,
                  child: Image.file(
                    File(draft.imagePath),
                    fit: BoxFit.cover,
                    cacheWidth: 900,
                    errorBuilder: (_, _, _) => ColoredBox(color: palette.pill),
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mediaScrim,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text(
                      l10n.capsulesDraftBadge,
                      style: const TextStyle(
                        fontFamily: kAppFontFamily,
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onMedia,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? l10n.capsulesDraftTitle : title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kAppFontFamily,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                if (line.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    line,
                    style: TextStyle(
                      fontFamily: kAppFontFamily,
                      fontSize: 14,
                      height: 1.25,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: button(
                  l10n.capsulesDraftContinue,
                  fill: AppColors.brandGreen,
                  color: AppColors.onAccent,
                  onTap: onContinue,
                ),
              ),
              const SizedBox(width: 8),
              button(
                l10n.commonDelete,
                fill: palette.pill,
                color: AppColors.danger,
                onTap: onDelete,
                label: l10n.capsulesDraftDiscard,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
