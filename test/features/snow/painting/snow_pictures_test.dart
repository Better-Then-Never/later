// The pictures that all snow is stamped from: matte white pieces, lit from
// above, one in each cell of its atlas and none reaching into the next cell.
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/flake_field.dart';
import 'package:later/features/snow/engine/snow_crumbs.dart';
import 'package:later/features/snow/painting/snow_pictures.dart';

/// How much darker [pixels] make a white page.
double _darkness(Iterable<Uint8List> pixels) =>
    pixels.fold(0, (sum, pixel) => sum + pixel[3] / 0xFF * (0xFF - pixel[0]));

void main() {
  late SnowPictures pictures;

  setUp(() => pictures = SnowPictures(2.75));
  tearDown(() => pictures.dispose());

  for (final (name, kinds, cell) in [
    ('flakes', FlakeField.kinds, FlakeField.cell),
    ('crumbs', SnowCrumbs.kinds, SnowCrumbs.cell),
  ]) {
    test('the $name fill their cells and stay inside them', () async {
      final atlas = name == 'flakes' ? pictures.flakes : pictures.crumbs;
      final side = cell * pictures.pixelRatio;
      expect(atlas.width, (kinds * side).ceil());
      expect(atlas.height, side.ceil());

      final bytes = (await atlas.toByteData(
        format: ImageByteFormat.rawStraightRgba,
      ))!.buffer.asUint8List();
      Uint8List pixel(num x, num y) {
        final at = (y.floor() * atlas.width + x.floor()) * 4;
        return Uint8List.sublistView(bytes, at, at + 4);
      }

      for (var i = 0; i < kinds; i++) {
        for (var y = 0; y < atlas.height; y++) {
          expect(pixel((i + 1) * side - 1, y)[3], lessThan(4));
        }
        for (var x = i * side; x < (i + 1) * side; x++) {
          expect(pixel(x, 0)[3], lessThan(4));
          expect(pixel(x, atlas.height - 1)[3], lessThan(4));
        }
      }
    });

    test('the $name are solid white and their shadow lies below', () async {
      final atlas = name == 'flakes' ? pictures.flakes : pictures.crumbs;
      final side = cell * pictures.pixelRatio;
      final bytes = (await atlas.toByteData(
        format: ImageByteFormat.rawStraightRgba,
      ))!.buffer.asUint8List();
      for (var i = 0; i < kinds; i++) {
        // From top to bottom through the middle.
        final x = ((i + 0.5) * side).floor();
        final column = [
          for (var y = 0; y < atlas.height; y++)
            bytes.sublist(
              (y * atlas.width + x) * 4,
              (y * atlas.width + x) * 4 + 4,
            ),
        ];
        final top = column.indexWhere((pixel) => pixel[3] == 0xFF);
        final foot = column.lastIndexWhere((pixel) => pixel[3] == 0xFF);
        for (final [red, green, blue, alpha] in column.sublist(top, foot + 1)) {
          expect(alpha, 0xFF, reason: 'kind $i');
          // White, or white in a cold light.
          expect(red, greaterThan(0xD8));
          expect(green, inInclusiveRange(red, 0xFF));
          expect(blue, inInclusiveRange(green, 0xFF));
        }
        expect(column[top + 1][0], 0xFF);

        // All round, it would look like a ring on a white page.
        final above = _darkness(column.take(top));
        final below = _darkness(column.skip(foot + 1));
        expect(below, greaterThan(above * 4), reason: 'kind $i');
      }
    });
  }

  test('nothing of them stays after dispose', () {
    final own = SnowPictures(1);
    own.grain;
    own.dispose();
    expect(own.flakes.debugDisposed, isTrue);
    expect(own.crumbs.debugDisposed, isTrue);
    expect(own.grain.debugDisposed, isTrue);
  });
}
