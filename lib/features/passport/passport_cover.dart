import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'passport_paper.dart';

/// The Passport's cover (Figma page 19, E2 + V2): green leather the size of
/// every page, the Later crest and LATER pressed in gold foil, PASSPORT,
/// the holder's name and their countries and towns, the chip mark. [sheen]
/// (0..1) moves the light across it as the phone tilts or a page turns.
/// Drawn on the book's 328 × 596 page.
class PassportCover extends StatelessWidget {
  const PassportCover({
    super.key,
    required this.holder,
    required this.totals,
    this.sheen = 0.5,
  });

  /// "MIKITA KUTAS".
  final String holder;

  /// "1 COUNTRY · 1 TOWN".
  final String totals;
  final double sheen;

  static const radius = BorderRadius.horizontal(
    left: Radius.circular(5),
    right: Radius.circular(20),
  );

  static const _foil = LinearGradient(
    begin: Alignment(-0.3, -1),
    end: Alignment(0.3, 1),
    colors: [
      AppColors.passportFoilDark,
      AppColors.passportFoilLight,
      AppColors.passportFoil,
    ],
    stops: [0, 0.375, 0.83],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget foil(Widget child) => ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: _foil.createShader,
      child: child,
    );
    return ClipRRect(
      borderRadius: radius,
      child: ColoredBox(
        color: AppColors.passportCover,
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _Leather())),
            // The spine.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 21,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.mediaBlack.withValues(alpha: 0.3),
                      AppColors.mediaBlack.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            // The blind-pressed line round the edge.
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(15.6),
                child: Opacity(
                  opacity: 0.35,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.passportFoil),
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 99,
              top: 76,
              width: 130,
              height: 137,
              child: foil(
                const CustomPaint(
                  painter: GlobePainter(AppColors.passportFoil),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 238,
              child: foil(
                Text(
                  l10n.passportCoverBrand,
                  textAlign: TextAlign.center,
                  style: PassportStyles.title.copyWith(
                    fontSize: 41.6,
                    height: 1.2,
                    letterSpacing: 14,
                    color: AppColors.passportFoil,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 302,
              child: Text(
                l10n.passportCoverTitle.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: kAppFontFamily,
                  fontSize: 14.3,
                  height: 1.2,
                  letterSpacing: 6.6,
                  fontWeight: FontWeight.bold,
                  color: AppColors.passportFoil,
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 440,
              child: Column(
                children: [
                  Text(
                    holder.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: kAppFontFamily,
                      fontSize: 13,
                      height: 1.2,
                      letterSpacing: 3.9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.passportFoil,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    totals.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kAppFontFamily,
                      fontSize: 9,
                      height: 1.2,
                      letterSpacing: 2.7,
                      fontWeight: FontWeight.bold,
                      color: AppColors.passportFoil.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              left: 144.5,
              top: 536,
              width: 39,
              height: 26,
              child: CustomPaint(painter: _ChipMark()),
            ),
            // The light across the leather and the foil.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1 + sheen, -1),
                      end: Alignment(1 + sheen, 1),
                      colors: [
                        AppColors.onAccent.withValues(alpha: 0),
                        AppColors.onAccent.withValues(alpha: 0.12),
                        AppColors.onAccent.withValues(alpha: 0),
                      ],
                      stops: const [0.2, 0.35, 0.5],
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

/// The inside of the cover, seen while it turns over: lined with paper.
class PassportCoverInside extends StatelessWidget {
  const PassportCoverInside({super.key});

  @override
  Widget build(BuildContext context) => const ClipRRect(
    borderRadius: PassportCover.radius,
    child: ColoredBox(color: AppColors.passportEdge),
  );
}

/// The cover's crest: a globe of meridians and parallels in foil lines, a
/// pin on its shoulder.
class GlobePainter extends CustomPainter {
  const GlobePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final r = s * 0.40;
    final c = Offset(size.width / 2 - s * 0.04, size.height / 2 + s * 0.06);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.022;
    canvas.drawCircle(c, r, line);
    // Meridians: ellipses narrowing to the middle line.
    for (final f in [0.38, 0.75]) {
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 2 * r * f, height: 2 * r),
        line,
      );
    }
    canvas.drawLine(c.translate(0, -r), c.translate(0, r), line);
    // Parallels: chords of the circle.
    for (final y in [-0.5, 0.0, 0.5]) {
      final dy = r * y;
      final half = math.sqrt(r * r - dy * dy);
      canvas.drawLine(c.translate(-half, dy), c.translate(half, dy), line);
    }
    // The pin on the globe's shoulder, its point on the sphere.
    final tip = c + Offset(math.cos(-0.9), math.sin(-0.9)) * r;
    final pr = s * 0.11;
    final head = tip.translate(0, -pr * 2.1);
    final pin = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        head.dx - pr * 1.2,
        head.dy + pr * 0.9,
        head.dx - pr,
        head.dy,
      )
      ..arcTo(
        Rect.fromCircle(center: head, radius: pr),
        math.pi,
        math.pi,
        false,
      )
      ..quadraticBezierTo(
        head.dx + pr * 1.2,
        head.dy + pr * 0.9,
        tip.dx,
        tip.dy,
      )
      ..close()
      ..addOval(Rect.fromCircle(center: head, radius: pr * 0.4))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(pin, Paint()..color = color);
  }

  @override
  bool shouldRepaint(GlobePainter old) => old.color != color;
}

/// The leather's grain: fine specks, light and dark, always the same.
class _Leather extends CustomPainter {
  const _Leather();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    final light = Paint()..color = AppColors.onAccent.withValues(alpha: 0.035);
    final dark = Paint()..color = AppColors.mediaBlack.withValues(alpha: 0.06);
    final specks = (size.width * size.height / 60).round();
    for (var i = 0; i < specks; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        0.4 + random.nextDouble() * 0.6,
        i.isEven ? light : dark,
      );
    }
  }

  @override
  bool shouldRepaint(_Leather old) => false;
}

/// The e-passport mark: a frame with a circle in it.
class _ChipMark extends CustomPainter {
  const _ChipMark();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.passportFoil
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.8),
          const Radius.circular(5),
        ),
        paint,
      )
      ..drawCircle(size.center(Offset.zero), size.height * 0.22, paint);
  }

  @override
  bool shouldRepaint(_ChipMark old) => false;
}
