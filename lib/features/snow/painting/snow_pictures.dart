import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../../core/theme/app_colors.dart';
import '../engine/flake_field.dart';
import '../engine/snow_crumbs.dart';

/// The small pictures that all snow is stamped from. Drawn here, once, for a
/// screen of [pixelRatio]; drawing a frame only copies them.
class SnowPictures {
  SnowPictures(this.pixelRatio)
    : flakes = _row(FlakeField.kinds, FlakeField.cell, pixelRatio, _speck),
      crumbs = _row(SnowCrumbs.kinds, SnowCrumbs.cell, pixelRatio, _oval),
      _grain = _row(1, _grainSide, pixelRatio, _scatter);

  final double pixelRatio;

  /// The atlases of the `FlakeField` and of the `SnowCrumbs`.
  final Image flakes;
  final Image crumbs;

  /// A faint mottle that covers any area, for snow lying in a drift.
  late final Shader grain = ImageShader(
    _grain,
    TileMode.repeated,
    TileMode.repeated,
    Float64List(16)
      ..[0] = 1 / pixelRatio
      ..[5] = 1 / pixelRatio
      ..[10] = 1
      ..[15] = 1,
    filterQuality: FilterQuality.low,
  );
  final Image _grain;
  static const double _grainSide = 64;

  void dispose() {
    grain.dispose();
    flakes.dispose();
    crumbs.dispose();
    _grain.dispose();
  }

  /// [count] square cells of [side] dp next to each other. [draw] fills them
  /// one by one, with the middle of the cell at (0, 0).
  static Image _row(
    int count,
    double side,
    double pixelRatio,
    void Function(Canvas canvas, math.Random dice) draw,
  ) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(pixelRatio)
      ..translate(side / 2, side / 2);
    // The same dice every time: the snow looks alike on every phone.
    final dice = math.Random(11);
    for (var i = 0; i < count; i++) {
      draw(canvas, dice);
      canvas.translate(side, 0);
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (count * side * pixelRatio).ceil(),
      (side * pixelRatio).ceil(),
    );
    picture.dispose();
    return image;
  }

  /// A flake: a small, flat, uneven speck.
  static void _speck(Canvas canvas, math.Random dice) {
    const corners = 7;
    Offset corner(int i) => Offset.fromDirection(
      i / corners * 2 * math.pi,
      FlakeField.largest / 2 * (0.62 + 0.5 * dice.nextDouble()),
    ).scale(1, 0.8);
    final points = [for (var i = 0; i < corners; i++) corner(i)];
    final start = (points.last + points.first) / 2;
    final outline = Path()..moveTo(start.dx, start.dy);
    for (var i = 0; i < corners; i++) {
      final between = (points[i] + points[(i + 1) % corners]) / 2;
      outline.quadraticBezierTo(
        points[i].dx,
        points[i].dy,
        between.dx,
        between.dy,
      );
    }
    // So small that it takes a strong shadow to show it.
    _lump(canvas, outline, FlakeField.largest, shadow: 0.6);
  }

  /// A crumb: an oval, lying or upright.
  static void _oval(Canvas canvas, math.Random dice) {
    const long = SnowCrumbs.largest;
    final short = long * (0.74 + 0.2 * dice.nextDouble());
    final size = dice.nextBool() ? Size(long, short) : Size(short, long);
    final oval = Rect.fromCenter(
      center: Offset.zero,
      width: size.width,
      height: size.height,
    );
    // No more shadow than the drift has: where crumbs overlap they are to
    // look like one clump.
    _lump(canvas, Path()..addOval(oval), long, shadow: 0.3);
  }

  /// Matte white and lit from above, as the drift is. On a white page only
  /// its shadow shows it, and that has to lie below: all round, it would make
  /// a ring or a bubble of it.
  static void _lump(
    Canvas canvas,
    Path outline,
    double across, {
    required double shadow,
  }) {
    canvas
      ..drawPath(
        outline.shift(const Offset(0, 0.7)),
        Paint()
          ..color = AppColors.snowShadow.withValues(alpha: shadow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9),
      )
      ..drawPath(
        outline,
        // Half in the shade at the foot.
        Paint()
          ..shader = Gradient.linear(Offset.zero, Offset(0, across), const [
            AppColors.snow,
            AppColors.snowShade,
          ]),
      );
  }

  static void _scatter(Canvas canvas, math.Random dice) {
    for (final (size, count, opacity) in const [
      (0.8, 1600, 0.03),
      (2.2, 420, 0.018),
    ]) {
      // Inside the picture: a dot cut off at its edge would show as a line
      // where the next one begins.
      final places = Float32List(count * 2);
      for (var i = 0; i < places.length; i++) {
        places[i] = (dice.nextDouble() - 0.5) * (_grainSide - size);
      }
      canvas.drawRawPoints(
        PointMode.points,
        places,
        Paint()
          ..color = AppColors.snowShadow.withValues(alpha: opacity)
          ..strokeWidth = size
          ..strokeCap = StrokeCap.round,
      );
    }
  }
}
