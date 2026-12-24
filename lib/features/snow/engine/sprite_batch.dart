import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// Many small pictures drawn by one `Canvas.drawRawAtlas` call. The lists are
/// laid out the way that call reads them and used again for every frame.
///
/// The atlas is one row of square cells, each [cell] dp wide at [pixelRatio],
/// with a picture in its middle. The sprites take the cells in turn.
class SpriteBatch {
  SpriteBatch(
    this.count, {
    required this.cell,
    required int cells,
    required this.pixelRatio,
  }) : transforms = Float32List(count * 4),
       rects = Float32List(count * 4),
       colors = Int32List(count) {
    final side = cell * pixelRatio;
    for (var i = 0; i < count; i++) {
      final left = i % cells * side;
      rects[i * 4] = left;
      rects[i * 4 + 2] = left + side;
      rects[i * 4 + 3] = side;
      fade(i, 1);
      place(i, 0, 0, 0, 0);
    }
  }

  final int count;
  final double cell;
  final double pixelRatio;

  final Float32List transforms;
  final Float32List rects;

  /// White, as see-through as [fade] made it: for `BlendMode.modulate`.
  final Int32List colors;

  /// Too small to be seen, but not 0: Skia, which draws on Android 9 and
  /// older, leaves out every sprite after one of no size.
  static const double _hidden = 0.001;

  /// Puts the middle of sprite [i] at ([x], [y]) dp, turned by [angle] and
  /// [scale] times as big as its picture. Scale 0 hides it.
  void place(int i, double x, double y, double angle, double scale) {
    final size = math.max(scale, _hidden);
    final cos = math.cos(angle) * size;
    final sin = math.sin(angle) * size;
    final half = cell / 2;
    transforms[i * 4] = cos / pixelRatio;
    transforms[i * 4 + 1] = sin / pixelRatio;
    transforms[i * 4 + 2] = x - (cos - sin) * half;
    transforms[i * 4 + 3] = y - (cos + sin) * half;
  }

  void fade(int i, double opacity) =>
      colors[i] = (opacity * 0xFF).round() << 24 | 0xFFFFFF;

  void draw(Canvas canvas, Image atlas) => canvas.drawRawAtlas(
    atlas,
    transforms,
    rects,
    colors,
    BlendMode.modulate,
    null,
    _smooth,
  );

  static final _smooth = Paint()..filterQuality = FilterQuality.low;
}
