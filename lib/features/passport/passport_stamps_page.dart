import 'package:flutter/material.dart';

import '../../core/l10n/app_dates.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/world.dart';
import '../../shared/widgets/pill_v2.dart';
import 'passport_data.dart';
import 'passport_paper.dart';
import 'passport_stamp.dart';

/// A town's stamp as the Passport presses it: its country's outline and
/// ink, the town, its first visit (else its country), its capsules now.
class PassportTownStamp extends StatelessWidget {
  const PassportTownStamp({
    super.key,
    required this.town,
    required this.style,
    required this.countryName,
    this.small = false,
  });

  final PassportTown town;
  final PassportStampStyle style;
  final String countryName;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = town.first;
    return PassportStamp(
      style: style,
      town: town.town,
      date: first != null
          ? AppDates.medium(first, l10n.localeName)
          : countryName,
      count: l10n.worldCapsules(town.capsules),
      small: small,
    );
  }
}

/// A page of town stamps (Figma page 19, stamps page): up to seven, each
/// pressed by hand at its own place and angle, in its country's outline
/// and ink; a tap opens the stamp's sheet.
class PassportStampsPage extends StatelessWidget {
  const PassportStampsPage({
    super.key,
    required this.towns,
    required this.world,
    required this.number,
    required this.countryName,
    required this.onTap,
  });

  final List<PassportTown> towns;
  final WorldSummary world;
  final int number;
  final String Function(String code) countryName;
  final void Function(PassportTown town, int index) onTap;

  /// Where each stamp sits on the page: its centre and lean (degrees), and
  /// whether it is the smaller round size (from the design).
  static const slots = [
    (Offset(72, 117), 8.0, false),
    (Offset(246, 111), -7.0, true),
    (Offset(97, 243), -10.0, false),
    (Offset(238, 268), 6.0, true),
    (Offset(90, 406), 5.0, false),
    (Offset(257, 383), -8.0, false),
    (Offset(161, 517), 8.0, false),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PassportPaper(
      label: l10n.stampsPageLabel,
      number: number,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          for (var i = 0; i < towns.length && i < slots.length; i++)
            _slot(context, i),
        ],
      ),
    );
  }

  Widget _slot(BuildContext context, int i) {
    final l10n = context.l10n;
    final town = towns[i];
    final (centre, lean, small) = slots[i];
    final style = PassportData.styleOf(world, town.countryCode);
    final size = PassportStamp.sizeOf(style.shape, small: small);
    final country = countryName(town.countryCode);
    return Positioned(
      left: centre.dx - size.width / 2,
      top: centre.dy - size.height / 2,
      width: size.width,
      height: size.height,
      child: Semantics(
        button: true,
        label: [
          town.town,
          country,
          l10n.worldCapsules(town.capsules),
        ].join('. '),
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(town, i),
          child: Transform.rotate(
            angle: lean * 3.141592653589793 / 180,
            child: PassportTownStamp(
              town: town,
              style: style,
              countryName: country,
              small: small,
            ),
          ),
        ),
      ),
    );
  }
}

/// An empty Passport's stamps page (Figma 7039:1226): a dashed circle with
/// the pin where the first stamp will go, what earns it, and (in your own
/// Passport) Make a capsule.
class PassportEmptyPage extends StatelessWidget {
  const PassportEmptyPage({
    super.key,
    required this.text,
    required this.number,
    this.onMake,
  });

  final String text;
  final int number;
  final VoidCallback? onMake;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onMake = this.onMake;
    return PassportPaper(
      label: l10n.stampsPageLabel,
      number: number,
      child: PassportFit(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 110,
              height: 110,
              child: CustomPaint(painter: _DashedRingPainter()),
            ),
            const SizedBox(height: 28),
            if (onMake != null)
              Text(
                l10n.passportEmptyTitle,
                textAlign: TextAlign.center,
                style: PassportStyles.title.copyWith(fontSize: 18, height: 1.2),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  fontSize: 14,
                  height: 1.35,
                  color: AppColors.passportPrint,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.worldNote,
              textAlign: TextAlign.center,
              style: PassportStyles.field.copyWith(
                letterSpacing: 0,
                fontSize: 10,
              ),
            ),
            if (onMake != null) ...[
              const SizedBox(height: 20),
              PillV2(label: l10n.passportMakeCapsule, onTap: onMake),
            ],
          ],
        ),
      ),
    );
  }
}

/// The place of the first stamp: a dashed ring with the pin inside.
class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    final paint = Paint()
      ..color = AppColors.passportHairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const dashes = 36;
    const step = 2 * 3.141592653589793 / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        i * step,
        step * 0.55,
        false,
        paint,
      );
    }
    // The pin, 24 × 32 in the middle.
    canvas
      ..save()
      ..translate(c.dx - 12, c.dy - 18);
    final pin = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(12, 0)
      ..cubicTo(5.4, 0, 0, 5.4, 0, 12)
      ..cubicTo(0, 21, 12, 32, 12, 32)
      ..cubicTo(12, 32, 24, 21, 24, 12)
      ..cubicTo(24, 5.4, 18.6, 0, 12, 0)
      ..close()
      ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 4.8));
    canvas
      ..drawPath(pin, Paint()..color = AppColors.passportHairline)
      ..restore();
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => false;
}
