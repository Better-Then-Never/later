import 'dart:math' as math;
import 'dart:ui' show Gradient;

import 'package:flutter/rendering.dart' hide Gradient;

import '../../../core/theme/app_colors.dart';
import '../engine/snow_drift.dart';
import 'snow_pictures.dart';

/// The drift over the top edge of its bar: one soft white mass with a wavy
/// top, in the shade towards the bar, and a faint grain.
///
/// Repaints only when the drift changes. Its soft edge is a few wide, nearly
/// see-through lines under the snow: a real blur would be worked out anew for
/// every frame of the app.
class DriftPainter extends CustomPainter {
  DriftPainter(
    this.drift,
    this.pictures, {
    required this.radius,
    required this.limit,
    required this.onResized,
  }) : super(repaint: drift);

  final SnowDrift drift;
  final SnowPictures pictures;

  /// Of the bar's top corners.
  final double radius;

  /// How high the snow may lie (dp).
  final double limit;

  /// The bar or the limit changed: there may be room to grow.
  final VoidCallback onResized;

  final _outline = Path();

  /// How far the snow hangs down over the bar's edge (dp), and how much
  /// farther at most round a corner, where its underside cuts across. It does
  /// so where the corner ends in a flat this long to the middle (dp), and not
  /// at all on a round button: there it follows the edge.
  static const double _hang = 3.6;
  static const double _hangAtCorner = 5.5;
  static const double _flat = 24;

  /// Snow this high (dp) hangs over half as far. Thinner snow hardly does.
  static const double _thin = 3;

  static final List<Paint> _softEdge = [
    for (final (width, opacity) in const [
      (5.0, 0.025),
      (3.2, 0.035),
      (1.6, 0.055),
    ])
      Paint()
        ..color = AppColors.snowShadow.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round,
  ];

  /// White, but in the shade where it meets the bar and at the tips.
  static final Paint _body = Paint()
    ..shader = Gradient.linear(const Offset(0, -6), const Offset(0, 6), const [
      AppColors.snow,
      AppColors.snowShade,
    ]);

  late final Paint _grain = Paint()..shader = pictures.grain;

  @override
  void paint(Canvas canvas, Size size) {
    // Nobody else is told how wide the bar is.
    if (drift.resize(size.width, radius, limit: limit)) onResized();
    if (!_trace(size.width)) return;
    // The grain stays with the bar while the snow grows, and goes along when
    // it slides.
    canvas
      ..save()
      ..translate(drift.carried, 0);
    for (final line in _softEdge) {
      canvas.drawPath(_outline, line);
    }
    canvas
      ..drawPath(_outline, _body)
      ..drawPath(_outline, _grain)
      ..restore();
  }

  /// Draws [_outline] round the snow, or returns false when there is none.
  ///
  /// The columns' ends pull a smooth line that runs through the middles
  /// between them. The outermost two columns pull only at their upper ends:
  /// that makes the tips blunt and round.
  bool _trace(double width) {
    final heights = drift.heights;
    final edge = drift.edge;
    final first = heights.indexWhere((height) => height > 0);
    final last = heights.lastIndexWhere((height) => height > 0);
    if (last - first < 2) return false;

    double x(int i) => i * drift.spacing - drift.carried;
    double top(int i) => edge[i] - heights[i];
    double under(int i) => edge[i] + _hangAt(i, width);

    var fromX = x(first + 1);
    var fromY = under(first + 1);
    void pull(double toX, double toY) {
      _outline.quadraticBezierTo(
        fromX,
        fromY,
        (fromX + toX) / 2,
        (fromY + toY) / 2,
      );
      fromX = toX;
      fromY = toY;
    }

    _outline
      ..reset()
      ..moveTo((fromX + x(first + 2)) / 2, (fromY + under(first + 2)) / 2);
    for (var i = first; i <= last; i++) {
      pull(x(i), top(i));
    }
    for (var i = last - 1; i > first; i--) {
      pull(x(i), under(i));
    }
    _outline.close();
    return true;
  }

  double _hangAt(int i, double width) {
    final x = i * drift.spacing;
    final inwards = math.min(x, width - x);
    final way = math.min(1.0, inwards / math.max(1.0, radius * 1.1));
    // Rises at once and fades out softly; 1 at a third of the way.
    final corner = way * (1 - way) * (1 - way) * 27 / 4;
    final flat = ((width / 2 - radius) / _flat).clamp(0.0, 1.0);
    // Not quite straight on the flat either.
    final wave = 0.8 * way * math.sin(x / 17);
    final thickness = drift.heights[i] * drift.heights[i];
    return (_hang * way + _hangAtCorner * corner * flat + wave) *
        thickness /
        (thickness + _thin * _thin);
  }

  @override
  bool shouldRepaint(DriftPainter old) =>
      old.drift != drift ||
      old.pictures != pictures ||
      old.radius != radius ||
      old.limit != limit;
}
