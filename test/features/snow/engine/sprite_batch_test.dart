import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/sprite_batch.dart';

import 'sprite_reader.dart';

void main() {
  test('the sprites take the cells of the atlas in turn', () {
    final batch = SpriteBatch(3, cell: 8, cells: 2, pixelRatio: 2.5);
    expect(batch.rects, [0, 0, 20, 20, 20, 0, 40, 20, 0, 0, 20, 20]);
  });

  test('a sprite is placed by its middle, as RSTransform would', () {
    final batch = SpriteBatch(2, cell: 8, cells: 2, pixelRatio: 2.5)
      ..place(1, 100, 50, 0.7, 0.5);
    final same = RSTransform.fromComponents(
      rotation: 0.7,
      scale: 0.5 / 2.5,
      anchorX: 10,
      anchorY: 10,
      translateX: 100,
      translateY: 50,
    );
    expect(batch.transforms[4], closeTo(same.scos, 1e-5));
    expect(batch.transforms[5], closeTo(same.ssin, 1e-5));
    expect(batch.transforms[6], closeTo(same.tx, 1e-4));
    expect(batch.transforms[7], closeTo(same.ty, 1e-4));
    expect(batch.scale(1), closeTo(0.5, 1e-5));
  });

  test('a hidden sprite hides no other', () async {
    final recorder = PictureRecorder();
    Canvas(recorder).drawPaint(Paint()..color = const Color(0xFFFFFFFF));
    final atlas = recorder.endRecording().toImageSync(8, 8);
    final batch = SpriteBatch(5, cell: 8, cells: 1, pixelRatio: 1)
      ..place(1, 10, 5, 0, 1)
      ..place(2, 30, 5, 0, 0)
      ..place(3, 50, 5, 0, 1);

    final drawn = PictureRecorder();
    batch.draw(Canvas(drawn), atlas);
    final image = drawn.endRecording().toImageSync(60, 10);
    final bytes = (await image.toByteData())!;
    int alpha(int x) => bytes.getUint8((5 * 60 + x) * 4 + 3);
    expect([alpha(10), alpha(30), alpha(50)], [255, 0, 255]);
    image.dispose();
    atlas.dispose();
  });

  test('fading makes white see-through and never tints it', () {
    final batch = SpriteBatch(1, cell: 8, cells: 1, pixelRatio: 1);
    for (final (opacity, colour) in [
      (1.0, 0xFFFFFFFF),
      (0.5, 0x80FFFFFF),
      (0.0, 0x00FFFFFF),
    ]) {
      batch.fade(0, opacity);
      expect(batch.colors[0].toUnsigned(32), colour);
    }
  });
}
