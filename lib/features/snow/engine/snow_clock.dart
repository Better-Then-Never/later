import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Moves a part of the snow on by [dt] seconds. Returns how many seconds it
/// can wait for its next step: 0 while it moves, [double.infinity] at rest.
typedef SnowStep = double Function(double dt);

/// The one heartbeat of everything that snows.
///
/// A `Ticker` would wake on every refresh of the display, 120 times a second
/// on many phones. This sleeps on a timer, asks for a single frame when a
/// step is due, and stops altogether once every part is at rest, until
/// [wake].
class SnowClock {
  /// [refreshRate] is the display's unless a test says otherwise. It is asked
  /// before every sleep: it can change while the app runs.
  SnowClock({double Function()? refreshRate})
    : _refreshRate = refreshRate ?? _displayRefreshRate;

  final double Function() _refreshRate;

  /// Replaced, never changed: a step may add and remove parts while the clock
  /// goes through them.
  List<SnowStep> _steps = const [];

  /// How often to step at most: 60, or 30 to spare a slow phone.
  int stepsPerSecond = 60;

  /// A step this much later than planned (s) comes after a stall, such as a
  /// page opening: the snow goes on from where it was and does not jump.
  static const double _stall = 0.05;

  bool _running = false;
  bool _isStepping = false;
  Timer? _timer;
  int? _frame;
  Duration? _last;

  /// How long the parts agreed to wait after the last step.
  double _wait = 0;

  void add(SnowStep step) {
    _steps = [..._steps, step];
    wake();
  }

  /// From now on [step] is not taken any more, not even in this frame.
  void remove(SnowStep step) {
    _steps = [..._steps]..remove(step);
  }

  void start() {
    if (_running) return;
    _running = true;
    wake();
  }

  /// Leaves no timer and no frame behind. Safe to call from a step.
  void stop() {
    _running = false;
    _cancel();
  }

  /// Something changed: step in the next frame, however long the parts meant
  /// to wait. The time waited so far does not count.
  void wake() {
    if (_isStepping) {
      // The next step is planned after this one anyway. Starting over here
      // would lose the time in between: snow that never moves.
      _wait = 0;
      return;
    }
    final isDueAnyway = _frame != null || (_timer != null && _wait == 0);
    if (!_running || isDueAnyway) return;
    _cancel();
    _askForFrame();
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
    if (_frame case final frame?) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
    }
    _frame = null;
    _last = null;
  }

  void _askForFrame() {
    _timer = null;
    _frame = SchedulerBinding.instance.scheduleFrameCallback(_onFrame);
  }

  void _onFrame(Duration now) {
    _frame = null;
    final passed = now - (_last ?? now);
    final dt = (passed.inMicroseconds / Duration.microsecondsPerSecond).clamp(
      0.0,
      _wait + _stall,
    );
    _last = now;
    _wait = double.infinity;
    _isStepping = true;
    try {
      for (final step in _steps) {
        if (!_steps.contains(step)) continue;
        // First the step, then the comparison: it may wake the clock.
        final wait = step(dt);
        _wait = math.min(_wait, wait);
      }
    } finally {
      _isStepping = false;
    }
    // A step may have stopped the clock.
    if (_running && _wait.isFinite) _sleep();
  }

  void _sleep() {
    final reported = _refreshRate();
    // Some devices report 0.
    final rate = reported >= 1 && reported.isFinite ? reported : 60.0;
    final refreshes = math.max(
      refreshesPerStep(rate, stepsPerSecond),
      (_wait * rate).ceil(),
    );
    // Half a refresh early, so that the frame comes with the refresh it is
    // meant for. Asked for on time, it would come with the one after.
    final sleep = (refreshes - 0.5) / rate * Duration.microsecondsPerSecond;
    _timer = Timer(Duration(microseconds: sleep.round()), _askForFrame);
  }

  /// Every how many refreshes of the display to step. Whole refreshes keep
  /// the steps even: 90 Hz gives 45 a second, not an uneven 60. The tenth
  /// forgives displays that say 60.1.
  @visibleForTesting
  static int refreshesPerStep(double refreshRate, int stepsPerSecond) =>
      math.max(1, (refreshRate / stepsPerSecond - 0.1).ceil());

  static double _displayRefreshRate() =>
      SchedulerBinding
          .instance
          .platformDispatcher
          .displays
          .firstOrNull
          ?.refreshRate ??
      0;
}
