import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/logging/app_logger.dart';

/// Widget tests have no sensors, and asking for one there is an error
/// (as in `passport_feel.dart`).
final bool _inTest = Platform.environment.containsKey('FLUTTER_TEST');

/// How far the phone leans to a side, for "React to phone movement".
///
/// Read from the accelerometer, which feels where down is. A gyroscope only
/// feels how fast the phone turns; an angle added up from that drifts away.
/// Without a sensor the phone counts as upright.
///
/// Notifies only when [pull] sets in or lets go: a resting clock has to wake
/// then. [lean] is there to be read at every step.
class SnowTilt extends ChangeNotifier {
  SnowTilt({Stream<AccelerometerEvent>? events}) : _events = events;

  final Stream<AccelerometerEvent>? _events;
  StreamSubscription<AccelerometerEvent>? _subscription;

  static const double _gravity = 9.81;

  /// The share of gravity that snow on a bar withstands: 25 degrees of lean.
  static final double _holds = math.sin(25 * math.pi / 180);

  /// The share of gravity along the screen's width, 1 with the right side
  /// straight down. Flat on a table it is 0, where an angle between the
  /// screen's axes would be noise.
  double _sideways = 0;

  /// The angle to the right (radians).
  double get lean => math.asin(_sideways);

  /// How hard a bar pulls the snow off itself, for `SnowDrift.step`.
  double get pull => _sideways.abs() > _holds ? _sideways : 0;

  void start() {
    if (_subscription != null || (_events == null && _inTest)) return;
    try {
      final events =
          _events ??
          accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval);
      _subscription = events.listen(
        _onEvent,
        onError: (Object e) {
          AppLogger.debug('Snow tilt unavailable: $e');
          stop();
        },
      );
    } catch (e) {
      AppLogger.debug('Snow tilt unavailable: $e');
    }
  }

  void stop() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _tilt(0);
  }

  void _onEvent(AccelerometerEvent event) {
    // The sensor feels what holds the phone up, not what pulls it down.
    final share = (-event.x / _gravity).clamp(-1.0, 1.0);
    // Low-pass: the hand's tremble is not a tilt.
    _tilt(_sideways + (share - _sideways) * 0.2);
  }

  void _tilt(double sideways) {
    final pulled = pull != 0;
    _sideways = sideways;
    if ((pull != 0) != pulled) notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
