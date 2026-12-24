// When it snows, what runs for it, and that nothing at all runs while nobody
// can see the snow.
import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_bank.dart';
import 'package:later/features/snow/engine/snow_drift.dart';
import 'package:later/features/snow/engine/snow_quality.dart';
import 'package:later/features/snow/engine/snow_tilt.dart';
import 'package:later/features/snow/engine/snow_weather.dart';
import 'package:later/features/snow/snow.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../snow_test_kit.dart';
import 'sprite_reader.dart';

/// Finds the frames late when told to.
class _Quality extends SnowQuality {
  @override
  SnowLevel level = SnowLevel.full;
  SnowLevel? next;
  int restarts = 0;
  int judged = 0;

  @override
  void restart() => restarts++;

  @override
  bool judge(List<FrameTiming> frames) {
    judged += frames.length;
    final changed = next != null && next != level;
    level = next ?? level;
    return changed;
  }
}

final _frame = FrameTiming(
  vsyncStart: 0,
  buildStart: 0,
  buildFinish: 0,
  rasterStart: 0,
  rasterFinish: 0,
  rasterFinishWallTime: 0,
);

/// What the sensor feels with the phone leaning [degrees] to the right.
AccelerometerEvent _leaning(double degrees) => AccelerometerEvent(
  -9.81 * sin(degrees * pi / 180),
  9.81 * cos(degrees * pi / 180),
  0,
  DateTime(2026, 12, 24),
);

typedef _Running = ({bool clock, bool sensor, bool timings, bool fingers});
const _Running _all = (clock: true, sensor: true, timings: true, fingers: true);
const _Running _nothing = (
  clock: false,
  sensor: false,
  timings: false,
  fingers: false,
);

void main() {
  late DateTime now;
  late SnowSettings settings;
  late StreamController<AccelerometerEvent> sensor;
  late _Quality quality;
  late SnowWeather weather;

  /// Steps of the clock, counted by a part of the snow that never rests.
  late int steps;
  late int otherRoutes;

  int routes() => GestureBinding.instance.pointerRouter.debugGlobalRouteCount;

  void update({bool motionReduced = false, bool isHidden = false}) =>
      weather.update(
        settings,
        motionReduced: motionReduced,
        isHidden: isHidden,
        screen: const Size(400, 800),
        pixelRatio: 1,
      );

  /// Snow on a bar 380 dp wide, whose top left corner is that of the screen.
  SnowBank addBar() {
    final bank = weather.addBank((onScreen) => onScreen);
    bank.drift.resize(380, 30);
    bank.crumbs.resize(const Size(380, 68), pixelRatio: 1);
    return bank;
  }

  Future<_Running> running(WidgetTester tester) async {
    final (stepsBefore, judgedBefore) = (steps, quality.judged);
    await letSnow(tester, 0.5);
    tester.platformDispatcher.onReportTimings!([_frame]);
    return (
      clock: steps > stepsBefore,
      sensor: sensor.hasListener,
      timings: quality.judged > judgedBefore,
      fingers: routes() > otherRoutes,
    );
  }

  void lean(double degrees) {
    for (var i = 0; i < 60; i++) {
      sensor.add(_leaning(degrees));
    }
  }

  setUp(() async {
    now = DateTime(2026, 12, 24);
    settings = await snowSettings(now: () => now);
    sensor = StreamController.broadcast(sync: true);
    quality = _Quality();
    steps = 0;
    otherRoutes = routes();
    weather = SnowWeather(
      tilt: SnowTilt(events: sensor.stream),
      quality: quality,
    );
  });

  tearDown(() => sensor.close());

  /// A test that throws its [weather] away at the end. A tear-down would be
  /// too late: by then the test has failed over the timer of a clock that
  /// still runs.
  void testWeather(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        try {
          await body(tester);
        } finally {
          weather.dispose();
        }
      });

  /// Counts the steps from now on.
  void watchClock() {
    weather.clock.add((_) {
      steps++;
      return 0;
    });
  }

  group('runs only what is needed', () {
    testWeather('the fingers are watched while there is a bar', (tester) async {
      watchClock();
      update();
      expect((await running(tester)).fingers, isFalse);
      final one = addBar();
      final two = addBar();
      expect((await running(tester)).fingers, isTrue);
      weather.removeBank(one);
      expect((await running(tester)).fingers, isTrue);
      weather.removeBank(two);
      expect((await running(tester)).fingers, isFalse);
    });

    testWeather('the sensor only for snow that follows the phone', (
      tester,
    ) async {
      watchClock();
      update();
      expect((await running(tester)).sensor, isFalse);
      unawaited(settings.setReactsToMovement(true));
      update();
      expect((await running(tester)).sensor, isTrue);
      unawaited(settings.setReactsToMovement(false));
      update();
      expect((await running(tester)).sensor, isFalse);
    });

    testWeather('the frame timings only for the amount Auto', (tester) async {
      watchClock();
      update();
      expect((await running(tester)).timings, isTrue);
      unawaited(settings.setAmount(SnowAmount.normal));
      update();
      expect((await running(tester)).timings, isFalse);
    });

    testWeather('no frame timings without a quality control', (tester) async {
      weather.dispose();
      weather = SnowWeather();
      watchClock();
      update();
      expect((await running(tester)).timings, isFalse);
      expect(weather.flakes.sprites.count, SnowLevel.full.flakes);
    });
  });

  group('nothing runs', () {
    final reasons = <(String, {void Function() stop, void Function() goOn})>[
      (
        'under a pause',
        stop: () => weather.pause('camera'),
        goOn: () => weather.resume('camera'),
      ),
      (
        'in the background',
        stop: () => update(isHidden: true),
        goOn: () => update(),
      ),
      (
        'with reduced motion',
        stop: () => update(motionReduced: true),
        goOn: () => update(),
      ),
      (
        'out of season',
        stop: () {
          now = DateTime(2027, 3);
          update();
        },
        goOn: () {
          now = DateTime(2027, 12);
          update();
        },
      ),
      (
        'when switched off',
        stop: () {
          unawaited(settings.setEnabled(false));
          update();
        },
        goOn: () {
          unawaited(settings.setEnabled(true));
          update();
        },
      ),
    ];
    for (final (name, :stop, :goOn) in reasons) {
      testWeather(name, (tester) async {
        watchClock();
        unawaited(settings.setReactsToMovement(true));
        update();
        addBar();
        expect(await running(tester), _all);

        stop();
        // The flakes may take a moment to fade.
        await letSnow(tester, 0.6);
        expect(await running(tester), _nothing);

        goOn();
        expect(await running(tester), _all);
      });
    }

    testWeather('after it was disposed', (tester) async {
      watchClock();
      unawaited(settings.setReactsToMovement(true));
      update();
      weather.removeBank(addBar());
      addBar();
      expect(await running(tester), _all);
      final disposed = weather;
      // For the end of the test.
      weather = SnowWeather();
      disposed.dispose();
      expect(await running(tester), _nothing);
    });

    testWeather('while one of two pauses lasts', (tester) async {
      watchClock();
      update();
      weather
        ..pause('camera')
        ..pause('another page')
        ..resume('camera');
      await letSnow(tester, 0.6);
      expect(await running(tester), _nothing);
      weather.resume('another page');
      expect((await running(tester)).clock, isTrue);
    });

    testWeather('and in the background at once, without a last step', (
      tester,
    ) async {
      watchClock();
      update();
      await letSnow(tester, 1);
      final before = steps;
      update(isHidden: true);
      await letSnow(tester, 1);
      expect(steps, before);
    });
  });

  testWeather('the flakes fade out and in again', (tester) async {
    watchClock();
    update();
    await letSnow(tester, 1);
    double opacity() => weather.flakes.sprites.opacity(0);
    final full = opacity();
    weather.pause('camera');
    await letSnow(tester, 0.25);
    expect(opacity(), inExclusiveRange(full * 0.2, full * 0.8));
    expect(weather.flakes.isGone, isFalse);
    await letSnow(tester, 0.35);
    expect(weather.flakes.isGone, isTrue);

    weather.resume('camera');
    await letSnow(tester, 0.25);
    expect(opacity(), inExclusiveRange(full * 0.2, full * 0.8));
    await letSnow(tester, 0.35);
    expect(opacity(), full);
  });

  testWeather('settings count at once and do not start the snow anew', (
    tester,
  ) async {
    watchClock();
    update();
    final bank = addBar();
    await letSnow(tester, 10);
    final flakes = weather.flakes;
    final lying = snowIn(bank.drift);

    /// How far the first flake falls in a tenth of a second.
    Future<double> fall() async {
      final before = flakes.sprites.middle(0).dy;
      await letSnow(tester, 0.1);
      return flakes.sprites.middle(0).dy - before;
    }

    final place = flakes.sprites.middle(0);
    expect(flakes.sprites.count, SnowLevel.full.flakes);
    unawaited(settings.setAmount(SnowAmount.heavy));
    update();
    expect(flakes.sprites.count, SnowAmount.heavy.flakes);
    expect(flakes.sprites.middle(0), place);

    final normal = await fall();
    unawaited(settings.setSpeed(SnowSpeed.brisk));
    update();
    expect(await fall(), closeTo(normal * SnowSpeed.brisk.factor, 0.01));
    expect(snowIn(bank.drift), greaterThanOrEqualTo(lying));
  });

  testWeather('the flakes fall aslant while the phone leans', (tester) async {
    watchClock();
    unawaited(settings.setReactsToMovement(true));
    update();
    await letSnow(tester, 1);

    /// How far the flakes get to the right in a second, on average.
    Future<double> drifted() async {
      final sprites = weather.flakes.sprites;
      final before = [
        for (var i = 0; i < sprites.count; i++) sprites.middle(i).dx,
      ];
      await letSnow(tester, 1);
      var sum = 0.0;
      for (var i = 0; i < sprites.count; i++) {
        // Out at one edge, in at the other.
        sum += (sprites.middle(i).dx - before[i] + 600) % 408 - 192;
      }
      return sum / sprites.count;
    }

    expect(await drifted(), closeTo(0, 5));
    lean(40);
    expect(await drifted(), greaterThan(15));
  });

  group('the amount Auto', () {
    void report(WidgetTester tester, SnowLevel level) {
      quality.next = level;
      tester.platformDispatcher.onReportTimings!([_frame]);
    }

    testWeather('goes down when frames come late', (tester) async {
      watchClock();
      update();
      report(tester, SnowLevel.fewer);
      expect(weather.flakes.sprites.count, SnowLevel.fewer.flakes);
      expect(weather.clock.stepsPerSecond, SnowLevel.fewer.stepsPerSecond);
      report(tester, SnowLevel.slower);
      expect(weather.clock.stepsPerSecond, SnowLevel.slower.stepsPerSecond);
      report(tester, SnowLevel.driftsOnly);
      await letSnow(tester, 0.6);
      expect(weather.flakes.isGone, isTrue);
    });

    testWeather('a chosen amount stays, however late the frames', (
      tester,
    ) async {
      watchClock();
      update();
      report(tester, SnowLevel.slower);
      unawaited(settings.setAmount(SnowAmount.normal));
      update();
      expect(weather.flakes.sprites.count, SnowAmount.normal.flakes);
      expect(weather.clock.stepsPerSecond, SnowLevel.full.stepsPerSecond);
    });

    testWeather('is judged anew after a return to the app', (tester) async {
      watchClock();
      update();
      expect(quality.restarts, 1);
      // Any other change leaves the judging alone.
      update();
      expect(quality.restarts, 1);
      update(isHidden: true);
      update();
      expect(quality.restarts, 2);
    });
  });

  group('a bar that appears', () {
    testWeather('right after the start is bare', (tester) async {
      watchClock();
      update();
      expect(snowIn(addBar().drift), 0);
    });

    testWeather('later has the snow it would have by then', (tester) async {
      watchClock();
      update();
      final first = addBar();
      await letSnow(tester, 40);
      // No two drifts have the same waves.
      final lying = snowIn(first.drift);
      expect(snowIn(addBar().drift), closeTo(lying, lying * 0.1));
    });

    testWeather('is bare again after the snow was switched off', (
      tester,
    ) async {
      watchClock();
      update();
      await letSnow(tester, 40);
      unawaited(settings.setEnabled(false));
      update();
      unawaited(settings.setEnabled(true));
      update();
      expect(snowIn(addBar().drift), 0);
    });

    testWeather('has no snow that would slide off at once', (tester) async {
      watchClock();
      unawaited(settings.setReactsToMovement(true));
      update();
      await letSnow(tester, 40);
      lean(20);
      expect(snowIn(addBar().drift), greaterThan(1000));
      lean(60);
      expect(snowIn(addBar().drift), 0);
    });
  });

  group('snow at rest', () {
    /// Only a full drift: nothing falls, so the clock sleeps.
    Future<SnowBank> fullDrift(WidgetTester tester) async {
      quality.level = SnowLevel.driftsOnly;
      unawaited(settings.setReactsToMovement(true));
      update();
      final bank = addBar();
      weather.clock.add((_) {
        steps++;
        return double.infinity;
      });
      await letSnow(tester, 60);
      steps = 0;
      await letSnow(tester, 60);
      return bank;
    }

    testWeather('takes no steps', (tester) async {
      await fullDrift(tester);
      expect(steps, 0);
    });

    testWeather('grows without waking the clock for every bit', (tester) async {
      quality.level = SnowLevel.driftsOnly;
      update();
      weather.clock.add((_) {
        steps++;
        return double.infinity;
      });
      final bank = addBar();
      await letSnow(tester, 60);
      expect(snowIn(bank.drift), greaterThan(3000));
      // A tenth of a dp each, not thirty a second.
      expect(steps, lessThan(SnowDrift.highest * 10));
    });

    testWeather('has several bars grow in the same frames', (tester) async {
      quality.level = SnowLevel.driftsOnly;
      update();
      weather.clock.add((_) {
        steps++;
        return double.infinity;
      });
      Future<int> stepsToFull(List<double> widths) async {
        final banks = [
          for (final width in widths)
            weather.addBank((_) => null)..drift.resize(width, 26),
        ];
        for (final bank in banks) {
          bank.drift.sweep(Offset.zero, const Offset(400, 0));
        }
        steps = 0;
        for (var i = 0; i < 40 * 60; i++) {
          await tester.pump(const Duration(microseconds: 16667));
        }
        banks.forEach(weather.removeBank);
        return steps;
      }

      final one = await stepsToFull([266]);
      expect(one, greaterThan(100));
      // On their own the caps would add more than half.
      expect(await stepsToFull([52, 266, 52]), lessThan(one * 1.25));
    });

    testWeather('wakes under a finger', (tester) async {
      final bank = await fullDrift(tester);
      final finger = await tester.startGesture(const Offset(190, 0));
      await tester.pump();
      expect(steps, 1);
      expect(bank.crumbs.areFlying, isTrue);
      await letSnow(tester, 3);
      expect(bank.crumbs.areFlying, isFalse);
      await finger.up();

      // Touches elsewhere are none of its business.
      await letSnow(tester, 60);
      steps = 0;
      final other = await tester.startGesture(const Offset(190, 200));
      await other.moveTo(const Offset(190, 400));
      await other.up();
      await letSnow(tester, 1);
      expect(steps, 0);
    });

    testWeather('wakes when an amount is chosen', (tester) async {
      await fullDrift(tester);
      expect(weather.flakes.isGone, isTrue);
      unawaited(settings.setAmount(SnowAmount.light));
      update();
      await letSnow(tester, 1);
      expect(weather.flakes.isGone, isFalse);
      expect(weather.flakes.sprites.opacity(0), greaterThan(0.4));
    });

    testWeather('wakes when the phone leans', (tester) async {
      final bank = await fullDrift(tester);
      lean(60);
      await letSnow(tester, 3);
      expect(snowIn(bank.drift), 0);

      // It grows again once the phone is held upright.
      lean(0);
      await letSnow(tester, 10);
      expect(snowIn(bank.drift), greaterThan(1000));
    });
  });

  testWeather('a mistake in the snow does not reach the touches of the app', (
    tester,
  ) async {
    watchClock();
    update();
    weather.addBank((_) => throw StateError('no such bar'));
    final seen = <PointerEvent>[];
    final router = GestureBinding.instance.pointerRouter
      ..addGlobalRoute(seen.add);
    addTearDown(() => router.removeGlobalRoute(seen.add));
    await tester.tapAt(const Offset(190, 0));
    expect(tester.takeException(), isStateError);
    expect(seen.whereType<PointerDownEvent>(), hasLength(1));
    expect(seen.whereType<PointerUpEvent>(), hasLength(1));
  });
}
