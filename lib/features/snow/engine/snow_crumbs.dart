import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'sprite_batch.dart';

/// Crumbs of a broken drift: ovals that fly up a little, fall behind the bar
/// and shrink away just under it.
///
/// Places are in dp from the bar's top left corner, y down. The pool is fixed
/// and used in turn: when more fly than it holds, the oldest give way.
/// Painters draw [sprites] while [areFlying] and repaint when this notifies.
class SnowCrumbs extends ChangeNotifier {
  SnowCrumbs({math.Random? random}) : _dice = random ?? math.Random();

  final math.Random _dice;

  /// The atlas these sprites need: [kinds] different ovals, each [largest]
  /// dp across, in cells of [cell] dp.
  static const int kinds = 6;
  static const double largest = 7;
  static const double cell = 12;

  /// The most that are in the air at once.
  static const int most = 96;

  /// Snow is light: the air lets a crumb fall this fast (dp/s) and no
  /// faster, and brakes any other speed within about [_settle] seconds.
  static const double _fall = 180;
  static const double _settle = 0.5;

  /// How far under the bar the last bit of a crumb gets (dp).
  static const double _shrink = 16;

  final _x = Float64List(most);
  final _y = Float64List(most);
  final _vx = Float64List(most);
  final _vy = Float64List(most);
  final _angle = Float64List(most);

  /// Its share of [largest]; 0: not in the air.
  final _size = Float64List(most);

  int _next = 0;
  double _end = 0;

  bool get areFlying => _flying;
  bool _flying = false;

  SpriteBatch get sprites => _sprites;
  SpriteBatch _sprites = _batch(1);

  static SpriteBatch _batch(double pixelRatio) =>
      SpriteBatch(most, cell: cell, cells: kinds, pixelRatio: pixelRatio);

  void resize(double barHeight, {required double pixelRatio}) {
    _end = barHeight + _shrink;
    if (pixelRatio != _sprites.pixelRatio) _sprites = _batch(pixelRatio);
  }

  /// Throws a crumb from ([x], [y]) at about ([vx], [vy]) dp a second.
  void add(double x, double y, double vx, double vy) {
    final i = _next;
    _next = (i + 1) % most;
    _x[i] = x;
    _y[i] = y;
    _vx[i] = vx + 60 * (_dice.nextDouble() - 0.5);
    _vy[i] = vy - 70 * _dice.nextDouble();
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
    for (var i = 0; i < most; i++) {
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
