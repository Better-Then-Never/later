import 'dart:math' as math;

import 'package:flutter/material.dart';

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
      reverseTransitionDuration: AppMotion.standard,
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
  late final _in = AnimationController(
    vsync: this,
    duration: AppMotion.emphasized,
  );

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
      return ClipPath(
        clipper: t >= 1 ? null : _Circle(widget.origin, t),
        clipBehavior: t >= 1 ? Clip.none : Clip.antiAlias,
        child: child,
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

class _Circle extends CustomClipper<Path> {
  const _Circle(this.centre, this.t);

  final Offset centre;
  final double t;

  @override
  Path getClip(Size size) {
    // To the farthest corner.
    final far = math.max(
      math.max(centre.distance, (centre - size.topRight(Offset.zero)).distance),
      math.max(
        (centre - size.bottomLeft(Offset.zero)).distance,
        (centre - size.bottomRight(Offset.zero)).distance,
      ),
    );
    return Path()..addOval(Rect.fromCircle(center: centre, radius: far * t));
  }

  @override
  bool shouldReclip(_Circle old) => old.t != t || old.centre != centre;
}
