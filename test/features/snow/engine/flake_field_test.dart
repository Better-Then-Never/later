// The falling flakes: how many, where they go, and that the same second of
// snow looks the same however many steps it is cut into.
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/flake_field.dart';
import 'package:later/features/snow/engine/snow_quality.dart';

import 'sprite_reader.dart';

const _phone = Size(393, 830);

FlakeField _field({Size size = _phone, int flakes = 28, bool visible = true}) =>
    FlakeField(random: Random(1))
      ..resize(size, flakes: flakes, pixelRatio: 2.75)
      ..visible = visible;

List<Offset> _places(FlakeField field) => [
  for (var i = 0; i < field.sprites.count; i++) field.sprites.middle(i),
];

/// Steps through [seconds] in equal steps.
void _run(
  FlakeField field,
  double seconds, {
  int perSecond = 60,
  double lean = 0,
}) {
  for (var i = 0; i < (seconds * perSecond).round(); i++) {
    field.step(1 / perSecond, lean: lean);
  }
}

void main() {
  test('a phone shows 25 to 30 flakes, a bigger screen more, with a cap', () {
    expect(_field().sprites.count, inInclusiveRange(25, 30));
    expect(
      _field(size: const Size(800, 1280)).sprites.count,
      inInclusiveRange(85, 95),
    );
    expect(_field(size: const Size(4000, 4000), flakes: 80).sprites.count, 160);
  });

  test('flakes are 3 to 5 dp; the near ones are bigger, brighter, faster', () {
    final field = _field();
    _run(field, 1);
    final before = _places(field);
    field.step(0.1);
    final after = _places(field);
    final sprites = field.sprites;
    final bySize = [for (var i = 0; i < sprites.count; i++) i]
      ..sort((a, b) => sprites.scale(a).compareTo(sprites.scale(b)));
    final far = bySize.first;
    final near = bySize.last;
    expect(sprites.scale(far) * FlakeField.largest, inInclusiveRange(2.7, 3));
    expect(sprites.scale(near) * FlakeField.largest, inInclusiveRange(4.7, 5));
    expect(sprites.opacity(near), greaterThan(sprites.opacity(far) + 0.2));

    // Dp a second.
    double fall(int i) => (after[i].dy - before[i].dy) / 0.1;
    expect(fall(far), inInclusiveRange(16, 19));
    expect(fall(near), inInclusiveRange(31, 34));
  });

  test('each rocks and sways slowly in its own time, and stays upright', () {
    final field = _field();
    final sprites = field.sprites;
    final paths = [for (var i = 0; i < sprites.count; i++) <double>[]];
    final leans = [for (var i = 0; i < sprites.count; i++) <double>[]];
    for (var i = 0; i < 20 * 60; i++) {
      field.step(1 / 60);
      for (final (j, place) in _places(field).indexed) {
        paths[j].add(place.dx);
        leans[j].add(sprites.angle(j));
      }
    }
    for (final lean in leans) {
      // Its light comes from above and its shadow lies below.
      expect(lean.reduce(max), closeTo(0.5, 0.02));
      expect(lean.reduce(min), closeTo(-0.5, 0.02));
      expect((lean[60] - lean[0]).abs(), lessThan(0.4));
    }
    expect(leans.any((lean) => lean.first > 0.1), isTrue);
    expect(leans.any((lean) => lean.first < -0.1), isTrue);
    for (final path in paths) {
      final left = path.reduce(min);
      final right = path.reduce(max);
      if (right - left > 100) continue; // Went round the edge.
      expect(right - left, closeTo(18, 0.5));
    }
  });

  test('twice the speed is the same snowfall in half the time', () {
    final fast = _field();
    final normal = _field();
    for (var i = 0; i < 120; i++) {
      fast.step(1 / 60, speed: 2);
    }
    _run(normal, 4);
    for (var i = 0; i < fast.sprites.count; i++) {
      final apart = fast.sprites.middle(i) - normal.sprites.middle(i);
      expect(apart.distance, lessThan(0.01));
    }
  });

  test('30 steps a second fall as far as 60', () {
    final smooth = _field();
    final slow = _field();
    _run(smooth, 5, lean: 0.3);
    _run(slow, 5, perSecond: 30, lean: 0.3);
    for (var i = 0; i < smooth.sprites.count; i++) {
      final apart = smooth.sprites.middle(i) - slow.sprites.middle(i);
      expect(apart.distance, lessThan(0.5));
    }
  });

  test('a flake leaves and comes back only out of sight', () {
    final field = _field();
    // Its picture is at most this far from its middle.
    const reach = FlakeField.largest / 2;
    var before = _places(field);
    var cameBack = 0;
    for (var i = 0; i < 60 * 60; i++) {
      field.step(1 / 60, lean: 0.6);
      final now = _places(field);
      for (final (j, place) in now.indexed) {
        if ((place - before[j]).distance < 3) continue;
        cameBack++;
        for (final end in [before[j], place]) {
          final isHidden =
              end.dx <= -reach + 1 ||
              end.dx >= _phone.width + reach - 1 ||
              end.dy <= -reach + 1 ||
              end.dy >= _phone.height + reach - 1;
          expect(isHidden, isTrue, reason: 'flake $j jumped at $end');
        }
      }
      before = now;
    }
    expect(cameBack, greaterThan(20));
  });

  test('a lean to the right blows them right, eased in, near ones more', () {
    final field = _field();
    final still = _field();
    field.step(1 / 60, lean: 0.5);
    still.step(1 / 60);
    for (var i = 0; i < field.sprites.count; i++) {
      final gust = field.sprites.middle(i).dx - still.sprites.middle(i).dx;
      expect(gust, inInclusiveRange(0, 3), reason: 'eased, not at once');
    }
    _run(field, 1, lean: 0.5);
    _run(still, 1);
    final width = _phone.width + FlakeField.cell;
    final blown = [
      for (var i = 0; i < field.sprites.count; i++)
        (
          field.sprites.scale(i),
          (field.sprites.middle(i).dx - still.sprites.middle(i).dx) % width,
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    expect(blown.first.$2, inInclusiveRange(4, 25));
    expect(blown.last.$2, inInclusiveRange(30, 60));
  });

  test('however far the phone leans, they fall no flatter than diagonally', () {
    final field = _field();
    _run(field, 3, lean: 1.5);
    final before = _places(field);
    field.step(0.1, lean: 1.5);
    for (final (i, place) in _places(field).indexed) {
      final way = place - before[i];
      if (way.distance > 100) continue; // Went round the edge.
      // The sway comes on top.
      expect(way.dx, closeTo(way.dy, 1));
    }
  });

  test('they fade out within half a second, then need no more steps', () {
    final field = _field();
    var painted = 0;
    field.addListener(() => painted++);
    _run(field, 1);
    expect(painted, 60);
    expect(field.sprites.opacity(0), greaterThan(0.4));

    field.visible = false;
    expect(field.isGone, isFalse);
    expect(field.step(0.25), 0);
    expect(field.sprites.opacity(0), inInclusiveRange(0.2, 0.45));
    expect(field.step(0.3), double.infinity);
    expect(field.isGone, isTrue);
    expect(field.sprites.opacity(0), 0);
    painted = 0;
    expect(field.step(1), double.infinity);
    expect(painted, 0);

    field.visible = true;
    expect(field.isGone, isFalse);
    expect(field.step(0.25), 0);
    expect(field.sprites.opacity(0), greaterThan(0.2));
  });

  test('at a level without flakes those in the air fade out too', () {
    final field = _field();
    _run(field, 1);
    // What the last repaint left on the screen.
    var brightest = 1.0;
    field
      ..addListener(() {
        final sprites = field.sprites;
        brightest = [
          0.0,
          for (var i = 0; i < sprites.count; i++) sprites.opacity(i),
        ].reduce(max);
      })
      ..resize(_phone, flakes: SnowLevel.driftsOnly.flakes, pixelRatio: 2.75);
    expect(field.isGone, isFalse);
    expect(field.step(0.25), 0);
    expect(brightest, inInclusiveRange(0.2, 0.5));
    expect(field.step(0.3), double.infinity);
    expect(brightest, 0);
    expect(field.isGone, isTrue);

    field.resize(_phone, flakes: 15, pixelRatio: 2.75);
    expect(field.isGone, isFalse);
    expect(field.step(0.25), 0);
    expect(brightest, inInclusiveRange(0.2, 0.5));
  });

  test('without flakes or without a screen there is nothing to do', () {
    for (final field in [_field(flakes: 0), _field(size: Size.zero)]) {
      expect(field.sprites.count, 0);
      expect(field.isGone, isTrue);
      expect(field.step(1 / 60), double.infinity);
    }
  });

  test('a new size keeps the flakes spread, whatever came between', () {
    final field = _field();
    _run(field, 1);
    final before = _places(field);
    field
      ..resize(const Size(900, 100), flakes: 28, pixelRatio: 2.75)
      ..resize(_phone, flakes: 28, pixelRatio: 2.75);
    expect(_places(field), before);

    // Even no screen at all: they are always on the one there is.
    field.resize(Size.zero, flakes: 28, pixelRatio: 2.75);
    _run(field, 0.2);
    for (final place in _places(field)) {
      expect(place.distance, lessThan(FlakeField.cell));
    }
    field.resize(_phone, flakes: 28, pixelRatio: 2.75);
    for (final top in [0.0, _phone.height / 3, _phone.height * 2 / 3]) {
      final third = Rect.fromLTWH(
        -9,
        top,
        _phone.width + 18,
        _phone.height / 3,
      );
      expect(_places(field).where(third.contains).length, greaterThan(4));
    }
  });

  test('only a real change makes new lists, and quietly', () {
    final field = _field();
    final sprites = field.sprites;
    _run(field, 1);
    field.resize(_phone, flakes: 28, pixelRatio: 2.75);
    expect(field.sprites, same(sprites));

    field
      ..addListener(() => fail('a painter may be resizing it'))
      ..resize(_phone, flakes: 15, pixelRatio: 2.75);
    expect(field.sprites.count, inInclusiveRange(14, 16));
    expect(field.sprites.opacity(0), greaterThan(0.4), reason: 'no flicker');
  });

  test('no time and a very long time both leave them on the screen', () {
    final field = _field()..step(0);
    final before = _places(field);
    field.step(0);
    expect(_places(field), before);
    field.step(1e6, lean: -9);
    for (final place in _places(field)) {
      expect(place.dx, inInclusiveRange(-4.1, _phone.width + 4.1));
      expect(place.dy, inInclusiveRange(-4.1, _phone.height + 4.1));
    }
  });
}
