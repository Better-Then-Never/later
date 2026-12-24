// The heartbeat: an even number of steps a second whatever the display does,
// and none at all while nothing moves. The test framework itself fails a
// test that leaves a timer behind.
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_clock.dart';

/// A clock that stops with the test, even one that fails.
SnowClock _clock(double refreshRate) {
  final clock = SnowClock(refreshRate: () => refreshRate);
  addTearDown(clock.stop);
  return clock;
}

/// Lets [seconds] pass on a display with [rate] refreshes a second.
Future<void> _watch(
  WidgetTester tester,
  double seconds, {
  double rate = 60,
}) async {
  final refresh = Duration(microseconds: (1000000 / rate).round());
  for (var i = 0; i < (seconds * rate).round(); i++) {
    await tester.pump(refresh);
  }
}

void main() {
  test('steps fall on every n-th refresh', () {
    expect(SnowClock.refreshesPerStep(60, 60), 1);
    expect(SnowClock.refreshesPerStep(59.94, 60), 1);
    expect(SnowClock.refreshesPerStep(90, 60), 2);
    expect(SnowClock.refreshesPerStep(120, 60), 2);
    expect(SnowClock.refreshesPerStep(144, 60), 3);
    expect(SnowClock.refreshesPerStep(60.1, 60), 1);
    expect(SnowClock.refreshesPerStep(120.1, 60), 2);
    expect(SnowClock.refreshesPerStep(60, 30), 2);
    expect(SnowClock.refreshesPerStep(120, 30), 4);
    expect(SnowClock.refreshesPerStep(1, 60), 1);
  });

  for (final (display, reported, atMost, perSecond) in [
    (60.0, 60.0, 60, 60),
    (59.94, 59.94, 60, 60),
    (90.0, 90.0, 60, 45),
    (120.0, 120.0, 60, 60),
    (144.0, 144.0, 60, 48),
    (60.0, 60.0, 30, 30),
    (120.0, 120.0, 30, 30),
    // A display that says nothing useful counts as 60 Hz.
    (60.0, 0.0, 60, 60),
    (60.0, double.nan, 60, 60),
  ]) {
    testWidgets('$display Hz, said to be $reported: $perSecond even steps a '
        'second of at most $atMost', (tester) async {
      final times = <double>[];
      final clock = _clock(reported)
        ..stepsPerSecond = atMost
        ..add((dt) {
          times.add(dt);
          return 0;
        })
        ..start();
      await _watch(tester, 2, rate: display);
      clock.stop();
      expect(times.length, closeTo(2 * perSecond, 2));
      for (final dt in times.skip(1)) {
        expect(dt, closeTo(1 / perSecond, 0.001));
      }
    });
  }

  testWidgets('it asks for a frame half a refresh ahead', (tester) async {
    final clock = _clock(120)
      ..add((_) => 0)
      ..start();
    await tester.pump(const Duration(microseconds: 8333));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.binding.delayed(const Duration(milliseconds: 11));
    expect(
      tester.binding.hasScheduledFrame,
      isFalse,
      reason: 'the refresh in between is not ours',
    );
    await tester.binding.delayed(const Duration(milliseconds: 3));
    expect(
      tester.binding.hasScheduledFrame,
      isTrue,
      reason: 'asked for on time it would miss its refresh',
    );
    clock.stop();
  });

  testWidgets('it sleeps as long as every part can wait', (tester) async {
    final slow = <double>[];
    var quick = 0;
    double grow(double dt) {
      slow.add(dt);
      return 0.5;
    }

    double fall(double dt) {
      quick++;
      return 0;
    }

    final clock = _clock(60)
      ..add(grow)
      ..start();
    await _watch(tester, 3);
    expect(slow.length, inInclusiveRange(6, 7));
    expect(slow.skip(1), everyElement(closeTo(0.5, 0.02)));

    // One part in a hurry sets the pace for all.
    clock.add(fall);
    await _watch(tester, 1);
    expect(quick, closeTo(60, 2));

    clock.remove(fall);
    await _watch(tester, 1);
    slow.clear();
    await _watch(tester, 3);
    expect(slow.length, inInclusiveRange(5, 7));
    clock.stop();
  });

  testWidgets('at rest there is no timer and no frame until woken', (
    tester,
  ) async {
    final times = <double>[];
    var isResting = false;
    final clock = _clock(60)
      ..add((dt) {
        times.add(dt);
        return isResting ? double.infinity : 0;
      })
      ..start();
    await _watch(tester, 1);
    isResting = true;
    await _watch(tester, 1);
    final before = times.length;
    expect(tester.binding.hasScheduledFrame, isFalse);
    await _watch(tester, 5);
    expect(times.length, before);

    isResting = false;
    clock
      ..wake()
      ..wake();
    await _watch(tester, 1);
    expect(times.length - before, closeTo(60, 2));
    expect(times[before], 0, reason: 'the rest does not count as snowing');
    clock.stop();
  });

  testWidgets('waking it, or a new part, cuts a long wait short', (
    tester,
  ) async {
    const refresh = Duration(microseconds: 16667);
    var steps = 0;
    final clock = _clock(60)
      ..add((_) {
        steps++;
        return 5;
      })
      ..start();
    await _watch(tester, 1);
    expect(steps, 1);
    clock.wake();
    await tester.pump(refresh);
    expect(steps, 2);
    clock.add((_) => double.infinity);
    await tester.pump(refresh);
    expect(steps, 3);
    await _watch(tester, 1);
    expect(steps, 3);
    clock.stop();
  });

  testWidgets('a part added at rest starts it again', (tester) async {
    var steps = 0;
    final clock = _clock(60)..start();
    await _watch(tester, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    clock.add((_) {
      steps++;
      return 0;
    });
    await _watch(tester, 1);
    expect(steps, closeTo(60, 2));
    clock.stop();
  });

  testWidgets('waking a running clock does not speed it up', (tester) async {
    var steps = 0;
    final clock = _clock(120)
      ..add((_) {
        steps++;
        return 0;
      })
      ..start();
    for (var i = 0; i < 240; i++) {
      clock
        ..wake()
        ..start();
      await tester.pump(const Duration(microseconds: 8333));
    }
    clock.stop();
    expect(steps, closeTo(120, 2));
  });

  testWidgets('after a stall the snow goes on from where it was', (
    tester,
  ) async {
    final times = <double>[];
    final clock = _clock(60)
      ..add((dt) {
        times.add(dt);
        return 0;
      })
      ..start();
    await _watch(tester, 0.5);
    times.clear();
    await tester.pump(const Duration(seconds: 3));
    clock.stop();
    expect(times.single, lessThanOrEqualTo(0.05));
  });

  testWidgets('stopped it is still, even from inside a step', (tester) async {
    var steps = 0;
    late final SnowClock clock;
    clock = _clock(60)
      ..add((_) {
        if (++steps == 10) clock.stop();
        return 0;
      });
    await _watch(tester, 1);
    expect(steps, 0, reason: 'not started');

    clock.start();
    await _watch(tester, 1);
    expect(steps, 10);
    expect(tester.binding.hasScheduledFrame, isFalse);
    clock.wake();
    await _watch(tester, 1);
    expect(steps, 10, reason: 'only start() starts it');

    clock.start();
    await _watch(tester, 1);
    expect(steps, closeTo(70, 2));
    clock.stop();
  });

  testWidgets('a step may wake the clock: time and pace stay the same', (
    tester,
  ) async {
    final times = <double>[];
    late final SnowClock clock;
    clock = _clock(120)
      ..add((dt) {
        times.add(dt);
        clock.wake();
        return double.infinity;
      })
      ..start();
    await _watch(tester, 1, rate: 120);
    expect(times.length, closeTo(60, 2));
    expect(times.skip(1), everyElement(closeTo(1 / 60, 0.001)));
    clock.stop();
  });

  testWidgets('a part that leaves in its step costs the next no turn', (
    tester,
  ) async {
    var steps = 0;
    final times = <double>[];
    late final SnowClock clock;
    late final SnowStep leaving;
    leaving = (_) {
      if (++steps == 10) clock.remove(leaving);
      return double.infinity;
    };
    clock = _clock(60)
      ..add(leaving)
      ..add((dt) {
        times.add(dt);
        return 0;
      })
      ..start();
    await _watch(tester, 1);
    expect(steps, 10);
    expect(times.length, closeTo(60, 2));
    expect(times.skip(1), everyElement(closeTo(1 / 60, 0.001)));
    clock.stop();
  });

  testWidgets('a part sent away by another is not stepped again', (
    tester,
  ) async {
    var first = 0;
    var second = 0;
    var third = 0;
    double sentAway(double dt) {
      second++;
      return 0;
    }

    late final SnowClock clock;
    clock = _clock(60)
      ..add((_) {
        if (++first == 10) clock.remove(sentAway);
        return 0;
      })
      ..add(sentAway)
      ..add((_) {
        third++;
        return 0;
      })
      ..start();
    await _watch(tester, 1);
    expect(second, 9);
    expect(third, first);
    clock.stop();
  });

  testWidgets('a step that fails stops the snow, but not for good', (
    tester,
  ) async {
    var steps = 0;
    final clock = _clock(60)
      ..add((_) {
        if (++steps == 10) throw StateError('broken');
        return 0;
      })
      ..start();
    await _watch(tester, 1);
    expect(tester.takeException(), isStateError);
    expect(steps, 10);
    clock.wake();
    await _watch(tester, 1);
    expect(steps, closeTo(70, 2));
    clock.stop();
  });

  testWidgets('a step may wake the clock and remove itself', (tester) async {
    var steps = 0;
    late final SnowClock clock;
    late final SnowStep step;
    step = (_) {
      if (++steps < 5) {
        clock.wake();
      } else {
        clock.remove(step);
      }
      return double.infinity;
    };
    clock = _clock(60)
      ..add(step)
      ..start();
    await _watch(tester, 1);
    expect(steps, 5);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
