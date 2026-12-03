import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/geo_position.dart';

/// Always the same draw.
class _Fixed implements math.Random {
  _Fixed(this.value);

  final double value;

  @override
  double nextDouble() => value;

  @override
  bool nextBool() => false;

  @override
  int nextInt(int max) => 0;
}

void main() {
  const here = GeoPosition(52.229676, 21.012229);

  group('randomInCell (owner, 3 Dec)', () {
    test('two picks from one spot differ and stay in its cell', () {
      final random = math.Random(1);
      final one = here.randomInCell(random);
      final two = here.randomInCell(random);
      expect(one, isNot(two));
      expect(one.approximate, here.approximate);
      expect(two.approximate, here.approximate);
    });

    test('spread over the whole cell, never outside it', () {
      final random = math.Random(2);
      var minLat = 90.0, maxLat = -90.0, minLng = 180.0, maxLng = -180.0;
      for (var i = 0; i < 2000; i++) {
        final p = here.randomInCell(random);
        expect(p.approximate, here.approximate);
        minLat = math.min(minLat, p.latitude);
        maxLat = math.max(maxLat, p.latitude);
        minLng = math.min(minLng, p.longitude);
        maxLng = math.max(maxLng, p.longitude);
      }
      // The cell is 52.225..52.235 by 21.005..21.015.
      expect(minLat, lessThan(52.226));
      expect(maxLat, greaterThan(52.234));
      expect(minLng, lessThan(21.006));
      expect(maxLng, greaterThan(21.014));
    });

    test('the very edges of a draw still round back to the cell', () {
      for (final draw in [0.0, 0.5, 1 - 1e-12]) {
        final p = here.randomInCell(_Fixed(draw));
        expect(p.approximate, here.approximate, reason: 'draw $draw');
      }
    });

    test('the point does not depend on where in the cell the place is', () {
      // Averaging many capsules must not lead back to the true place: the
      // same draws give the same points wherever in the cell it stands.
      const elsewhereInCell = GeoPosition(52.2341, 21.0059);
      expect(elsewhereInCell.approximate, here.approximate);
      final a = math.Random(5), b = math.Random(5);
      for (var i = 0; i < 20; i++) {
        expect(here.randomInCell(a), elsewhereInCell.randomInCell(b));
      }
    });

    test('stays on the map at its edges', () {
      const corner = GeoPosition(89.999, 179.999);
      for (final draw in [0.0, 1 - 1e-12]) {
        final p = corner.randomInCell(_Fixed(draw));
        expect(p.latitude, inInclusiveRange(-90, 90));
        expect(p.longitude, inInclusiveRange(-180, 180));
      }
    });
  });
}
