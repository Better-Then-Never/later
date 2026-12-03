import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/features/map/engine/capsule_groups.dart';
import 'package:later/features/map/map_clusters.dart';
import 'package:later/features/map/pin_fan.dart';

double _gap((double, double) a, (double, double) b) =>
    math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));

/// The smallest gap between any two places.
double _closest(Iterable<(double, double)> places) {
  final list = [...places];
  var best = double.infinity;
  for (var i = 0; i < list.length; i++) {
    for (var j = i + 1; j < list.length; j++) {
      best = math.min(best, _gap(list[i], list[j]));
    }
  }
  return best;
}

Capsule _capsule(String id, double lat, double lng) => Capsule(
  id: id,
  ownerId: 'o',
  title: 't',
  privacy: CapsulePrivacy.public,
  color: CapsuleColor.red,
  location: GeoPosition(lat, lng),
);

void main() {
  group('PinFan.ring', () {
    test('two pins stand side by side, the spacing apart', () {
      final places = PinFan.ring(2);
      expect(places, hasLength(2));
      expect(places[0].$2, 0);
      expect(places[1].$1 - places[0].$1, PinFan.spacing);
    });

    test('every count gets distinct places, at least the spacing apart, '
        'around the spot', () {
      for (var n = 2; n <= 40; n++) {
        final places = PinFan.ring(n);
        expect(places, hasLength(n));
        expect(
          _closest(places),
          greaterThanOrEqualTo(PinFan.spacing - 1e-9),
          reason: '$n pins',
        );
        // Centred on the spot (the rings are whole circles).
        final mx = places.fold<double>(0, (s, p) => s + p.$1) / n;
        final my = places.fold<double>(0, (s, p) => s + p.$2) / n;
        expect(mx.abs(), lessThan(PinFan.spacing), reason: '$n pins');
        expect(my.abs(), lessThan(PinFan.spacing), reason: '$n pins');
      }
    });

    test('four pins: a small ring', () {
      final places = PinFan.ring(4);
      for (final p in places) {
        expect(_gap(p, (0, 0)), closeTo(PinFan.spacing / math.sqrt2, 1e-9));
      }
    });
  });

  group('PinFan.offsets', () {
    test('pins on one spot fan out; a pin alone stays where it is', () {
      final offsets = PinFan.offsets([
        (id: 'd', x: 100, y: 100),
        (id: 'b', x: 100, y: 100),
        (id: 'a', x: 100, y: 100),
        (id: 'c', x: 100.5, y: 99.8),
        (id: 'far', x: 300, y: 100),
      ]);
      expect(offsets.keys.toSet(), {'a', 'b', 'c', 'd'});
      // In the order of their ids: the places of a ring of four.
      expect([for (final id in 'abcd'.split('')) offsets[id]], PinFan.ring(4));
    });

    test('pins a little apart are left as they are', () {
      final offsets = PinFan.offsets([
        (id: 'a', x: 0, y: 0),
        (id: 'b', x: PinFan.sameSpotDp + 1, y: 0),
      ]);
      expect(offsets, isEmpty);
    });

    test('two separate spots make two rings', () {
      final offsets = PinFan.offsets([
        (id: 'a1', x: 0, y: 0),
        (id: 'a2', x: 0, y: 0),
        (id: 'b1', x: 500, y: 0),
        (id: 'b2', x: 500, y: 0),
        (id: 'b3', x: 500, y: 0),
      ]);
      expect(offsets, hasLength(5));
      expect([offsets['a1'], offsets['a2']], PinFan.ring(2));
      expect([offsets['b1'], offsets['b2'], offsets['b3']], PinFan.ring(3));
    });

    test('a pin keeps its place when another spot changes', () {
      final before = PinFan.offsets([
        (id: 'a', x: 0, y: 0),
        (id: 'b', x: 0, y: 0),
      ]);
      final after = PinFan.offsets([
        (id: 'a', x: 0, y: 0),
        (id: 'b', x: 0, y: 0),
        (id: 'z', x: 900, y: 900),
      ]);
      expect(after['a'], before['a']);
      expect(after['b'], before['b']);
    });
  });

  group('CapsuleGroups.fanOf (MapLibre)', () {
    test('capsules on one spot each get a place on the ring; at the last '
        'level they are separate pins', () {
      final groups = CapsuleGroups.build([
        for (final id in ['a', 'b', 'c', 'd'])
          GroupPoint(id, 52.2297, 21.0122, 'red'),
        const GroupPoint('alone', 52.24, 21.03, 'blue'),
      ]);
      final pins = groups.at(CapsuleGroups.maxLevel + 1);
      expect(pins.where((n) => !n.isBubble), hasLength(5));
      final places = [for (final id in 'abcd'.split('')) groups.fanOf(id)!];
      expect(places, PinFan.ring(4));
      expect(groups.fanOf('alone'), isNull);
      // Clustering below is unchanged: one bubble of four.
      expect(
        groups.at(CapsuleGroups.maxLevel).where((n) => n.count == 4),
        hasLength(1),
      );
    });
  });

  group('clusterCapsules (Google)', () {
    const view = GeoBounds(
      south: 52.229,
      west: 21.011,
      north: 52.2305,
      east: 21.0135,
    );

    test('at street level, pins on one spot stand apart on screen', () {
      final capsules = [
        for (final id in ['a', 'b', 'c', 'd']) _capsule(id, 52.2297, 21.0122),
      ];
      const zoom = 19.0;
      final items = clusterCapsules(capsules, view: view, zoom: zoom);
      expect(items, hasLength(4));
      expect(items.every((i) => !i.isCluster), isTrue);
      // Each about a ring's radius from the spot, in dp at this zoom.
      final scale = 256 * math.pow(2, zoom);
      (double, double) dp(GeoPosition p) {
        final s = math.sin(p.latitude * math.pi / 180);
        return (
          (p.longitude + 180) / 360 * scale,
          (0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi)) * scale,
        );
      }

      final spot = dp(const GeoPosition(52.2297, 21.0122));
      final shown = [for (final i in items) dp(i.at)];
      for (final p in shown) {
        expect(_gap(p, spot), closeTo(PinFan.spacing / math.sqrt2, 0.01));
      }
      expect(_closest(shown), greaterThanOrEqualTo(PinFan.spacing - 0.01));
      // The capsules themselves keep their place.
      for (final i in items) {
        expect(i.capsule!.location, const GeoPosition(52.2297, 21.0122));
      }
    });

    test('a capsule alone is drawn on its own place', () {
      final items = clusterCapsules(
        [_capsule('a', 52.2297, 21.0122), _capsule('b', 52.2300, 21.0130)],
        view: view,
        zoom: 19,
      );
      for (final i in items) {
        expect(i.at, i.capsule!.location);
      }
    });
  });
}
