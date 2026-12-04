import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// A stamp's outline (Figma page 19): every country has one, with its ink.
enum PassportStampShape { ring, doubleRing, oval, octagon, ticket }

/// How a country stamps: its outline and its ink. One per country in a
/// passport (owner, 3 Dec: Italy is always the red double ring), given in
/// the order the countries were first visited.
class PassportStampStyle {
  const PassportStampStyle(this.shape, this.ink);

  final PassportStampShape shape;
  final Color ink;

  /// The styles in turn: the first country visited gets the first.
  static const all = [
    PassportStampStyle(PassportStampShape.ring, AppColors.stampGreen),
    PassportStampStyle(PassportStampShape.doubleRing, AppColors.stampRed),
    PassportStampStyle(PassportStampShape.oval, AppColors.stampOrange),
    PassportStampStyle(PassportStampShape.octagon, AppColors.passportPrint),
    PassportStampStyle(PassportStampShape.ticket, AppColors.stampBlue),
    PassportStampStyle(PassportStampShape.ring, AppColors.stampPurple),
    PassportStampStyle(PassportStampShape.oval, AppColors.stampBlue),
    PassportStampStyle(PassportStampShape.doubleRing, AppColors.stampGreen),
    PassportStampStyle(PassportStampShape.ticket, AppColors.stampRed),
    PassportStampStyle(PassportStampShape.octagon, AppColors.stampOrange),
  ];

  /// The style of the [index]th country visited.
  static PassportStampStyle at(int index) => all[index % all.length];

  @override
  bool operator ==(Object other) =>
      other is PassportStampStyle && other.shape == shape && other.ink == ink;

  @override
  int get hashCode => Object.hash(shape, ink);
}

/// A town's stamp pressed in ink: [town] along the top (round ones) or on
/// top, [date] in the middle, [count] along the bottom; drawn at its own
/// size ([sizeOf]) — scale it with the page.
class PassportStamp extends StatelessWidget {
  const PassportStamp({
    super.key,
    required this.style,
    required this.town,
    required this.date,
    required this.count,
    this.small = false,
    this.compact = false,
  });

  final PassportStampStyle style;
  final String town;
  final String date;
  final String count;

  /// The smaller of the round sizes (stamps next to a bigger one).
  final bool small;

  /// Shown much smaller than drawn (a list, You and a friend): heavier
  /// lines and bigger words, no capsule count.
  final bool compact;

  /// Ink is never quite solid.
  static const opacity = 0.86;

  static Size sizeOf(PassportStampShape shape, {bool small = false}) =>
      switch (shape) {
        PassportStampShape.ring ||
        PassportStampShape.doubleRing => Size.square(small ? 112 : 122),
        PassportStampShape.oval => const Size(160, 95),
        PassportStampShape.octagon => const Size.square(116),
        PassportStampShape.ticket => const Size(151, 81),
      };

  @override
  Widget build(BuildContext context) {
    final size = sizeOf(style.shape, small: small);
    return MediaQuery.withNoTextScaling(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          size: size,
          painter: _StampPainter(
            style: style,
            town: town.toUpperCase(),
            date: date.toUpperCase(),
            count: compact ? '' : count.toUpperCase(),
            compact: compact,
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  _StampPainter({
    required this.style,
    required this.town,
    required this.date,
    required this.count,
    required this.compact,
  });

  final PassportStampStyle style;
  final String town;
  final String date;
  final String count;
  final bool compact;

  TextStyle _text(double size, {double spacing = 0}) => TextStyle(
    fontFamily: kAppFontFamily,
    fontSize: size,
    height: 1.1,
    letterSpacing: spacing,
    fontWeight: FontWeight.bold,
    color: style.ink,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final ink = style.ink;
    final thick = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 5 : 3;
    final thin = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.8 : 1;
    final box = Offset.zero & size;
    final s = size.width / 122;
    switch (style.shape) {
      case PassportStampShape.ring:
      case PassportStampShape.doubleRing:
        final c = box.center;
        final r = size.width / 2;
        canvas
          ..drawCircle(c, r - thick.strokeWidth / 2, thick)
          ..drawCircle(c, r - (compact ? 12 : 7.5), thin);
        if (style.shape == PassportStampShape.doubleRing) {
          canvas.drawCircle(c, r - (compact ? 19 : 11.5), thin);
        }
        // The town along the top, the count along the bottom.
        final textR =
            r -
            (style.shape == PassportStampShape.doubleRing ? 22 : 18) -
            (compact ? 9 : 0);
        _arc(
          canvas,
          town,
          c,
          textR,
          _text((compact ? 15 : 12.4) * s, spacing: compact ? 1 : 1.9),
          top: true,
        );
        _arc(canvas, count, c, textR, _text(8.8 * s, spacing: 0.9), top: false);
        _centred(
          canvas,
          date,
          c,
          size.width * (compact ? 0.62 : 0.8),
          _text((compact ? 15 : 13.4) * s),
        );
      case PassportStampShape.oval:
        canvas
          ..drawOval(box.deflate(1.5), thick)
          ..drawOval(box.deflate(6.5), thin);
        _lines(canvas, size, [
          (town, _text(15, spacing: 0.6)),
          (date, _text(9.3, spacing: 0.74)),
          (count, _text(9.3, spacing: 0.74)),
        ], width: 124);
      case PassportStampShape.octagon:
        canvas
          ..drawPath(_octagon(box.deflate(1.5)), thick)
          ..drawPath(_octagon(box.deflate(8.5)), thin);
        _lines(canvas, size, [
          (town, _text(13.9, spacing: 0.56)),
          (date, _text(8.7, spacing: 0.52)),
          (count, _text(8.7, spacing: 0.52)),
        ], width: 86);
      case PassportStampShape.ticket:
        canvas.drawRRect(
          RRect.fromRectAndRadius(box.deflate(1.5), const Radius.circular(20)),
          thick,
        );
        _dashed(
          canvas,
          RRect.fromRectAndRadius(box.deflate(5.5), const Radius.circular(17)),
          thin,
        );
        _lines(canvas, size, [
          (town, _text(16.2, spacing: 0.65)),
          (date, _text(9.3, spacing: 0.74)),
          (count, _text(9.3, spacing: 0.74)),
        ], width: 130);
    }
  }

  /// An octagon in [box], flat on top.
  Path _octagon(Rect box) {
    final c = box.center;
    final r = box.width / 2 / math.cos(math.pi / 8);
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = math.pi / 8 + i * math.pi / 4;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  void _dashed(Canvas canvas, RRect shape, Paint paint) {
    final path = Path()..addRRect(shape);
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 6) {
        canvas.drawPath(metric.extractPath(d, d + 3.5), paint);
      }
    }
  }

  /// Lines one under the other, the block centred, each shrunk to [width].
  void _lines(
    Canvas canvas,
    Size size,
    List<(String, TextStyle)> lines, {
    required double width,
  }) {
    final painters = [
      for (final (text, style) in lines)
        if (text.isNotEmpty)
          TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout(),
    ];
    const gap = 2.0;
    final heights = [
      for (final p in painters) p.height * math.min(1, width / p.width),
    ];
    final total =
        heights.fold(0.0, (a, b) => a + b) + gap * (painters.length - 1);
    var y = (size.height - total) / 2;
    for (var i = 0; i < painters.length; i++) {
      final p = painters[i];
      final scale = math.min(1.0, width / p.width);
      canvas
        ..save()
        ..translate(size.width / 2, y)
        ..scale(scale);
      p.paint(canvas, Offset(-p.width / 2, 0));
      canvas.restore();
      y += heights[i] + gap;
    }
  }

  void _centred(
    Canvas canvas,
    String text,
    Offset c,
    double width,
    TextStyle style,
  ) {
    final p = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final scale = math.min(1.0, width / p.width);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..scale(scale);
    p.paint(canvas, Offset(-p.width / 2, -p.height / 2));
    canvas.restore();
  }

  /// [text] around [c] at [radius]: over the top reading left to right, or
  /// under the bottom reading left to right too. Squeezed into a half
  /// circle at most.
  void _arc(
    Canvas canvas,
    String text,
    Offset c,
    double radius,
    TextStyle style, {
    required bool top,
  }) {
    if (text.isEmpty) return;
    final glyphs = [
      for (final ch in text.characters)
        TextPainter(
          text: TextSpan(text: ch, style: style),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    final widths = [for (final g in glyphs) g.width];
    final total = widths.fold(0.0, (a, b) => a + b);
    // The arc the words take, at most 150°.
    final span = math.min(total / radius, math.pi * 5 / 6);
    final squeeze = span / (total / radius);
    var angle = top ? -math.pi / 2 - span / 2 : math.pi / 2 + span / 2;
    for (var i = 0; i < glyphs.length; i++) {
      final step = widths[i] / radius * squeeze;
      final mid = top ? angle + step / 2 : angle - step / 2;
      final at = c + Offset(math.cos(mid), math.sin(mid)) * radius;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(top ? mid + math.pi / 2 : mid - math.pi / 2)
        ..scale(squeeze, 1);
      final g = glyphs[i];
      g.paint(
        canvas,
        Offset(-g.width / 2, top ? -g.height / 2 : -g.height / 2),
      );
      canvas.restore();
      angle = top ? angle + step : angle - step;
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.compact != compact ||
      old.style != style ||
      old.town != town ||
      old.date != date ||
      old.count != count;
}

/// A country's small mark (Figma "Country mark"): its stamp's outline in
/// its ink, beside its name in a list.
class PassportCountryMark extends StatelessWidget {
  const PassportCountryMark({super.key, required this.style, this.size = 16});

  final PassportStampStyle style;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Opacity(
      opacity: PassportStamp.opacity,
      child: CustomPaint(size: Size.square(size), painter: _MarkPainter(style)),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.style);

  final PassportStampStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on 16 x 16.
    canvas.scale(size.width / 16);
    final line = Paint()
      ..color = style.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    const c = Offset(8, 8);
    switch (style.shape) {
      case PassportStampShape.ring:
        canvas.drawCircle(c, 7, line);
      case PassportStampShape.doubleRing:
        canvas
          ..drawCircle(c, 7, line)
          ..drawCircle(c, 4.5, line..strokeWidth = 1);
      case PassportStampShape.oval:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 14, height: 8.24),
          line,
        );
      case PassportStampShape.octagon:
        final path = Path();
        for (var i = 0; i < 8; i++) {
          final a = -math.pi / 2 + i * math.pi / 4;
          final p = c + Offset(math.cos(a), math.sin(a)) * 7;
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        canvas.drawPath(path..close(), line);
      case PassportStampShape.ticket:
        final path = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(1, 4.2, 14, 7.6),
              const Radius.circular(4),
            ),
          );
        for (final metric in path.computeMetrics()) {
          for (var d = 0.0; d < metric.length; d += 4.4) {
            canvas.drawPath(metric.extractPath(d, d + 2.6), line);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.style != style;
}
