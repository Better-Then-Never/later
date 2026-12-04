import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// One page of the Passport booklet (Figma page 19, P2 "Light paper"):
/// near-white paper bound on the left (small corners and the binding's
/// shade there, round corners on the right), fine security lines along the
/// top and the bottom, the page's [label] and its [number] punched into the
/// top right corner. The same in light and dark, like a printed booklet.
class PassportPaper extends StatelessWidget {
  const PassportPaper({
    super.key,
    required this.child,
    this.label,
    this.number,
    this.padding = contentPadding,
  });

  final Widget child;
  final String? label;
  final int? number;
  final EdgeInsets padding;

  /// Where the page's content sits: clear of the binding, the label and
  /// the security lines.
  static const contentPadding = EdgeInsets.fromLTRB(26, 46, 18, 24);

  /// The page's corners: bound on the left, free on the right.
  static const radius = BorderRadius.horizontal(
    left: Radius.circular(3),
    right: Radius.circular(12),
  );

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final number = this.number;
    return ClipRRect(
      borderRadius: radius,
      child: ColoredBox(
        color: AppColors.passportPaperLight,
        child: Stack(
          children: [
            const Positioned(
              left: 18,
              right: 18,
              top: 7.2,
              height: 9.6,
              child: CustomPaint(painter: PassportMicroLines()),
            ),
            const Positioned(
              left: 18,
              right: 18,
              bottom: 7.2,
              height: 9.6,
              child: CustomPaint(painter: PassportMicroLines()),
            ),
            // The binding's shade.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 20,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.mediaBlack.withValues(alpha: 0.14),
                      AppColors.mediaBlack.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            if (label != null)
              Positioned(
                left: 26,
                right: 64,
                top: 24,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PassportStyles.label,
                ),
              ),
            if (number != null)
              Positioned(
                right: 18,
                top: 22,
                child: ExcludeSemantics(
                  child: CustomPaint(
                    size: PassportPerforation.sizeOf(number),
                    painter: PassportPerforation(number),
                  ),
                ),
              ),
            Positioned.fill(
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

/// The security print (Figma "Micro-lines"): rows of fine scallops, every
/// other row turned over. Along a page's edge three rows 4 apart with 7 dp
/// scallops; as a band behind a title, taller rows with wider scallops.
class PassportMicroLines extends CustomPainter {
  const PassportMicroLines({
    this.color = AppColors.passportHairline,
    this.rowGap = 4,
    this.scallop = 7,
    this.rise = 1.0667,
  });

  /// The band behind the year: rows 6.6 apart, 10 dp scallops.
  const PassportMicroLines.band({this.color = AppColors.passportHairline})
    : rowGap = 6.6,
      scallop = 10,
      rise = 2;

  /// On a visa: rows 5.2 apart, 11 dp scallops.
  const PassportMicroLines.visa({required this.color})
    : rowGap = 5.2,
      scallop = 11,
      rise = 2;

  final Color color;
  final double rowGap;
  final double scallop;

  /// How far a scallop's control points stand off its row.
  final double rise;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..strokeCap = StrokeCap.round;
    final third = scallop / 3;
    final first = rise * 0.75 + 0.25;
    var up = true;
    for (var y = first; y <= size.height - 0.4; y += rowGap) {
      final path = Path()..moveTo(0, y);
      var bump = up;
      for (var x = 0.0; x < size.width - 0.01; x += scallop) {
        final c = y + (bump ? -rise : rise);
        path.cubicTo(x + third, c, x + 2 * third, c, x + scallop, y);
        bump = !bump;
      }
      canvas
        ..save()
        ..clipRect(Offset.zero & size)
        ..drawPath(path, paint)
        ..restore();
      up = !up;
    }
  }

  @override
  bool shouldRepaint(PassportMicroLines old) =>
      old.color != color ||
      old.rowGap != rowGap ||
      old.scallop != scallop ||
      old.rise != rise;
}

/// A page number punched through the paper, two digits of small holes, as
/// a passport's serial number is.
class PassportPerforation extends CustomPainter {
  const PassportPerforation(this.number);

  final int number;

  static const _pitch = 2.73;
  static const _hole = 1.04;

  /// Holes of each digit, five rows of three.
  static const _digits = [
    '111101101101111',
    '010110010010111',
    '111001111100111',
    '111001111001111',
    '101101111001001',
    '111100111001111',
    '111100111101111',
    '111001001001001',
    '111101111101111',
    '111101111001111',
  ];

  static String _text(int number) => number.toString().padLeft(2, '0');

  static Size sizeOf(int number) {
    final n = _text(number).length;
    return Size(n * 3 * _pitch + (n - 1) * _pitch, 5 * _pitch);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.passportHairline;
    final text = _text(number);
    for (var d = 0; d < text.length; d++) {
      final holes = _digits[text.codeUnitAt(d) - 48];
      final left = d * 4 * _pitch;
      for (var i = 0; i < 15; i++) {
        if (holes[i] != '1') continue;
        canvas.drawCircle(
          Offset(
            left + (i % 3) * _pitch + _pitch / 2,
            (i ~/ 3) * _pitch + _pitch / 2,
          ),
          _hole,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PassportPerforation old) => old.number != number;
}

/// The page's content at its natural height, shrunk to fit a short page
/// (a small phone, a large text size) instead of overflowing.
class PassportFit extends StatelessWidget {
  const PassportFit({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: SizedBox(width: box.maxWidth, child: child),
    ),
  );
}

/// The Passport's print (Figma page 19): Inria for labels, Inria Serif for
/// titles, typed fields in Courier Prime, the machine lines in Space Mono,
/// the signature in Caveat.
abstract final class PassportStyles {
  static const serif = 'InriaSerif';
  static const typed = 'CourierPrime';
  static const machine = 'SpaceMono';
  static const hand = 'Caveat';

  /// The page's title on top ("STAMPS").
  static final label = TextStyle(
    fontFamily: kAppFontFamily,
    fontSize: 8,
    height: 1.2,
    letterSpacing: 2.4,
    fontWeight: FontWeight.bold,
    color: AppColors.passportInk.withValues(alpha: 0.8),
  );

  /// A field's name ("SURNAME").
  static final field = TextStyle(
    fontFamily: kAppFontFamily,
    fontSize: 7.5,
    height: 1.2,
    letterSpacing: 1.05,
    fontWeight: FontWeight.bold,
    color: AppColors.passportInk.withValues(alpha: 0.8),
  );

  /// A field's value, typed ("KUTAS").
  static const value = TextStyle(
    fontFamily: typed,
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.bold,
    color: AppColors.passportPrint,
  );

  /// A typed number ("08").
  static const number = TextStyle(
    fontFamily: typed,
    fontSize: 22,
    height: 1.1,
    fontWeight: FontWeight.bold,
    color: AppColors.passportPrint,
  );

  /// The machine-readable lines.
  static const mrz = TextStyle(
    fontFamily: machine,
    fontSize: 11.4,
    height: 19 / 11.4,
    color: AppColors.passportPrint,
  );

  /// A printed title ("2026", "LATER").
  static const title = TextStyle(
    fontFamily: serif,
    fontWeight: FontWeight.bold,
    color: AppColors.passportPrint,
  );

  /// Handwriting (the signature, notes in the margin).
  static const handwriting = TextStyle(
    fontFamily: hand,
    fontSize: 32,
    height: 1.1,
    fontVariations: [FontVariation('wght', 700)],
    color: AppColors.passportSignature,
  );

  static const quote = TextStyle(
    fontFamily: hand,
    fontSize: 20,
    height: 1.15,
    fontVariations: [FontVariation('wght', 600)],
    color: AppColors.passportPrint,
  );
}

/// A field on a passport page: its small caps name over its typed value.
class PassportField extends StatelessWidget {
  const PassportField({super.key, required this.name, required this.value});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    // 28 from one field's name to the next; the value 9 under its name.
    height: 28,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          top: 0,
          child: Text(
            name.toUpperCase(),
            maxLines: 1,
            style: PassportStyles.field,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 9,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, maxLines: 1, style: PassportStyles.value),
          ),
        ),
      ],
    ),
  );
}

/// A number with its small caps name over it ("CAPSULES / 08").
class PassportNumber extends StatelessWidget {
  const PassportNumber({super.key, required this.value, required this.name});

  final int value;
  final String name;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            name.toUpperCase(),
            maxLines: 1,
            style: PassportStyles.field,
          ),
        ),
        const SizedBox(height: 2),
        Text(value.toString().padLeft(2, '0'), style: PassportStyles.number),
      ],
    ),
  );
}

/// A hairline across the page.
class PassportRule extends StatelessWidget {
  const PassportRule({super.key, this.margin = 10});

  final double margin;

  @override
  Widget build(BuildContext context) => Container(
    height: 0.6,
    margin: EdgeInsets.symmetric(vertical: margin),
    color: AppColors.passportHairline,
  );
}
