import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/world.dart';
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
    this.compact = false,
  });

  final PassportTown town;
  final PassportStampStyle style;
  final String countryName;
  final bool small;

  /// For a stamp shown small ([PassportStamp.compact]).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = town.first;
    return PassportStamp(
      style: style,
      town: town.town,
      date: first != null
          ? PassportData.day(first, l10n.localeName)
          : countryName,
      count: l10n.worldCapsules(town.capsules),
      small: small,
      compact: compact,
    );
  }
}

/// A page of town stamps (Figma 7306:393): up to seven, each pressed by
/// hand at its own place and angle, in its country's outline and ink. A
/// tap lifts a stamp and opens its sheet. [landing] is a town whose stamp
/// is pressed now: its place waits empty, then the stamp drops onto it.
class PassportStampsPage extends StatelessWidget {
  const PassportStampsPage({
    super.key,
    required this.towns,
    required this.world,
    required this.number,
    required this.countryName,
    required this.onTap,
    this.landing,
    this.onLanded,
  });

  final List<PassportTown> towns;
  final WorldSummary world;
  final int number;
  final String Function(String code) countryName;

  /// Opens the town's sheet; done when it closes.
  final Future<void> Function(PassportTown town) onTap;
  final String? landing;

  /// The stamp touches the paper (the thud).
  final VoidCallback? onLanded;

  /// Where each stamp sits on the page: its centre, its lean in degrees,
  /// and whether it is the smaller round size (from the design).
  /// A tapped stamp lifting and straightening.
  static const stampLift = Duration(milliseconds: 220);

  /// A new stamp: the wait (450 ms), the drop (180), the ink spreading
  /// (240).
  static const stampLanding = Duration(milliseconds: 870);

  static const slots = [
    (Offset(71.9, 116.9), 8.0, false),
    (Offset(246.4, 110.8), -7.0, true),
    (Offset(96.7, 243.5), -10.0, false),
    (Offset(237.8, 267.5), 6.0, true),
    (Offset(89.6, 406.4), 5.0, false),
    (Offset(257.5, 383.4), -8.0, false),
    (Offset(161, 516.7), 8.0, false),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PassportPaper(
      label: l10n.stampsPageLabel,
      number: number,
      padding: EdgeInsets.zero,
      child: Stack(
        clipBehavior: Clip.none,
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
      child: _StampSlot(
        key: ValueKey('${town.countryCode}/${town.town}'),
        label: [
          town.town,
          country,
          l10n.worldCapsules(town.capsules),
        ].join('. '),
        lean: lean * math.pi / 180,
        lands: landing == town.town,
        onLanded: onLanded,
        onTap: () => onTap(town),
        outline: style,
        child: PassportTownStamp(
          town: town,
          style: style,
          countryName: country,
          small: small,
        ),
      ),
    );
  }
}

/// One stamp in its place. Tapped, it lifts and straightens while its
/// sheet is open. When it [lands]: its place waits as a dashed outline,
/// then the stamp drops from above (1.4x to 1x), touches (the thud), and
/// its ink spreads; a handwritten "new!" stays beside it.
class _StampSlot extends StatefulWidget {
  const _StampSlot({
    super.key,
    required this.label,
    required this.lean,
    required this.lands,
    required this.onLanded,
    required this.onTap,
    required this.outline,
    required this.child,
  });

  final String label;
  final double lean;
  final bool lands;
  final VoidCallback? onLanded;
  final Future<void> Function() onTap;
  final PassportStampStyle outline;
  final Widget child;

  @override
  State<_StampSlot> createState() => _StampSlotState();
}

class _StampSlotState extends State<_StampSlot> with TickerProviderStateMixin {
  late final AnimationController _lift = AnimationController(
    vsync: this,
    duration: PassportStampsPage.stampLift,
  );

  /// The wait (450 ms), the drop (180 ms), the ink spreading (240 ms).
  AnimationController? _land;
  bool _touched = false;

  static const _total = 870.0;
  static const _dropAt = 450 / _total;
  static const _touchAt = 630 / _total;

  @override
  void initState() {
    super.initState();
    if (widget.lands) {
      final land = _land = AnimationController(
        vsync: this,
        duration: PassportStampsPage.stampLanding,
      )..addListener(_onLand);
      // After the first frame: the page is there to be stamped.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (AppMotion.reduced(context)) {
          land.value = 1;
        } else {
          unawaited(land.forward());
        }
      });
    }
  }

  void _onLand() {
    if (!_touched && (_land?.value ?? 0) >= _touchAt) {
      _touched = true;
      widget.onLanded?.call();
    }
  }

  @override
  void dispose() {
    _lift.dispose();
    _land?.dispose();
    super.dispose();
  }

  Future<void> _tap() async {
    if (!AppMotion.reduced(context)) unawaited(_lift.forward());
    await widget.onTap();
    if (mounted) unawaited(_lift.reverse());
  }

  @override
  Widget build(BuildContext context) {
    final land = _land;
    Widget stamp = AnimatedBuilder(
      animation: _lift,
      child: widget.child,
      builder: (context, child) {
        final t = AppMotion.emphasizedCurve.transform(_lift.value);
        return Transform.rotate(
          angle: widget.lean * (1 - t),
          child: Transform.scale(scale: 1 + 0.12 * t, child: child),
        );
      },
    );
    if (land != null) {
      stamp = AnimatedBuilder(
        animation: land,
        child: stamp,
        builder: (context, child) {
          final v = land.value;
          final drop = Curves.easeIn.transform(
            ((v - _dropAt) / (_touchAt - _dropAt)).clamp(0.0, 1.0),
          );
          final spread = ((v - _touchAt) / (1 - _touchAt)).clamp(0.0, 1.0);
          final blur = v < _touchAt ? 0.0 : 2 * (1 - spread);
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Its place, waiting.
              if (drop < 1)
                Positioned.fill(
                  child: Opacity(
                    opacity: 1 - drop,
                    child: Transform.rotate(
                      angle: widget.lean,
                      child: CustomPaint(
                        painter: _PlacePainter(widget.outline),
                      ),
                    ),
                  ),
                ),
              if (v > _dropAt)
                Opacity(
                  opacity: drop,
                  child: Transform.scale(
                    scale: 1.4 - 0.4 * drop,
                    child: blur > 0.05
                        ? ImageFiltered(
                            imageFilter: ui.ImageFilter.blur(
                              sigmaX: blur,
                              sigmaY: blur,
                            ),
                            child: child,
                          )
                        : child,
                  ),
                ),
              // "new!", written beside it once it is pressed.
              Positioned(
                right: -8,
                bottom: -14,
                child: Opacity(
                  opacity: spread,
                  child: Transform.rotate(
                    angle: -0.1,
                    child: Text(
                      context.l10n.passportNewStamp,
                      style: PassportStyles.handwriting.copyWith(
                        fontSize: 18,
                        color: widget.outline.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: stamp,
      ),
    );
  }
}

/// Where a stamp is about to land: its outline, dashed and faint.
class _PlacePainter extends CustomPainter {
  const _PlacePainter(this.style);

  final PassportStampStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(2);
    final path = Path();
    switch (style.shape) {
      case PassportStampShape.ring:
      case PassportStampShape.doubleRing:
      case PassportStampShape.oval:
      case PassportStampShape.octagon:
        path.addOval(box);
      case PassportStampShape.ticket:
        path.addRRect(RRect.fromRectAndRadius(box, const Radius.circular(20)));
    }
    final paint = Paint()
      ..color = AppColors.passportHairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PlacePainter old) => old.style != style;
}

/// An empty Passport's stamps page (Figma 7294:223): the first stamp's
/// place as a ghost ring with YOUR FIRST STAMP in it, what earns a stamp,
/// and (in your own Passport) Leave a capsule. A friend's says they have
/// none yet.
class PassportEmptyPage extends StatelessWidget {
  const PassportEmptyPage({
    super.key,
    required this.number,
    this.friendName,
    this.onMake,
  });

  final int number;

  /// Whose empty Passport it is, when not yours.
  final String? friendName;
  final VoidCallback? onMake;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onMake = this.onMake;
    final friend = friendName;
    return PassportPaper(
      label: l10n.stampsPageLabel,
      number: number,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            left: 94,
            top: 96,
            width: 140,
            height: 140,
            child: CustomPaint(
              painter: const _GhostStampPainter(),
              child: Center(
                child: SizedBox(
                  width: 96,
                  child: Opacity(
                    opacity: 0.45,
                    child: Text(
                      l10n.passportEmptyTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: kAppFontFamily,
                        fontSize: 12,
                        height: 1.25,
                        letterSpacing: 2.4,
                        fontWeight: FontWeight.bold,
                        color: AppColors.passportInk,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 44,
            right: 44,
            top: 270,
            child: Column(
              children: [
                Text(
                  friend != null
                      ? l10n.passportEmptyFriend(friend)
                      : l10n.passportEmptyBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: kAppFontFamily,
                    fontSize: 17,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.passportPrint,
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    l10n.passportEmptySub,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: kAppFontFamily,
                      fontSize: 14,
                      height: 1.2,
                      color: AppColors.passportInk,
                    ),
                  ),
                ),
                if (onMake != null) ...[
                  const SizedBox(height: 28),
                  Semantics(
                    button: true,
                    label: l10n.passportMakeCapsule,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: onMake,
                      child: Container(
                        width: 180,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.brandGreen,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.mediaBlack.withValues(
                                alpha: 0.15,
                              ),
                              offset: const Offset(0, 3),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.passportMakeCapsule,
                            style: const TextStyle(
                              fontFamily: kAppFontFamily,
                              fontSize: 16,
                              height: 1.2,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The place of the first stamp: a dashed ring (35 %) with a thin ring
/// inside it (25 %).
class _GhostStampPainter extends CustomPainter {
  const _GhostStampPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = Paint()
      ..color = AppColors.passportInk.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final r = size.shortestSide / 2 - 1;
    const dashes = 44;
    const step = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        i * step,
        step * 0.55,
        false,
        outer,
      );
    }
    final inner = Paint()
      ..color = AppColors.passportInk.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dots = 72;
    const dot = 2 * math.pi / dots;
    for (var i = 0; i < dots; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - 10),
        i * dot,
        dot * 0.5,
        false,
        inner,
      );
    }
  }

  @override
  bool shouldRepaint(_GhostStampPainter old) => false;
}
