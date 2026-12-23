import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_tilt.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// What the sensor feels with the phone upright and leaning [degrees] to the
/// right.
AccelerometerEvent _leaning(double degrees) {
  final angle = degrees * pi / 180;
  return AccelerometerEvent(
    -9.81 * sin(angle),
    9.81 * cos(angle),
    0,
    DateTime(2026, 12, 24),
  );
}

void main() {
  late StreamController<AccelerometerEvent> events;
  late SnowTilt tilt;

  setUp(() {
    events = StreamController.broadcast();
    tilt = SnowTilt(events: events.stream)..start();
  });

  tearDown(() async {
    tilt.dispose();
    await events.close();
  });

  Future<void> feel(AccelerometerEvent event, {int times = 60}) async {
    for (var i = 0; i < times; i++) {
      events.add(event);
    }
    await Future<void>.delayed(Duration.zero);
  }

  test('it leans to the side the phone leans to, and glides there', () async {
    expect(tilt.lean, 0);
    await feel(_leaning(20), times: 1);
    expect(tilt.lean, inExclusiveRange(0, 0.1), reason: 'eased, not at once');
    await feel(_leaning(20));
    expect(tilt.lean, closeTo(20 * pi / 180, 0.001));
    await feel(_leaning(-90));
    expect(tilt.lean, closeTo(-pi / 2, 0.01));
  });

  test('flat on a table it is upright, however it lies', () async {
    // atan2 of these two would be a different angle each time.
    for (final (x, y) in [(0.05, -0.04), (-0.06, 0.01), (0.02, 0.0)]) {
      await feel(AccelerometerEvent(x, y, 9.81, DateTime(2026, 12, 24)));
      expect(tilt.lean, closeTo(0, 0.01));
    }
  });

  test('snow holds up to 25 degrees; only passing that is news', () async {
    var told = 0;
    tilt.addListener(() => told++);
    await feel(_leaning(24));
    expect(tilt.pull, 0);
    expect(told, 0);

    await feel(_leaning(40));
    expect(tilt.pull, closeTo(sin(40 * pi / 180), 0.001));
    expect(told, 1);

    await feel(_leaning(0));
    expect(tilt.pull, 0);
    expect(told, 2);

    await feel(_leaning(-40));
    expect(tilt.pull, closeTo(-sin(40 * pi / 180), 0.001));
    expect(told, 3);
  });

  test('one hard shake is not a tilt', () async {
    await feel(
      AccelerometerEvent(-80, 9.81, 0, DateTime(2026, 12, 24)),
      times: 1,
    );
    expect(tilt.pull, 0);
  });

  test('stopped it is upright again and deaf', () async {
    await feel(_leaning(40));
    var told = 0;
    tilt
      ..addListener(() => told++)
      ..stop();
    expect(tilt.lean, 0);
    expect(tilt.pull, 0);
    expect(told, 1);
    expect(events.hasListener, isFalse);

    await feel(_leaning(40));
    expect(tilt.lean, 0);
    tilt.start();
    await feel(_leaning(40));
    expect(tilt.pull, isNot(0));
  });

  test('thrown away it leaves the sensor alone', () {
    final other = SnowTilt(events: events.stream);
    tilt.stop();
    other.start();
    expect(events.hasListener, isTrue);
    other.dispose();
    expect(events.hasListener, isFalse);
  });

  test(
    'a sensor that fails leaves the phone upright, and may return',
    () async {
      await feel(_leaning(40));
      events.addError(StateError('no sensor'));
      await Future<void>.delayed(Duration.zero);
      expect(tilt.lean, 0);
      expect(events.hasListener, isFalse);
      tilt.start();
      expect(events.hasListener, isTrue);
    },
  );

  test('without a sensor, as in a widget test, nothing happens', () {
    final still = SnowTilt()
      ..start()
      ..stop();
    expect(still.lean, 0);
    still.dispose();
  });
}
