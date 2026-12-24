import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_crumbs.dart';

import 'sprite_reader.dart';

const _barHeight = 68.0;

SnowCrumbs _crumbs() =>
    SnowCrumbs(random: Random(1))..resize(_barHeight, pixelRatio: 2.75);

void main() {
  test('a crumb flies up a little, falls and ends just under the bar', () {
    final crumbs = _crumbs()..add(100, -10, 40, -30);
    var painted = 0;
    crumbs.addListener(() => painted++);
    expect(crumbs.areFlying, isTrue);
    var highest = double.infinity;
    var last = Offset.zero;
    var smallest = 1.0;
    var seconds = 0.0;
    while (crumbs.areFlying && seconds < 5) {
      last = crumbs.sprites.middle(0);
      if (painted > 0) smallest = crumbs.sprites.scale(0);
      final next = crumbs.step(1 / 60);
      expect(next, crumbs.areFlying ? 0 : double.infinity);
      seconds += 1 / 60;
      highest = min(highest, crumbs.sprites.middle(0).dy);
    }
    expect(seconds, inInclusiveRange(0.4, 1.2));
    expect(highest, inInclusiveRange(-25, -10));
    expect(last.dy, inInclusiveRange(_barHeight, _barHeight + 16));
    expect(smallest, lessThan(0.25), reason: 'it shrinks away');
    expect(crumbs.sprites.scale(0), 0, reason: 'nothing of it is left behind');

    expect(painted, closeTo(seconds * 60, 0.5));
    expect(crumbs.step(1 / 60), double.infinity);
    expect(painted, closeTo(seconds * 60, 0.5));
  });

  test('crumbs are 5 to 7 dp and shrink only under the bar', () {
    final crumbs = _crumbs();
    for (var i = 0; i < 50; i++) {
      crumbs.add(100, 0, 0, 0);
    }
    crumbs.step(1 / 60);
    for (var i = 0; i < 50; i++) {
      final size = crumbs.sprites.scale(i) * SnowCrumbs.largest;
      expect(size, inInclusiveRange(4.8, 7));
      // Its light comes from above.
      expect(crumbs.sprites.angle(i).abs(), lessThan(0.51));
    }
    final before = crumbs.sprites.scale(0);
    while (crumbs.sprites.middle(0).dy < _barHeight - 5) {
      expect(crumbs.sprites.scale(0), closeTo(before, 1e-6));
      crumbs.step(1 / 60);
    }
  });

  test('the flight is the same however many steps it takes', () {
    final smooth = _crumbs()..add(100, -10, 60, -30);
    final slow = _crumbs()..add(100, -10, 60, -30);
    for (var i = 0; i < 24; i++) {
      smooth.step(1 / 60);
    }
    slow.step(24 / 60);
    final apart = smooth.sprites.middle(0) - slow.sprites.middle(0);
    expect(apart.distance, lessThan(0.01));
  });

  test('when too many fly the oldest give way', () {
    final crumbs = _crumbs();
    final pool = crumbs.sprites.count;
    for (var i = 0; i < pool + 1; i++) {
      crumbs.add(i.toDouble(), 0, 0, 0);
    }
    crumbs.step(0);
    expect(crumbs.sprites.count, pool);
    expect(crumbs.sprites.middle(0).dx, closeTo(pool, 0.01));
    expect(crumbs.sprites.middle(1).dx, closeTo(1, 0.01));
  });

  test('no time moves nothing; after a very long time all are gone', () {
    final crumbs = _crumbs()..add(100, 0, 60, 0);
    expect(crumbs.step(0), 0);
    expect(crumbs.sprites.middle(0).dx, closeTo(100, 0.01));
    expect(crumbs.step(1e6), double.infinity);
    expect(crumbs.areFlying, isFalse);
  });
}
