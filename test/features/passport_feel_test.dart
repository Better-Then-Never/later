// The Passport's light follows the phone's tilt (docs/passport/SPEC.md,
// "Tilt"): still in the hand it stays in the middle, tilted it glides to a
// side and no further.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/passport/passport_feel.dart';
import 'package:sensors_plus/sensors_plus.dart';

AccelerometerEvent _tilted(double x) =>
    AccelerometerEvent(x, 9.6, 1, DateTime(2026));

void main() {
  test('the light glides with the tilt and stops at the edge', () async {
    final events = StreamController<AccelerometerEvent>();
    final tilt = PassportTilt(events: events.stream)..start();
    expect(tilt.sheen.value, 0.5);

    // A trembling hand moves nothing to speak of.
    events.add(_tilted(0.05));
    await Future<void>.delayed(Duration.zero);
    expect(tilt.sheen.value, closeTo(0.5, 0.01));

    // Tilted to the right (about 10°): it glides, not jumps.
    events.add(_tilted(1.7));
    await Future<void>.delayed(Duration.zero);
    final first = tilt.sheen.value;
    expect(first, lessThan(0.5));
    expect(first, greaterThan(0.4), reason: 'eased, not at once');
    for (var i = 0; i < 80; i++) {
      events.add(_tilted(1.7));
    }
    await Future<void>.delayed(Duration.zero);
    expect(tilt.sheen.value, closeTo(0, 0.02));

    // Far past 10° it stays at the edge.
    for (var i = 0; i < 80; i++) {
      events.add(_tilted(-9));
    }
    await Future<void>.delayed(Duration.zero);
    expect(tilt.sheen.value, 1);

    await events.close();
    tilt.dispose();
  });

  test('without a sensor the light stays where it is', () async {
    final events = StreamController<AccelerometerEvent>();
    final tilt = PassportTilt(events: events.stream)..start();
    events.addError(StateError('no sensor'));
    await Future<void>.delayed(Duration.zero);
    expect(tilt.sheen.value, 0.5);
    await events.close();
    tilt.dispose();
  });

  test('in a test the stamp is silent and nothing throws', () async {
    final sounds = PassportSounds();
    await sounds.prepare();
    await sounds.thud();
    sounds.dispose();
  });
}
