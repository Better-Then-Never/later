// The snow on a bar: it grows to its full shape and stops, a finger or a
// leaning phone takes it off, and none of it vanishes on the way: what
// leaves the bar flies off as crumbs.
import 'dart:math';
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_crumbs.dart';
import 'package:later/features/snow/engine/snow_drift.dart';

import 'sprite_reader.dart';

const _highest = SnowDrift.highest;

/// How far above the snow it still claims a finger: the highest wave reaches
/// 22 dp with it.
const _above = _highest < 22 ? 22 - _highest : 0;
const _width = 380.0;
const _radius = 30.0;

/// Remembers every crumb thrown into it.
class _Crumbs extends SnowCrumbs {
  final thrown = <({double x, double y, double vx, double vy})>[];

  @override
  void add(double x, double y, double vx, double vy) {
    thrown.add((x: x, y: y, vx: vx, vy: vy));
    super.add(x, y, vx, vy);
  }
}

SnowDrift _drift(SnowCrumbs crumbs, {double snowedFor = 60}) =>
    SnowDrift(crumbs, snowedFor: snowedFor, random: Random(1))
      ..resize(_width, _radius);

/// All of the snow on the bar (dp²).
double _snow(SnowDrift drift) =>
    drift.heights.fold(0.0, (sum, height) => sum + height) * drift.spacing;

double _heightAt(SnowDrift drift, double x) =>
    drift.heights[(x / drift.spacing).round()];

void _run(
  SnowDrift drift,
  double seconds, {
  int perSecond = 60,
  double pull = 0,
}) {
  for (var i = 0; i < (seconds * perSecond).round(); i++) {
    drift.step(1 / perSecond, pull: pull);
  }
}

void _expectSame(SnowDrift a, SnowDrift b, {required double within}) {
  for (var i = 0; i < a.heights.length; i++) {
    expect(a.heights[i], closeTo(b.heights[i], within), reason: 'column $i');
  }
}

void main() {
  test('it claims what is between its top and the bar, and a little above', () {
    final drift = _drift(SnowCrumbs());
    final top = -_heightAt(drift, 190);
    expect(drift.claims(Offset(190, top / 2)), isTrue);
    expect(drift.claims(Offset(190, top - _above + 0.5)), isTrue);
    expect(drift.claims(Offset(190, top - _above - 0.5)), isFalse);
    // The last message of a chat ends 24 dp above the field.
    for (var x = 0.0; x <= _width; x++) {
      expect(drift.claims(Offset(x, -23)), isFalse);
    }
    expect(drift.claims(const Offset(190, 0)), isTrue);
    expect(drift.claims(const Offset(190, 1)), isFalse, reason: 'on the bar');
    // Down with the corner.
    expect(drift.claims(const Offset(9, 5)), isTrue);
    for (final x in [-10.0, _width + 10]) {
      expect(drift.claims(Offset(x, -5)), isFalse, reason: 'beside the bar');
    }
    final notLaidOut = SnowDrift(SnowCrumbs(), snowedFor: 60);
    expect(notLaidOut.claims(Offset.zero), isFalse);
  });

  test('it claims as much where it was swept or has yet to fall', () {
    final full = _drift(SnowCrumbs());
    final bare = _drift(SnowCrumbs(), snowedFor: 0);
    final swept = _drift(SnowCrumbs())
      ..sweep(const Offset(100, -6), const Offset(280, -6));
    expect(_heightAt(swept, 190), lessThan(1));
    for (var y = -30.0; y < 5; y++) {
      final place = Offset(190, y);
      expect(bare.claims(place), full.claims(place), reason: 'bare at $y');
      expect(swept.claims(place), full.claims(place), reason: 'swept at $y');
    }
  });

  group('growing', () {
    test('from a bare bar to the full shape in half a minute, then rest', () {
      final drift = _drift(SnowCrumbs(), snowedFor: 0);
      expect(_snow(drift), 0);
      _run(drift, 5);
      final early = _snow(drift);
      _run(drift, 25);
      final full = _snow(drift);
      expect(early, inInclusiveRange(full * 0.5, full * 0.65));
      _expectSame(drift, _drift(SnowCrumbs()), within: 0.2);

      _run(drift, 10);
      expect(drift.step(1), double.infinity);
      expect(_snow(drift), closeTo(full, full * 0.01));
    });

    test('the full shape is wavy, on average four fifths of the highest', () {
      for (var seed = 0; seed < 20; seed++) {
        final drift = SnowDrift(
          SnowCrumbs(),
          snowedFor: 60,
          random: Random(seed),
        )..resize(_width, _radius);
        final flat = [
          for (final (i, height) in drift.heights.indexed)
            if (drift.edge[i] == 0) height,
        ];
        final average = flat.reduce((a, b) => a + b) / flat.length;
        expect(flat.reduce(max), lessThanOrEqualTo(_highest));
        expect(flat.reduce(max) - flat.reduce(min), greaterThan(_highest / 7));
        expect(average, inInclusiveRange(_highest * 0.72, _highest * 0.86));
        expect(drift.heights.first, 0, reason: 'round towards the end');
        expect(drift.heights.last, 0, reason: 'round towards the end');
      }
    });

    test('30 steps a second grow as much as 60', () {
      final smooth = _drift(SnowCrumbs(), snowedFor: 0);
      final slow = _drift(SnowCrumbs(), snowedFor: 0);
      _run(smooth, 8);
      _run(slow, 8, perSecond: 30);
      _expectSame(smooth, slow, within: 0.2);
    });

    test('it steps rarely once little is missing, and says when', () {
      final drift = _drift(SnowCrumbs(), snowedFor: 0);
      var painted = 0;
      drift.addListener(() => painted++);
      var seconds = 0.0;
      var steps = 0;
      var wait = drift.step(0);
      while (wait.isFinite && steps < 1000) {
        // A clock never comes early, only up to a refresh late.
        final dt = wait + 1 / 120;
        wait = drift.step(dt);
        seconds += dt;
        steps++;
      }
      expect(seconds, inInclusiveRange(25, 40));
      expect(steps, lessThan(_highest * 10), reason: 'a tenth of a dp each');
      expect(painted, steps, reason: 'none for nothing');
      _expectSame(drift, _drift(SnowCrumbs()), within: 0.2);
    });

    test('a bar that appears later has the snow it would have by then', () {
      final watched = _drift(SnowCrumbs(), snowedFor: 0);
      _run(watched, 6);
      _expectSame(watched, _drift(SnowCrumbs(), snowedFor: 6), within: 0.2);
    });
  });

  group('sweeping', () {
    test('a finger along the bar leaves a thin line; the rest are crumbs', () {
      final crumbs = _Crumbs();
      final drift = _drift(crumbs);
      final before = _snow(drift);
      for (var x = 40.0; x < 340; x += 12) {
        drift.sweep(Offset(x, -5), Offset(x + 12, -5), speed: 720);
      }
      for (var x = 60.0; x <= 320; x += 20) {
        expect(_heightAt(drift, x), inExclusiveRange(0.3, 1));
      }
      // Nothing is lost but what is too little for another crumb.
      final lost = before - _snow(drift);
      final rest = lost - crumbs.thrown.length * SnowDrift.crumb;
      expect(rest, inInclusiveRange(-1e-6, SnowDrift.crumb));
      for (final crumb in crumbs.thrown) {
        // About the way the finger went, and up.
        expect(crumb.vx, inInclusiveRange(75, 165));
        expect(crumb.vy, lessThan(0));
        expect(crumb.x, inInclusiveRange(10, 370));
        expect(crumb.y, inInclusiveRange(-_highest, _radius));
      }
    });

    test('all the snow on any bar can be in the air at once', () {
      // A button in a chat, its text field, and the navbar of a phone and of a
      // tablet.
      for (final (width, radius) in [
        (52.0, 26.0),
        (266.0, 25.0),
        (398.0, 34.0),
        (768.0, 34.0),
      ]) {
        for (var seed = 0; seed < 20; seed++) {
          final crumbs = _Crumbs()..resize(Size(width, 68), pixelRatio: 1);
          SnowDrift(crumbs, snowedFor: 60, random: Random(seed))
            ..resize(width, radius)
            ..sweep(const Offset(0, -5), Offset(width, -5));
          final room = crumbs.sprites.count;
          expect(crumbs.thrown.length, inInclusiveRange(room ~/ 4, room));
        }
      }
    });

    test('crumbs fly up over the snow, on a button as on a bar', () {
      for (final (width, radius) in [(380.0, 30.0), (52.0, 26.0)]) {
        final tops = <double>[];
        for (var seed = 0; seed < 10; seed++) {
          final crumbs = _Crumbs()..resize(Size(width, 68), pixelRatio: 1);
          final drift = SnowDrift(crumbs, snowedFor: 60, random: Random(seed))
            ..resize(width, radius);
          final high = _heightAt(drift, width / 2);
          drift.sweep(const Offset(0, -5), Offset(width, -5), speed: 300);
          final top = List.filled(crumbs.thrown.length, 0.0);
          for (var step = 0; crumbs.areFlying && step < 300; step++) {
            crumbs.step(1 / 60);
            for (var i = 0; i < top.length; i++) {
              top[i] = max(top[i], -crumbs.sprites.middle(i).dy / high);
            }
          }
          tops.addAll(top);
        }
        tops.sort();
        // As in the snow this is modelled on: most about as high as the snow lay, some
        // half as high again, none much higher.
        expect(tops[tops.length ~/ 2], inInclusiveRange(0.75, 1.3));
        expect(tops[tops.length * 9 ~/ 10], inInclusiveRange(1.25, 1.8));
        expect(tops.last, lessThan(2.5));
      }
    });

    test('the walls it leaves are smooth', () {
      final drift = _drift(SnowCrumbs())
        ..sweep(const Offset(150, -5), const Offset(230, -5));
      for (var i = 1; i < drift.heights.length; i++) {
        final step = (drift.heights[i] - drift.heights[i - 1]).abs();
        if (drift.edge[i] == 0) expect(step, lessThan(_highest / 5));
      }
    });

    test('a finger held still takes nothing more', () {
      const place = Offset(190, -5);
      final drift = _drift(SnowCrumbs());
      expect(drift.sweep(place, place), isTrue);
      final after = _snow(drift);
      expect(drift.sweep(place, place), isFalse);
      expect(_snow(drift), after);
    });

    test('one quick swipe clears the way between its two ends', () {
      final drift = _drift(SnowCrumbs());
      expect(drift.sweep(const Offset(60, -60), const Offset(300, -4)), isTrue);
      expect(
        _heightAt(drift, 60),
        greaterThan(_highest / 2),
        reason: 'passed high above',
      );
      expect(_heightAt(drift, 290), lessThan(1), reason: 'came down to it');
    });

    test('a finger above the snow or on the bar leaves it alone', () {
      final drift = _drift(SnowCrumbs());
      final before = _snow(drift);
      for (final y in [-_highest - 30, 12.0, 34.0]) {
        expect(drift.sweep(Offset(50, y), Offset(330, y)), isFalse);
      }
      expect(_snow(drift), before);
      expect(
        drift.sweep(const Offset(50, 8), const Offset(330, 8)),
        isTrue,
        reason: 'just under the edge it is still in the snow',
      );
    });

    test('a finger on the rounded end sweeps what hangs there', () {
      const place = Offset(6, 15);
      final drift = _drift(SnowCrumbs());
      expect(_heightAt(drift, 6), greaterThan(5));
      expect(drift.sweep(place, place), isTrue);
      expect(_heightAt(drift, 6), lessThan(1));
    });

    group('a finger that is on the bar as much as in the snow,', () {
      /// The share that is left of every column, by its distance from [x].
      List<({double away, double share})> left(
        SnowDrift drift,
        List<double> before,
        double x,
      ) => [
        for (var i = 0; i < before.length; i++)
          if (before[i] > 1.5)
            (away: i * drift.spacing - x, share: drift.heights[i] / before[i]),
      ];

      /// Nothing stands out: the farther from [x], the more is left.
      void expectNoHat(SnowDrift drift, List<double> before, double x) {
        final columns = left(drift, before, x);
        for (final a in columns) {
          for (final b in columns) {
            if (a.away * b.away < 0 || a.away.abs() > b.away.abs()) continue;
            expect(a.share, lessThan(b.share + 0.06), reason: '$a and $b');
          }
        }
      }

      for (final (bar, width, radius) in [
        ('a small button', 48.0, 24.0),
        ('a button', 52.0, 26.0),
        ('the text field', 266.0, 25.0),
        ('the navbar', _width, _radius),
      ]) {
        test('takes of $bar all within its reach or nothing', () {
          for (var y = -8.0; y <= radius + 12; y++) {
            for (final x in [width / 2, 40.0, 26.0, 14.0, 5.0, 1.0, -6.0]) {
              final drift = SnowDrift(
                SnowCrumbs(),
                snowedFor: 60,
                random: Random(1),
              )..resize(width, radius);
              final before = [...drift.heights];
              final swept = drift.sweep(Offset(x, y), Offset(x, y));
              expectNoHat(drift, before, x);
              // Low enough it is on the bar, wherever that is touched.
              if (y > radius) expect(swept, isFalse, reason: 'at $x, $y');
            }
          }
        });
      }

      test('leaves smooth walls on a button at any speed', () {
        for (final (from, to) in const [
          (Offset(26, -40), Offset(26, 30)),
          (Offset(4, -40), Offset(40, 30)),
          (Offset(-30, -20), Offset(60, 24)),
          (Offset(-40, 13), Offset(90, 13)),
          (Offset(26, 14), Offset(70, 14)),
        ]) {
          for (final events in [70, 20, 6, 3]) {
            final drift = SnowDrift(
              SnowCrumbs(),
              snowedFor: 60,
              random: Random(1),
            )..resize(52, 26);
            for (var i = 0; i < events; i++) {
              drift.sweep(
                Offset.lerp(from, to, i / events)!,
                Offset.lerp(from, to, (i + 1) / events)!,
              );
            }
            for (var i = 3; i < drift.heights.length - 2; i++) {
              final step = drift.heights[i] - drift.heights[i - 1];
              expect(step.abs(), lessThan(2.5), reason: '$from to $to');
            }
          }
        }
      });
    });

    test('a flick straight up takes as much as a slow drag', () {
      double takenIn(int events) {
        final drift = _drift(SnowCrumbs());
        final before = _heightAt(drift, 190);
        const from = Offset(190, 60);
        const to = Offset(190, -80);
        for (var i = 0; i < events; i++) {
          drift.sweep(
            Offset.lerp(from, to, i / events)!,
            Offset.lerp(from, to, (i + 1) / events)!,
          );
        }
        return before - _heightAt(drift, 190);
      }

      expect(takenIn(70), greaterThan(5));
      expect(takenIn(1), closeTo(takenIn(70), 0.5));
    });

    test('swept snow grows back', () {
      final drift = _drift(SnowCrumbs())
        ..sweep(const Offset(100, -5), const Offset(280, -5));
      _run(drift, 30);
      _expectSame(drift, _drift(SnowCrumbs()), within: 0.2);
    });
  });

  group('sliding', () {
    for (final (side, pull) in [('right', 0.7), ('left', -0.7)]) {
      test('all of it pours off the low end on the $side', () {
        final crumbs = _Crumbs();
        final drift = _drift(crumbs);
        final before = _snow(drift);
        _run(drift, 0.5, pull: pull);
        final (high, low) = pull > 0 ? (60.0, 300.0) : (320.0, 80.0);
        expect(_heightAt(drift, high), 0, reason: 'the high end is bare');
        expect(
          _heightAt(drift, low),
          greaterThan(_highest / 2),
          reason: 'in one piece',
        );

        _run(drift, 1, pull: pull);
        expect(_snow(drift), 0);
        expect(drift.step(1 / 60, pull: pull), double.infinity);

        final rest = before - crumbs.thrown.length * SnowDrift.crumb;
        expect(rest, inInclusiveRange(-1e-6, SnowDrift.crumb));
        for (final crumb in crumbs.thrown) {
          expect(crumb.vx.sign, pull.sign);
          expect((crumb.x - _width / 2).sign, pull.sign);
        }
      });
    }

    test('what fell off does not come back when the phone turns', () {
      final crumbs = _Crumbs();
      final drift = _drift(crumbs)
        ..sweep(const Offset(150, -5), const Offset(200, -5));
      final before = _snow(drift);
      final swept = crumbs.thrown.length;
      var last = before;
      for (var i = 0; i < 300; i++) {
        drift.step(1 / 60, pull: i ~/ 24 % 2 == 0 ? 0.7 : -0.9);
        expect(_snow(drift), lessThan(last + 5));
        last = _snow(drift);
      }
      expect(last, 0);
      final fallen = (crumbs.thrown.length - swept) * SnowDrift.crumb;
      expect(
        before - fallen,
        inInclusiveRange(-SnowDrift.crumb, SnowDrift.crumb),
      );
    });

    test('what a finger takes from sliding snow stays gone', () {
      final drift = _drift(SnowCrumbs());
      _run(drift, 0.3, pull: 0.7);
      drift
        ..sweep(const Offset(150, -5), const Offset(250, -5))
        ..step(1 / 60, pull: 0.7);
      expect(_heightAt(drift, 200), lessThan(1));
      expect(_heightAt(drift, 320), greaterThan(_highest / 2));
    });

    test('it never stands higher than the bar can hold', () {
      final drift = _drift(SnowCrumbs());
      for (var i = 0; i < 90; i++) {
        drift.step(1 / 60, pull: 0.5);
        for (final (j, height) in drift.heights.indexed) {
          expect(height, inInclusiveRange(0, _highest));
          if (drift.edge[j] > 15) expect(height, lessThan(_highest * 0.9));
        }
      }
    });

    test('30 steps a second clear the bar as soon as 60', () {
      double secondsToClear(int perSecond) {
        final drift = _drift(SnowCrumbs());
        var steps = 0;
        while (drift.step(1 / perSecond, pull: 0.7).isFinite && steps < 1000) {
          steps++;
        }
        return steps / perSecond;
      }

      expect(secondsToClear(60), inInclusiveRange(0.9, 1.4));
      expect(secondsToClear(30), closeTo(secondsToClear(60), 0.06));
    });

    test('upright again it stops soon and grows back', () {
      final drift = _drift(SnowCrumbs());
      _run(drift, 0.6, pull: 0.7);
      final left = _snow(drift);
      _run(drift, 0.6);
      expect(_snow(drift), greaterThan(left * 0.3), reason: 'some stays');

      final before = drift.heights.toList();
      _run(drift, 40);
      for (final (i, height) in drift.heights.indexed) {
        expect(height, greaterThanOrEqualTo(before[i]), reason: 'column $i');
      }
      expect(_snow(drift), greaterThan(_snow(_drift(SnowCrumbs())) * 0.98));
      expect(drift.step(1), double.infinity);
    });
  });

  test('snow that slid higher than usual breaks without a cliff', () {
    final usual = _drift(SnowCrumbs()).heights;
    final drift = _drift(SnowCrumbs());
    _run(drift, 0.4, pull: 0.7);
    _run(drift, 0.6);
    // Where it stands highest above its usual shape.
    var rim = 40;
    for (var i = 40; i < 110; i++) {
      final above = drift.heights[i] - usual[i];
      if (above > drift.heights[rim] - usual[rim]) rim = i;
    }
    final before = drift.heights[rim];
    expect(before, greaterThan(usual[rim] + 2));
    // A finger that only just reaches it.
    final place = Offset(rim * drift.spacing + 25, -5);
    expect(drift.sweep(place, place), isTrue);
    expect(drift.heights[rim], closeTo(before, 0.3));
  });

  test('on a round button lies a round cap, lower than on a bar', () {
    for (var seed = 0; seed < 20; seed++) {
      final drift = SnowDrift(SnowCrumbs(), snowedFor: 60, random: Random(seed))
        ..resize(52, 26);
      final heights = drift.heights;
      expect(heights.reduce(max), inInclusiveRange(7, 12));
      expect([heights.first, heights.last], [0, 0]);
      // No peak where the shoulders from both sides meet.
      for (var i = heights.length ~/ 3; i < heights.length * 2 / 3; i++) {
        final bend = heights[i - 1] + heights[i + 1] - 2 * heights[i];
        expect(bend, greaterThan(-0.4), reason: 'column $i');
      }
    }
  });

  group('a limit', () {
    const limit = _highest * 0.6;

    test('makes it lower, not flatter, and is kept', () {
      final usual = _drift(SnowCrumbs()).heights;
      final drift = _drift(SnowCrumbs());
      expect(drift.resize(_width, _radius, limit: limit), isTrue);
      expect(drift.resize(_width, _radius, limit: limit), isFalse);
      void expectLow() {
        for (final (i, height) in drift.heights.indexed) {
          expect(height, closeTo(usual[i] * 0.6, 0.2), reason: 'column $i');
        }
      }

      expectLow();
      expect(drift.step(60), double.infinity, reason: 'no room to grow');
      drift.sweep(const Offset(100, -5), const Offset(280, -5));
      _run(drift, 40);
      expectLow();
      for (var i = 0; i < 60; i++) {
        drift.step(1 / 60, pull: 0.5);
        expect(drift.heights.reduce(max), lessThanOrEqualTo(limit));
      }
    });

    test('has the snow grow back slowly once it is gone', () {
      final drift = _drift(SnowCrumbs())..resize(_width, _radius, limit: limit);
      final before = _snow(drift);
      expect(drift.resize(_width, _radius), isTrue);
      expect(_snow(drift), closeTo(before, 0.001));
      _run(drift, 30);
      _expectSame(drift, _drift(SnowCrumbs()), within: 0.2);
    });

    test('leaves lower snow as it is', () {
      final drift = _drift(SnowCrumbs(), snowedFor: 2);
      final before = _snow(drift);
      drift.resize(_width, _radius, limit: limit);
      expect(_snow(drift), closeTo(before, 0.001));
    });

    test('makes the place it claims smaller', () {
      final drift = _drift(SnowCrumbs())..resize(_width, _radius, limit: limit);
      expect(drift.claims(const Offset(190, -limit / 2)), isTrue);
      for (var x = 0.0; x <= _width; x++) {
        expect(drift.claims(Offset(x, -limit - _above - 0.5)), isFalse);
      }
    });
  });

  group('any bar, any time', () {
    test('a new width leaves the snow where it lies', () {
      final drift = _drift(SnowCrumbs())
        ..sweep(const Offset(100, -5), const Offset(140, -5));
      final hole = _heightAt(drift, 120);
      final heap = _heightAt(drift, 200);
      drift
        ..addListener(() => fail('a painter may be resizing it'))
        ..resize(320, _radius);
      expect(_heightAt(drift, 120), closeTo(hole, 0.5));
      expect(_heightAt(drift, 200), closeTo(heap, 0.5));
      expect(drift.heights.last, 0);
      drift.resize(_width, _radius);
      expect(_heightAt(drift, 200), closeTo(heap, 0.5));
      expect(_heightAt(drift, 340), 0, reason: 'new room is bare');
    });

    test('new room fills slowly, however long the bar had been full', () {
      final drift = _drift(SnowCrumbs())
        ..step(60)
        ..resize(_width + 60, _radius)
        ..step(1 / 60);
      expect(_heightAt(drift, _width + 20), lessThan(0.1));
      expect(_heightAt(drift, 200), greaterThan(_highest / 2));
    });

    test('a new width in the middle of a slide loses nothing', () {
      final drift = _drift(SnowCrumbs());
      _run(drift, 0.3, pull: 0.7);
      drift
        ..resize(_width - 10, _radius)
        ..step(1 / 60, pull: 0.7);
      expect(_heightAt(drift, 200), greaterThan(_highest / 2));
    });

    test('changing the width again and again never piles it up', () {
      final drift = _drift(SnowCrumbs());
      for (var i = 0; i < 20; i++) {
        drift.resize(i.isEven ? 330 : _width, _radius);
        _run(drift, 5);
      }
      _run(drift, 40);
      _expectSame(drift, _drift(SnowCrumbs()), within: 0.2);
    });

    test('tiny bars, square corners and odd times give no nonsense', () {
      for (final (width, radius) in [
        (0.0, 0.0),
        (0.4, 30.0),
        (1.0, 0.0),
        (2.0, 1.0),
        (7.0, 30.0),
        (380.0, 0.0),
      ]) {
        final drift = SnowDrift(SnowCrumbs(), random: Random(1))
          ..resize(width, radius);
        for (final dt in [0.0, 1 / 60, 0.0, 5.0, 1e6]) {
          for (final pull in [0.0, 1.0, 0.0, -1.0]) {
            expect(drift.step(dt, pull: pull), isNot(isNaN));
            drift.sweep(Offset(width / 2, 0), Offset(width, -9), speed: 1e9);
            for (final height in drift.heights) {
              expect(height, inInclusiveRange(0, SnowDrift.highest));
            }
            for (final edge in drift.edge) {
              expect(edge, inInclusiveRange(0, 30));
            }
          }
        }
      }
    });

    test('before its first size it has nothing to do', () {
      final drift = SnowDrift(SnowCrumbs());
      expect(drift.step(1 / 60), double.infinity);
      expect(drift.step(1 / 60, pull: 1), double.infinity);
      expect(drift.sweep(Offset.zero, const Offset(100, 0)), isFalse);
      drift.resize(_width, _radius);
      _run(drift, 1);
      expect(_snow(drift), greaterThan(0));
    });
  });
}
