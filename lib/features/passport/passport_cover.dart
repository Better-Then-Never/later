import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'passport_feel.dart';
import 'passport_paper.dart';

/// The Passport's cover (Figma 7309:276, E2 + V2): green leather the size
/// of every page, the Later crest and LATER pressed in gold foil,
/// PASSPORT, the holder's name with their countries and towns, the chip
/// mark; a band of light crosses it as the phone tilts ([PassportSheen]).
/// Drawn on the book's 328 x 596 page.
class PassportCover extends StatelessWidget {
  const PassportCover({super.key, required this.holder, required this.totals});

  /// "MIKITA KUTAS".
  final String holder;

  /// "1 COUNTRY · 1 TOWN".
  final String totals;

  static const radius = BorderRadius.horizontal(
    left: Radius.circular(5.2),
    right: Radius.circular(20.8),
  );

  /// The foil: gold, lighter where the light falls (171 degrees).
  static const foil = LinearGradient(
    begin: Alignment(-0.15, -1),
    end: Alignment(0.15, 1),
    colors: [
      AppColors.passportFoilDark,
      AppColors.passportFoilLight,
      AppColors.passportFoil,
    ],
    stops: [0, 0.375, 0.833],
  );

  static const _words = TextStyle(
    fontFamily: kAppFontFamily,
    height: 1.2,
    fontWeight: FontWeight.bold,
    color: AppColors.passportFoil,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget centred(double top, Widget child) =>
        Positioned(left: 16, right: 16, top: top, child: child);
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
              width: 20.8,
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
                padding: const EdgeInsets.all(15.62),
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
            const Positioned(
              left: 98.92,
              top: 112.2,
              width: 130.159,
              height: 137.167,
              child: CustomPaint(
                painter: GlobePainter(AppColors.passportFoil, foil: foil),
              ),
            ),
            centred(
              275,
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: foil.createShader,
                child: Text(
                  l10n.passportCoverBrand,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  // The tracking after the last letter is taken back, so
                  // the word sits in the middle.
                  style: PassportStyles.title.copyWith(
                    fontSize: 41.65,
                    height: 1.2,
                    letterSpacing: 14.16,
                    color: AppColors.passportFoil,
                  ),
                ),
              ),
            ),
            centred(
              337,
              Text(
                l10n.passportCoverTitle.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                style: _words.copyWith(fontSize: 14.3, letterSpacing: 6.59),
              ),
            ),
            centred(
              475,
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  holder.toUpperCase(),
                  maxLines: 1,
                  style: _words.copyWith(fontSize: 14.3, letterSpacing: 4.3),
                ),
              ),
            ),
            centred(
              502,
              Opacity(
                opacity: 0.7,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    totals.toUpperCase(),
                    maxLines: 1,
                    style: _words.copyWith(
                      fontSize: 11.06,
                      letterSpacing: 3.32,
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 144.48,
              top: 536.13,
              width: 39.05,
              height: 26.03,
              child: CustomPaint(painter: _ChipMark()),
            ),
            // The light across the leather and the foil.
            const Positioned.fill(child: _CoverLight()),
          ],
        ),
      ),
    );
  }
}

/// The band of light on the cover (118.8 degrees, white to 12 %): it
/// slides across as the phone tilts.
class _CoverLight extends StatelessWidget {
  const _CoverLight();

  @override
  Widget build(BuildContext context) {
    // 0 at rest in the design's place; the tilt slides it either way.
    final shift = (PassportSheen.of(context) - 0.5) * 1.5;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1 + shift, -0.55),
            end: Alignment(1 + shift, 0.55),
            colors: [
              AppColors.onAccent.withValues(alpha: 0),
              AppColors.onAccent.withValues(alpha: 0.12),
              AppColors.onAccent.withValues(alpha: 0),
              AppColors.onAccent.withValues(alpha: 0),
            ],
            stops: const [0, 0.35, 0.458, 1],
          ),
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

/// The cover's crest (Figma "Foil crest (pin + globe)", 130.16 x 137.17):
/// a globe of meridians and parallels in foil lines, a pin on its
/// shoulder with a hole the colour of the leather.
class GlobePainter extends CustomPainter {
  const GlobePainter(
    this.color, {
    this.hole = AppColors.passportCover,
    this.foil,
  });

  final Color color;
  final Color hole;

  /// The foil's gradient over the whole crest; plain [color] without it.
  final Gradient? foil;

  static const size = Size(130.159, 137.167);

  @override
  void paint(Canvas canvas, Size box) {
    canvas
      ..save()
      ..scale(box.width / size.width, box.height / size.height);
    final shader = foil?.createShader(Offset.zero & size);
    Paint line(double width) => Paint()
      ..color = color
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    const c = Offset(63.7778, 78.5952);
    canvas.drawCircle(c, 53.2349, line(2.86349));
    // The meridian: the design strokes it inside its outline.
    final meridian = Rect.fromCenter(
      center: c,
      width: 54.6667,
      height: 109.333,
    );
    canvas
      ..save()
      ..clipPath(Path()..addOval(meridian))
      ..drawOval(meridian, line(3.90476))
      ..restore();
    final thin = line(1.95238);
    canvas
      ..drawLine(
        const Offset(63.7778, 23.9286),
        const Offset(63.7778, 133.262),
        thin,
      )
      ..drawLine(
        const Offset(11.7143, 78.5952),
        const Offset(115.841, 78.5952),
        thin,
      )
      ..drawLine(
        const Offset(19.5238, 51.2619),
        const Offset(108.032, 51.2619),
        thin,
      )
      ..drawLine(
        const Offset(19.5238, 105.929),
        const Offset(108.032, 105.929),
        thin,
      );
    final pin = Path()
      ..moveTo(106.73, 45.7952)
      ..cubicTo(94.2349, 30.1762, 91.1111, 22.3667, 91.1111, 16.119)
      ..cubicTo(91.1111, 7.37238, 97.9835, 0.5, 106.73, 0.5)
      ..cubicTo(115.477, 0.5, 122.349, 7.37238, 122.349, 16.119)
      ..cubicTo(122.349, 22.3667, 119.225, 30.1762, 106.73, 45.7952)
      ..close();
    canvas
      // The pin stands off the globe: a dark edge round it.
      ..drawPath(
        pin,
        Paint()
          ..color = AppColors.mediaBlack
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawPath(
        pin,
        Paint()
          ..color = color
          ..shader = shader,
      )
      ..drawCircle(const Offset(106.73, 16.119), 5.62286, Paint()..color = hole)
      ..restore();
  }

  @override
  bool shouldRepaint(GlobePainter old) =>
      old.color != color || old.hole != hole || old.foil != foil;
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

/// The e-passport mark (Figma "Chip symbol", 39.05 x 26.03): a frame
/// with a circle in it.
class _ChipMark extends CustomPainter {
  const _ChipMark();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.passportFoil
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.7),
          const Radius.circular(4.5),
        ),
        paint,
      )
      ..drawCircle(size.center(Offset.zero), 5.808, paint);
  }

  @override
  bool shouldRepaint(_ChipMark old) => false;
}
