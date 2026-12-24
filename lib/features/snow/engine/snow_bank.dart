import 'dart:math' as math;

import 'package:flutter/gestures.dart';

import 'snow_crumbs.dart';
import 'snow_drift.dart';
import 'snow_tilt.dart';

/// The snow on one bar: its drift, the crumbs that break off, and the fingers
/// that sweep it.
class SnowBank {
  /// [snowedFor]: how long it has been snowing already (s). [toBar] turns a
  /// place on the screen into one on the bar, from its top left corner; null
  /// while the bar is nowhere.
  SnowBank({
    required SnowTilt tilt,
    required Offset? Function(Offset onScreen) toBar,
    double snowedFor = 0,
  }) : _tilt = tilt,
       _toBar = toBar,
       _snowedFor = snowedFor;

  final SnowTilt _tilt;
  final Offset? Function(Offset onScreen) _toBar;
  final double _snowedFor;

  final SnowCrumbs crumbs = SnowCrumbs();
  late final SnowDrift drift = SnowDrift(crumbs, snowedFor: _snowedFor);

  /// Where each finger was last, and when.
  final _fingers = <int, ({Offset place, Duration time})>{};

  /// Another page, a sheet or a dialog is in front, or the bar's tab is
  /// hidden: the snow stays as it is and no finger reaches it. A resting
  /// clock has to be woken when that ends.
  bool get isCovered => _isCovered;
  bool _isCovered = false;
  set isCovered(bool value) {
    _isCovered = value;
    if (value) _fingers.clear();
  }

  /// A `SnowStep`.
  double step(double dt) {
    final wait = isCovered ? double.infinity : drift.step(dt, pull: _tilt.pull);
    // Crumbs in the air land in any case.
    return math.min(wait, crumbs.step(dt));
  }

  /// Whether a finger there is this snow's, and can reach it. Not while the
  /// phone leans: the snow slides off and none grows back, however long
  /// someone reads lying down. And not within [backSwipe] dp of the screen's
  /// left edge.
  bool claims(Offset onScreen, {double backSwipe = 0}) {
    if (isCovered || _tilt.pull != 0) return false;
    final place = _toBar(onScreen);
    final edge = _toBar(Offset.zero);
    if (place == null || edge == null) return false;
    return place.dx - edge.dx >= backSwipe && drift.claims(place);
  }

  /// Follows every finger on the screen, also those that come from somewhere
  /// else. Returns whether this one swept snow away.
  bool touch(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _fingers.remove(event.pointer);
      return false;
    }
    if (isCovered) return false;
    if (event is! PointerDownEvent && event is! PointerMoveEvent) return false;
    final place = _toBar(event.position);
    if (place == null) return false;
    final last = _fingers[event.pointer];
    _fingers[event.pointer] = (place: place, time: event.timeStamp);
    if (last == null) return drift.sweep(place, place);
    final passed =
        (event.timeStamp - last.time).inMicroseconds /
        Duration.microsecondsPerSecond;
    return drift.sweep(
      last.place,
      place,
      speed: passed > 0 ? (place.dx - last.place.dx) / passed : 0,
    );
  }

  void dispose() {
    drift.dispose();
    crumbs.dispose();
  }
}
