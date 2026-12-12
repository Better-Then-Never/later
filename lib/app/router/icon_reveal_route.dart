import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// [page] as another view of the same place, opened from a button: it
/// grows out of the button as a circle and closes back into it (owner,
/// 12 Dec: My places from the pin in the header of My capsules is a view,
/// not a new page; quick, to go back and forth). [origin] is the button's
/// centre in the navigator's own coordinates.
Route<T> iconRevealRoute<T>(Widget page, {required Offset origin}) =>
    PageRouteBuilder<T>(
      // Longer than the circle takes: the page under it stays drawn until
      // the circle, which starts once the new page is built, has grown.
      transitionDuration: AppMotion.entry,
      reverseTransitionDuration: AppMotion.emphasized,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (context, animation, _, child) =>
          MediaQuery.disableAnimationsOf(context)
          ? child
          : _Reveal(route: animation, origin: origin, child: child),
    );

class _Reveal extends StatefulWidget {
  const _Reveal({
    required this.route,
    required this.origin,
    required this.child,
  });

  final Animation<double> route;
  final Offset origin;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  /// The way in runs on its own clock, started the frame after the page
  /// is built: a route's own animation starts on the frame that builds
  /// the page, and a long build eats it.
  late final _in = AnimationController(vsync: this, duration: AppMotion.reveal);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _in.forward();
    });
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_in, widget.route]),
    child: widget.child,
    builder: (context, child) {
      final leaving = widget.route.status == AnimationStatus.reverse;
      final t = leaving
          ? AppMotion.exit.transform(widget.route.value)
          : AppMotion.emphasizedCurve.transform(_in.value);
      // Always the same widget: taking the clip away at the end would
      // build the page again.
      return CustomPaint(
        // The wave: a green ring on the circle's edge, thinning as it
        // goes (owner, 12 Dec: the circle alone was hard to see).
        foregroundPainter: t >= 1 || t <= 0
            ? null
            : _Wave(widget.origin, t, AppColors.brandGreen),
        child: ClipPath(
          clipper: t >= 1 ? null : _Circle(widget.origin, t),
          clipBehavior: t >= 1 ? Clip.none : Clip.antiAlias,
          child: child,
        ),
      );
    },
  );
}

/// The button's centre for [iconRevealRoute], from the button's [context].
Offset revealOrigin(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(context).context.findRenderObject();
  return box.localToGlobal(box.size.center(Offset.zero), ancestor: navigator);
}

/// From [centre] to the farthest corner of [size].
double _reach(Offset centre, Size size) => math.max(
  math.max(centre.distance, (centre - size.topRight(Offset.zero)).distance),
  math.max(
    (centre - size.bottomLeft(Offset.zero)).distance,
    (centre - size.bottomRight(Offset.zero)).distance,
  ),
);

class _Wave extends CustomPainter {
  const _Wave(this.centre, this.t, this.color);

  final Offset centre;
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final radius = _reach(centre, size) * t;
    // A soft wide band under a sharper line, both fading out.
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28 * (1 - t) + 6
        ..color = color.withValues(alpha: 0.28 * (1 - t)),
    );
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * (1 - t) + 1.5
        ..color = color.withValues(alpha: 0.9 * (1 - t * t)),
    );
  }

  @override
  bool shouldRepaint(_Wave old) => old.t != t || old.centre != centre;
}

class _Circle extends CustomClipper<Path> {
  const _Circle(this.centre, this.t);

  final Offset centre;
  final double t;

  @override
  Path getClip(Size size) => Path()
    ..addOval(
      Rect.fromCircle(center: centre, radius: _reach(centre, size) * t),
    );

  @override
  bool shouldReclip(_Circle old) => old.t != t || old.centre != centre;
}

/// The button a view was opened from ([iconRevealRoute]), on that view:
/// [from], the button's picture on the page under it, turns into [to] as
/// the view opens, and back as it closes (owner, 12 Dec: the pin becomes
/// the clock, not one swapped for the other).
class RevealIconMorph extends StatelessWidget {
  const RevealIconMorph({super.key, required this.from, required this.to});

  final Widget from;
  final Widget to;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)?.animation;
    if (route == null || MediaQuery.disableAnimationsOf(context)) return to;
    return AnimatedBuilder(
      animation: route,
      builder: (context, _) {
        final m = const Interval(
          0.05,
          0.6,
          curve: AppMotion.emphasizedCurve,
        ).transform(route.value);
        if (m >= 1) return to;
        return Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: 1 - m,
              child: Transform.rotate(
                angle: -m * math.pi / 2,
                child: Transform.scale(scale: 1 - 0.5 * m, child: from),
              ),
            ),
            Opacity(
              opacity: m,
              child: Transform.rotate(
                angle: (1 - m) * math.pi / 2,
                child: Transform.scale(scale: 0.5 + 0.5 * m, child: to),
              ),
            ),
          ],
        );
      },
    );
  }
}
