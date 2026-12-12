import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';

/// The camera opening out of the button that was pressed (owner's choice,
/// 12 Dec): the page grows as a circle from [origin], the button's place on
/// screen, and the shutter travels from there to its own place
/// ([ShutterFlight]). Closing runs it backwards. Only a clip and transforms,
/// never opacity on the whole page. Reduced motion: the page is simply there.
class CameraOpenRoute<T> extends PageRoute<T> {
  CameraOpenRoute({required this.builder, required this.origin});

  final WidgetBuilder builder;

  /// The pressed button, in screen coordinates.
  final Rect origin;

  /// The route's animation as the page's parts should follow it.
  Animation<double> get eased => _eased ??= CurvedAnimation(
    parent: animation!,
    curve: AppMotion.emphasizedCurve,
    reverseCurve: AppMotion.standardCurve,
  );
  CurvedAnimation? _eased;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => AppMotion.slow;

  @override
  bool get opaque => true;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;
    // Black under the page: the screen behind must not show through it.
    return ClipPath(
      clipper: _CircleFrom(origin, eased),
      child: ColoredBox(color: AppColors.mediaBlack, child: child),
    );
  }

  @override
  void dispose() {
    _eased?.dispose();
    super.dispose();
  }
}

/// A circle around the button that grows until it holds the whole page.
class _CircleFrom extends CustomClipper<Path> {
  _CircleFrom(this.origin, this.animation) : super(reclip: animation);

  final Rect origin;
  final Animation<double> animation;

  @override
  Path getClip(Size size) {
    final t = animation.value;
    if (t >= 1) return Path()..addRect(Offset.zero & size);
    final centre = origin.center;
    final far = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - centre).distance).reduce(math.max);
    return Path()..addOval(
      Rect.fromCircle(
        center: centre,
        radius: lerpDouble(origin.longestSide * 0.56, far, t)!,
      ),
    );
  }

  @override
  bool shouldReclip(_CircleFrom old) =>
      old.origin != origin || old.animation != animation;
}

/// The camera's shutter while the page opens from a button with the same
/// picture: drawn at the button's place and size first, at its own at the
/// end. Outside a [CameraOpenRoute] it is just its child.
class ShutterFlight extends SingleChildRenderObjectWidget {
  const ShutterFlight({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderShutterFlight().._route = _routeOf(context);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderShutterFlight).route = _routeOf(context);

  static CameraOpenRoute<dynamic>? _routeOf(BuildContext context) =>
      switch (ModalRoute.of(context)) {
        final CameraOpenRoute<dynamic> route when !AppMotion.reduced(context) =>
          route,
        _ => null,
      };
}

class _RenderShutterFlight extends RenderProxyBox {
  CameraOpenRoute<dynamic>? _route;
  set route(CameraOpenRoute<dynamic>? value) {
    if (value == _route) return;
    if (attached) _route?.eased.removeListener(markNeedsPaint);
    _route = value;
    if (attached) _route?.eased.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _route?.eased.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _route?.eased.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final route = _route;
    final t = route?.eased.value ?? 1;
    if (route == null || t >= 1 || child == null || size.isEmpty) {
      super.paint(context, offset);
      return;
    }
    // Where this box is on screen, and where the button was.
    final own = localToGlobal(size.center(Offset.zero));
    final from = route.origin;
    final shift = Offset.lerp(from.center - own, Offset.zero, t)!;
    final scale = lerpDouble(from.height / size.height, 1, t)!;
    final centre = size.center(Offset.zero);
    final transform = Matrix4.identity()
      ..translateByDouble(centre.dx + shift.dx, centre.dy + shift.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-centre.dx, -centre.dy, 0, 1);
    context.pushTransform(needsCompositing, offset, transform, super.paint);
  }
}

/// One of the camera's controls taking its place as the page opens: it
/// comes up a little and in, each [order] a moment after the one before.
/// Small parts only, so the fade is cheap.
class CameraArrive extends StatelessWidget {
  const CameraArrive({super.key, required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final animation = route?.animation;
    if (animation == null || AppMotion.reduced(context)) return child;
    final start = (0.3 + order * 0.1).clamp(0.0, 0.7);
    final arriving = CurvedAnimation(
      parent: animation,
      curve: Interval(start, 1, curve: AppMotion.enter),
      // Leaving, they are gone before the page has shrunk far.
      reverseCurve: const Interval(0.6, 1, curve: AppMotion.exit),
    );
    return FadeTransition(
      opacity: arriving,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(arriving),
        child: child,
      ),
    );
  }
}
