import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';

import '../snow_settings.dart';
import 'flake_field.dart';
import 'snow_bank.dart';
import 'snow_clock.dart';
import 'snow_quality.dart';
import 'snow_tilt.dart';

/// The weather in the app: whether it snows, and everything that all snow on
/// the screen shares.
///
/// Whatever could keep a phone busy is switched on and off in one place,
/// [_apply]: the clock's timer, the tilt's sensor, the frame timings for the
/// quality control and the watch on the fingers. None of them runs while no
/// snow can be seen.
class SnowWeather {
  /// Without a [quality] control, "Auto" is always the full amount.
  SnowWeather({SnowTilt? tilt, SnowQuality? quality})
    : tilt = tilt ?? SnowTilt(),
      _quality = quality {
    clock.add(_step);
    this.tilt.addListener(clock.wake);
  }

  final SnowClock clock = SnowClock();
  final FlakeField flakes = FlakeField();
  final SnowTilt tilt;
  final SnowQuality? _quality;
  final _banks = <SnowBank>[];
  final _pauses = <Object>{};

  late SnowSettings _settings;
  Size _screen = Size.zero;
  double _pixelRatio = 1;
  bool _isHidden = false;

  /// Whether there is snow at all, be it paused: in winter, switched on, and
  /// for someone who does not mind the motion.
  bool get isSnowing => _isSnowing;
  bool _isSnowing = false;

  /// For how long it has been snowing (s).
  double _snowedFor = 0;

  bool get _falls => _isSnowing && _pauses.isEmpty;

  bool _judgesFrames = false;

  /// Whether there is snow on a bar that a finger could sweep.
  bool get watchesFingers => _watchesFingers;
  bool _watchesFingers = false;

  /// The host tells what it knows of the app. This is also when the season is
  /// asked: never in between, as a change of it rebuilds the host.
  void update(
    SnowSettings settings, {
    required bool motionReduced,
    required bool isHidden,
    required Size screen,
    required double pixelRatio,
  }) {
    final snows = settings.enabled && settings.inSeason && !motionReduced;
    if (snows && !_isSnowing) _snowedFor = 0;
    _isSnowing = snows;
    _settings = settings;
    _isHidden = isHidden;
    _screen = screen;
    _pixelRatio = pixelRatio;
    _apply();
  }

  /// No snow while [page] is in front, until [resume]. The flakes fade out.
  void pause(Object page) {
    if (_pauses.add(page)) _apply();
  }

  void resume(Object page) {
    if (_pauses.remove(page)) _apply();
  }

  /// Snow for a bar that appears: as much as would lie there by now. None
  /// while the phone leans so far that all of it would pour off at once.
  SnowBank addBank(Offset? Function(Offset onScreen) toBar) {
    final bank = SnowBank(
      tilt: tilt,
      toBar: toBar,
      snowedFor: tilt.pull == 0 ? _snowedFor : 0,
    );
    _banks.add(bank);
    clock.add(bank.step);
    _apply();
    return bank;
  }

  void removeBank(SnowBank bank) {
    _banks.remove(bank);
    clock.remove(bank.step);
    bank.dispose();
    _apply();
  }

  /// Whether a finger there is the snow's: a sideways drag from there is a
  /// sweep. Not in the strip of [backSwipe] dp along the screen's left edge.
  bool claims(Offset onScreen, {double backSwipe = 0}) =>
      _banks.any((bank) => bank.claims(onScreen, backSwipe: backSwipe));

  void dispose() {
    clock.stop();
    _judgeFrames(false);
    _watchFingers(false);
    tilt.dispose();
    flakes.dispose();
  }

  void _apply() {
    final runs = _falls && !_isHidden;
    // Only "Auto" leaves the amount to the phone.
    final quality = _settings.amount == SnowAmount.auto ? _quality : null;
    final level = quality?.level ?? SnowLevel.full;
    clock.stepsPerSecond = level.stepsPerSecond;
    flakes
      ..visible = _falls
      ..resize(
        _screen,
        flakes: _settings.amount.flakes ?? level.flakes,
        pixelRatio: _pixelRatio,
      );
    if (runs && _settings.reactsToMovement) {
      tilt.start();
    } else {
      tilt.stop();
    }
    _judgeFrames(runs && quality != null);
    _watchFingers(runs && _banks.isNotEmpty);
    // Flakes in the air may still have to fade out: [_step] stops the clock
    // after the last one.
    if (runs || (!_isHidden && !flakes.isGone)) {
      clock
        ..start()
        ..wake();
    } else {
      clock.stop();
    }
  }

  double _step(double dt) {
    _snowedFor += dt;
    final wait = flakes.step(
      dt,
      speed: _settings.speed.factor,
      lean: tilt.lean,
    );
    if (!_falls && flakes.isGone) clock.stop();
    return wait;
  }

  void _judgeFrames(bool value) {
    if (value == _judgesFrames) return;
    _judgesFrames = value;
    if (value) {
      _quality?.restart();
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
    } else {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
  }

  void _onTimings(List<FrameTiming> frames) {
    if (_quality?.judge(frames) ?? false) _apply();
  }

  /// A global route sees the touches of the whole app and takes part in none
  /// of them (`SnowGrip` does). Should it ever throw, the router reports that
  /// and goes on.
  void _watchFingers(bool value) {
    if (value == _watchesFingers) return;
    _watchesFingers = value;
    final router = GestureBinding.instance.pointerRouter;
    if (value) {
      router.addGlobalRoute(_onPointer);
    } else {
      router.removeGlobalRoute(_onPointer);
    }
  }

  void _onPointer(PointerEvent event) {
    for (final bank in _banks) {
      if (bank.touch(event)) clock.wake();
    }
  }
}
