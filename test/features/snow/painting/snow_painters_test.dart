// What is painted from the engine's numbers: the drift along the top of its
// bar, and nothing where there is nothing.
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/flake_field.dart';
import 'package:later/features/snow/engine/snow_crumbs.dart';
import 'package:later/features/snow/engine/snow_drift.dart';
import 'package:later/features/snow/painting/drift_painter.dart';
import 'package:later/features/snow/painting/particle_painters.dart';
import 'package:later/features/snow/painting/snow_pictures.dart';

const _bar = Size(380, 68);
const _radius = 30.0;

/// Room round the bar in the pictures (dp), one pixel a dp.
const _margin = 30;

/// Reads what a painter paints on and round the bar.
class _Picture {
  _Picture(this._bytes, this._width);

  final Uint8List _bytes;
  final int _width;

  static Future<_Picture> of(CustomPainter painter, [Size bar = _bar]) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..translate(_margin.toDouble(), _margin.toDouble());
    painter.paint(canvas, bar);
    final width = bar.width.round() + 2 * _margin;
    final image = recorder.endRecording().toImageSync(
      width,
      bar.height.round() + 2 * _margin,
    );
    final bytes = await image.toByteData(
      format: ImageByteFormat.rawStraightRgba,
    );
    image.dispose();
    return _Picture(bytes!.buffer.asUint8List(), width);
  }

  /// Red, green, blue and alpha at a place on the bar.
  List<int> at(int x, int y) {
    final at = ((y + _margin) * _width + x + _margin) * 4;
    return _bytes.sublist(at, at + 4);
  }

  bool isSnow(int x, int y) => at(x, y)[3] == 0xFF;

  bool get isEmpty => _bytes.every((byte) => byte == 0);
}

void main() {
  late SnowPictures pictures;

  setUp(() => pictures = SnowPictures(1));
  tearDown(() => pictures.dispose());

  SnowDrift drift({double snowedFor = 60}) =>
      SnowDrift(SnowCrumbs(), snowedFor: snowedFor, random: Random(1));

  DriftPainter painter(
    SnowDrift drift, {
    double radius = _radius,
    double limit = SnowDrift.highest,
    VoidCallback? onResized,
  }) => DriftPainter(
    drift,
    pictures,
    radius: radius,
    limit: limit,
    onResized: onResized ?? () {},
  );

  group('the drift', () {
    test('lies along the top edge and round both corners', () async {
      final picture = await _Picture.of(painter(drift()));
      for (final x in [40, 120, 190, 260, 340]) {
        expect(picture.isSnow(x, -6), isTrue, reason: 'above the bar at $x');
        expect(picture.isSnow(x, 1), isTrue, reason: 'over its edge at $x');
        final above = -SnowDrift.highest.ceil() - 4;
        expect(picture.at(x, above)[3], 0, reason: 'too high at $x');
        // The bar itself stays free.
        expect(picture.at(x, 10)[3], 0, reason: 'too low at $x');
      }
      // Round the corners it goes down with the edge, and ends there.
      for (final x in [8, 372]) {
        expect(picture.isSnow(x, 8), isTrue);
        expect(picture.at(x, -SnowDrift.highest ~/ 2)[3], 0);
        expect(picture.at(x, 22)[3], 0);
      }
      for (final x in [-5, 385]) {
        expect([for (var y = -20; y < 40; y++) picture.at(x, y)[3]], {0});
      }
    });

    test('is white on top and shaded below', () async {
      final picture = await _Picture.of(painter(drift()));
      final [red, green, blue, _] = picture.at(190, -8);
      expect([red, green, blue], everyElement(greaterThan(0xF0)));
      final below = picture.at(190, 2);
      expect(below[0], lessThan(red));
      // Cold, not grey, and far from dark.
      expect(below[2], greaterThan(below[0]));
      expect(below[0], greaterThan(0xC0));
    });

    test('has a soft edge, not a line round it', () async {
      final picture = await _Picture.of(painter(drift()));
      final above = [
        for (var y = -25; picture.at(190, y)[3] < 0xFF; y++)
          picture.at(190, y)[3],
      ].where((alpha) => alpha > 0).toList();
      expect(above.length, inInclusiveRange(2, 5));
      // Nearly see-through, but for the pixel that the snow begins in.
      expect(above.first, lessThan(0x10));
      expect(above[above.length - 2], lessThan(0x30));
    });

    test('bends round a button and leaves its icon free', () async {
      final picture = await _Picture.of(
        painter(drift(), radius: 26),
        const Size(52, 52),
      );
      for (var x = 6; x <= 46; x += 4) {
        final edge = 26 - sqrt(26 * 26 - (x - 26) * (x - 26));
        expect(picture.isSnow(x, edge.floor() - 2), isTrue, reason: 'at $x');
        // Its soft edge is still there, but hardly to be seen.
        final under = (edge + 6).ceil();
        expect(picture.at(x, under)[3], lessThan(0x20), reason: 'under $x');
      }
      for (var x = 14; x <= 38; x++) {
        expect(picture.at(x, 11)[3], lessThan(0x20), reason: 'the icon at $x');
      }
    });

    test('is not there on a bare bar', () async {
      final bare = drift(snowedFor: 0);
      expect((await _Picture.of(painter(bare))).isEmpty, isTrue);
    });

    test('leaves a thin line where a finger swept', () async {
      final swept = drift();
      final painted = painter(swept);
      await _Picture.of(painted);
      swept.sweep(const Offset(150, -8), const Offset(230, -8));
      final picture = await _Picture.of(painted);
      expect(picture.at(190, -4)[3], lessThan(0x30));
      expect(picture.at(190, 1)[3], lessThan(0x30));
      expect(picture.isSnow(60, -6), isTrue);
      expect(picture.isSnow(320, -6), isTrue);
    });

    test('keeps its grain while it grows, and takes it along when it '
        'slides', () async {
      final growing = drift(snowedFor: 8);
      final painted = painter(growing);
      List<List<int>> skin(_Picture picture, {int shift = 0}) => [
        for (var x = 150; x < 230; x++) picture.at(x + shift, -3),
      ];
      final before = skin(await _Picture.of(painted));
      // Not one flat colour: there is a grain.
      expect(before.map((colour) => colour[0]).toSet().length, greaterThan(3));
      for (var i = 0; i < 400; i++) {
        growing.step(0.05);
      }
      expect(skin(await _Picture.of(painted)), before);

      // As long as it takes to slide 12 dp, whole pixels, at 800 dp/s².
      growing.step(sqrt(2 * 12 / 800), pull: 1);
      expect(growing.carried, closeTo(12, 0.001));
      final slid = await _Picture.of(painted);
      final after = skin(slid, shift: 12);
      for (var i = 0; i < after.length; i++) {
        expect(after[i][0], closeTo(before[i][0], 2), reason: 'pixel $i');
      }
      // The left corner is bare now, and nothing hangs over the right end.
      expect(slid.at(8, 8)[3], 0);
      expect(slid.isSnow(372, 8), isTrue);
      expect([for (var y = -20; y < 40; y++) slid.at(385, y)[3]], {0});
    });

    test('has a grain as coarse on every screen', () async {
      pictures.dispose();
      pictures = SnowPictures(2.75);
      final picture = await _Picture.of(painter(drift()));
      // The grain is a tile of 64 dp.
      for (var x = 100; x < 200; x++) {
        expect(
          picture.at(x, -3)[0],
          closeTo(picture.at(x + 64, -3)[0], 1),
          reason: 'at $x',
        );
      }
    });

    test('says when its bar got another width or limit, and only then', () {
      var resized = 0;
      final painted = painter(drift(), onResized: () => resized++);
      final canvas = Canvas(PictureRecorder());
      painted.paint(canvas, _bar);
      expect(resized, 1);
      painted
        ..paint(canvas, _bar)
        // Higher, not wider: a text field with more lines.
        ..paint(canvas, const Size(380, 150));
      expect(resized, 1);
      painted.paint(canvas, const Size(300, 68));
      expect(resized, 2);
      painter(
        painted.drift,
        limit: 10,
        onResized: () => resized++,
      ).paint(canvas, const Size(300, 68));
      expect(resized, 3);
    });

    test('is painted anew only when something else is to be painted', () {
      final one = drift();
      expect(painter(one).shouldRepaint(painter(one)), isFalse);
      expect(painter(one).shouldRepaint(painter(drift())), isTrue);
      expect(painter(one, radius: 20).shouldRepaint(painter(one)), isTrue);
      expect(painter(one, limit: 10).shouldRepaint(painter(one)), isTrue);
    });

    test('bends round any corner, on any bar', () async {
      for (final (width, radius) in [
        (380.0, 0.0),
        (380.0, 200.0),
        (30.0, 24.0),
        (4.0, 2.0),
        (0.0, 24.0),
      ]) {
        final canvas = Canvas(PictureRecorder());
        painter(drift(), radius: radius).paint(canvas, Size(width, 68));
      }
    });
  });

  group('flakes', () {
    test('are drawn in one go, until they have faded out', () {
      final flakes = FlakeField(random: Random(1))
        ..resize(const Size(400, 800), flakes: 28, pixelRatio: 1)
        ..visible = true;
      final painted = FlakePainter(flakes, pictures);
      void paint(Canvas canvas) => painted.paint(canvas, const Size(400, 800));
      expect(paint, paintsExactlyCountTimes(#drawRawAtlas, 1));
      flakes
        ..step(1)
        ..visible = false;
      expect(paint, paintsExactlyCountTimes(#drawRawAtlas, 1));
      flakes.step(1);
      expect(paint, paintsNothing);
    });
  });

  group('crumbs', () {
    test('are drawn while they fly, down to just under the bar', () {
      final crumbs = SnowCrumbs(random: Random(1));
      final painted = CrumbPainter(crumbs, pictures);
      void paint(Canvas canvas) => painted.paint(canvas, _bar);
      expect(paint, paintsNothing);
      crumbs
        ..add(190, -5, 0, -30)
        ..step(0.05);
      expect(paint, paintsExactlyCountTimes(#drawRawAtlas, 1));
      // Falling at 180 dp a second, behind a bar 68 dp high.
      crumbs.step(0.4);
      expect(crumbs.areFlying, isTrue);
      crumbs.step(1);
      expect(crumbs.areFlying, isFalse);
      expect(paint, paintsNothing);
    });
  });
}
