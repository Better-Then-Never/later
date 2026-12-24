import 'dart:ui';

import 'package:later/features/snow/engine/sprite_batch.dart';

/// Reads a [SpriteBatch] back the way `Canvas.drawRawAtlas` does.
extension SpriteReader on SpriteBatch {
  /// Where the middle of sprite [i] lands (dp).
  Offset middle(int i) {
    final [cos, sin, dx, dy] = transforms.sublist(i * 4, i * 4 + 4);
    final half = (rects[i * 4 + 2] - rects[i * 4]) / 2;
    return Offset((cos - sin) * half + dx, (sin + cos) * half + dy);
  }

  /// How many times as big as its picture sprite [i] is drawn.
  double scale(int i) =>
      Offset(transforms[i * 4], transforms[i * 4 + 1]).distance * pixelRatio;

  /// How far sprite [i] is turned (radians, -pi to pi).
  double angle(int i) =>
      Offset(transforms[i * 4], transforms[i * 4 + 1]).direction;

  double opacity(int i) => (colors[i] >>> 24 & 0xFF) / 0xFF;
}
