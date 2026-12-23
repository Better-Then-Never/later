import 'dart:math' as math;
import 'dart:ui' show FramePhase, FrameTiming;

import '../../../core/logging/app_logger.dart';

/// How much snow a phone gets when the amount is Auto, the most first.
enum SnowLevel {
  full(flakes: 28, stepsPerSecond: 60),
  fewer(flakes: 15, stepsPerSecond: 60),
  slower(flakes: 15, stepsPerSecond: 30),
  driftsOnly(flakes: 0, stepsPerSecond: 30);

  const SnowLevel({required this.flakes, required this.stepsPerSecond});

  /// Flakes in the air on a phone-sized screen.
  final int flakes;
  final int stepsPerSecond;
}

/// Takes snow away from a phone that draws it late, judging by the frames
/// that phone really drew (`SchedulerBinding.addTimingsCallback`).
///
/// One slow page is no reason: late frames have to go on. The level never
/// goes up again in the same run, or the snow would keep coming and going.
class SnowQuality {
  /// Frames are judged by this many at a time. More late ones than
  /// [_mayBeLate] in [_patience] such windows in a row cost a level.
  static const int _window = 60;
  static const int _mayBeLate = 15;
  static const int _patience = 4;

  /// A frame is late when it keeps a thread busy for this many steps. Not
  /// for one: waiting for the display to take the last frame can fill a step
  /// to the brim on a phone that keeps up.
  static const double _tooLong = 1.2;

  /// A start and a return to the app are busy whatever falls.
  static const Duration _warmUp = Duration(seconds: 3);

  SnowLevel get level => _level;
  SnowLevel _level = SnowLevel.full;

  /// When the first frame since [restart] was drawn (µs).
  int? _since;
  int _frames = 0;
  int _late = 0;
  int _lateWindows = 0;

  /// The app started or came back: gives it time to warm up.
  void restart() {
    _since = null;
    _frames = _late = _lateWindows = 0;
  }

  /// Judges the next [frames]. Returns whether the level went down.
  bool judge(List<FrameTiming> frames) {
    final before = _level;
    for (final frame in frames) {
      final at = frame.timestampInMicroseconds(FramePhase.vsyncStart);
      if (at - (_since ??= at) < _warmUp.inMicroseconds) continue;
      _frames++;
      if (_isLate(frame)) _late++;
      if (_frames == _window) _closeWindow();
    }
    return _level != before;
  }

  bool _isLate(FrameTiming frame) {
    final longest = math.max(
      frame.buildDuration.inMicroseconds,
      frame.rasterDuration.inMicroseconds,
    );
    final step = Duration.microsecondsPerSecond / _level.stepsPerSecond;
    return longest > step * _tooLong;
  }

  void _closeWindow() {
    _lateWindows = _late > _mayBeLate ? _lateWindows + 1 : 0;
    _frames = _late = 0;
    if (_lateWindows < _patience || _level == SnowLevel.values.last) return;
    _lateWindows = 0;
    _level = SnowLevel.values[_level.index + 1];
    AppLogger.info('Snow: frames keep coming late, now ${_level.name}');
  }
}
