import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';

import 'sprite_batch.dart';

/// Crumbs of a broken drift: ovals that fly up over the bar, fall behind
/// it and shrink away just under it.
///
/// Places are in dp from the bar's top left corner, y down. The pool is as
/// large as the bar needs and used in turn: when more fly than it holds, the
/// oldest give way.
/// Painters draw [sprites] while [areFlying] and repaint when this notifies.
class SnowCrumbs extends ChangeNotifier {
  SnowCrumbs({math.Random? random}) : _dice = random ?? math.Random();

  final math.Random _dice;

  /// The atlas these sprites need: [kinds] different ovals, each [largest]
  /// dp across, in cells of [cell] dp.
  static const int kinds = 6;
  static const double largest = 7;
  static const double cell = 12;

  /// Every so many dp of the bar there is room for one more in the pool:
  /// enough for all the snow on it at once.
  static const double _apart = 4;

  /// Snow is light: the air lets a crumb fall this fast (dp/s) and no
  /// faster, and brakes any other speed within about [_settle] seconds. Both
  /// measured in a recording of the snow in the Claude app, which this one is
  /// modelled on.
  static const double _fall = 180;
  static const double _settle = 0.45;

  /// How fast a crumb has to be thrown (dp/s) to rise about [height] dp.
  static double speedToRise(double height) =>
      math.sqrt(2 * _fall / _settle * height);

  /// How far under the bar the last bit of a crumb gets, and over how much of
  /// that it shrinks (dp): it comes out from behind the bar in full size.
  static const double _reach = 16;
  static const double _shrink = 10;

  Float64List _x = Float64List(0);
  Float64List _y = Float64List(0);
  Float64List _vx = Float64List(0);
  Float64List _vy = Float64List(0);
  Float64List _angle = Float64List(0);

  /// Its share of [largest]; 0: not in the air.
  Float64List _size = Float64List(0);

  int _next = 0;
  double _end = 0;

  bool get areFlying => _flying;
  bool _flying = false;

  SpriteBatch get sprites => _sprites;
  SpriteBatch _sprites = _batch(0, 1);

  static SpriteBatch _batch(int count, double pixelRatio) =>
      SpriteBatch(count, cell: cell, cells: kinds, pixelRatio: pixelRatio);

  /// Fits the pool to [bar]. What is in the air while the bar gets wider or
  /// narrower is gone. Before that there is no bar to fall from.
  void resize(Size bar, {required double pixelRatio}) {
    _end = bar.height + _reach;
    final count = (bar.width / _apart).ceil();
    if (count == _size.length && pixelRatio == _sprites.pixelRatio) return;
    _sprites = _batch(count, pixelRatio);
    if (count == _size.length) return;
    _x = Float64List(count);
    _y = Float64List(count);
    _vx = Float64List(count);
    _vy = Float64List(count);
    _angle = Float64List(count);
    _size = Float64List(count);
    _next = 0;
    _flying = false;
  }

  /// Throws a crumb from ([x], [y]) at ([vx], [vy]) dp a second.
  void add(double x, double y, double vx, double vy) {
    if (_size.isEmpty) return;
    final i = _next;
    _next = (i + 1) % _size.length;
    _x[i] = x;
    _y[i] = y;
    _vx[i] = vx;
    _vy[i] = vy;
    // Only a little: the light comes from above for all of them.
    _angle[i] = _dice.nextDouble() - 0.5;
    _size[i] = 0.7 + 0.3 * _dice.nextDouble();
    _flying = true;
  }

  /// A `SnowStep`.
  double step(double dt) {
    if (!_flying) return double.infinity;
    // Solved, not added up, so any dt gives the same flight.
    final kept = math.exp(-dt / _settle);
    final braking = _settle * (1 - kept);
    _flying = false;
    for (var i = 0; i < _size.length; i++) {
      if (_size[i] == 0) continue;
      _x[i] += _vx[i] * braking;
      _y[i] += _fall * dt + (_vy[i] - _fall) * braking;
      _vx[i] *= kept;
      _vy[i] = _fall + (_vy[i] - _fall) * kept;
      final left = ((_end - _y[i]) / _shrink).clamp(0.0, 1.0);
      if (left == 0) _size[i] = 0;
      _flying |= left > 0;
      _sprites.place(i, _x[i], _y[i], _angle[i], _size[i] * left);
    }
    notifyListeners();
    return _flying ? 0 : double.infinity;
  }
}
