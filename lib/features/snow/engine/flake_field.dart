import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';

import 'sprite_batch.dart';

/// The falling flakes: small specks at three depths, the near ones bigger,
/// faster and brighter. Each rocks and sways slowly at its own pace, like a
/// falling leaf, but never turns over: its shadow stays below.
///
/// The numbers are measured on the recording this snow is modelled on. Only
/// the flakes are a little bigger and brighter: that one has dark pages.
/// Painters draw [sprites] until the field [isGone], and repaint when it
/// notifies. A resting clock has to be woken after [resize] and after a change
/// of [visible].
class FlakeField extends ChangeNotifier {
  FlakeField({math.Random? random}) {
    final dice = random ?? math.Random();
    for (var i = 0; i < _most; i++) {
      _x[i] = dice.nextDouble();
      _y[i] = dice.nextDouble();
      // The depths take turns: an even mix, however many are shown.
      _near[i] = (i % 3 + dice.nextDouble()) / 3;
      _phase[i] = dice.nextDouble() * 2 * math.pi;
      _pace[i] = 0.35 + 0.4 * dice.nextDouble();
    }
  }

  /// The atlas these sprites need: [kinds] different specks, each [largest]
  /// dp across, in cells of [cell] dp.
  static const int kinds = 8;
  static const double largest = 5;
  static const double cell = 12;

  /// No screen gets more flakes than this.
  static const int _most = 160;

  /// A phone's screen (dp²): the size that amounts of flakes are given for.
  static const double _phone = 320000;

  /// Seconds to fade in or out.
  static const double _fade = 0.5;

  /// The flakes follow the phone's lean until they fall diagonally, easing
  /// into it (s).
  static const double _mostLean = math.pi / 4;
  static const double _leanEase = 0.25;

  // Where each flake is, as a share of the way across and down: a new size
  // needs no new flakes.
  final _x = Float64List(_most);
  final _y = Float64List(_most);

  /// 0 the farthest, 1 the nearest.
  final _near = Float64List(_most);

  /// How far each is in its sway to and fro (radians), and how fast that goes
  /// (radians a second).
  final _phase = Float64List(_most);
  final _pace = Float64List(_most);

  Size _size = Size.zero;
  double _lean = 0;

  /// How many are wanted while [visible], and how far they are faded in.
  int _count = 0;
  double _shown = 0;

  SpriteBatch get sprites => _sprites;
  SpriteBatch _sprites = SpriteBatch(
    0,
    cell: cell,
    cells: kinds,
    pixelRatio: 1,
  );

  /// Whether the flakes should be seen. They fade in and out with the next
  /// steps.
  bool visible = false;

  bool get _isWanted => visible && _count > 0;

  /// Faded out, or never there: nothing to draw, no steps to make.
  bool get isGone => !_isWanted && _shown == 0;

  /// Fits the field to a screen of [size]. [flakes] is how many a phone
  /// shows; a bigger screen gets more. Does not notify: a painter may call it.
  void resize(Size size, {required int flakes, required double pixelRatio}) {
    final wanted = flakes * size.width * size.height / _phone;
    _count = math.min(_most, wanted.round());
    // With none wanted, those in the air stay to fade out.
    final count = _count == 0 ? _sprites.count : _count;
    if (size == _size &&
        count == _sprites.count &&
        pixelRatio == _sprites.pixelRatio) {
      return;
    }
    _size = size;
    _sprites = SpriteBatch(
      count,
      cell: cell,
      cells: kinds,
      pixelRatio: pixelRatio,
    );
    _place();
  }

  /// A `SnowStep`. [speed] is 1 at the normal pace; [lean] is how far the
  /// phone leans to the right (radians).
  double step(double dt, {double speed = 1, double lean = 0}) {
    if (isGone) return double.infinity;
    final faded = dt / _fade;
    _shown = (_shown + (_isWanted ? faded : -faded)).clamp(0.0, 1.0);
    _lean +=
        (lean.clamp(-_mostLean, _mostLean) - _lean) *
        (1 - math.exp(-dt / _leanEase));
    final sideways = math.tan(_lean);
    for (var i = 0; i < _sprites.count; i++) {
      final fall = (16 + 18 * _near[i]) * speed * dt;
      _y[i] = (_y[i] + fall / (_size.height + cell)) % 1;
      _x[i] = (_x[i] + fall * sideways / (_size.width + cell)) % 1;
      _phase[i] += _pace[i] * speed * dt;
    }
    _place();
    notifyListeners();
    return isGone ? double.infinity : 0;
  }

  void _place() {
    final width = _size.width + cell;
    final height = _size.height + cell;
    for (var i = 0; i < _sprites.count; i++) {
      final near = _near[i];
      final sway = 9 * math.sin(_phase[i]);
      // Near flakes shift more than far ones: the depth shows as the phone
      // leans.
      final parallax = 60 * near * _lean;
      _sprites
        ..place(
          i,
          // Out at one edge, in at the other, half a cell out of sight.
          (_x[i] * width + sway + parallax) % width - cell / 2,
          _y[i] * height - cell / 2,
          // It leans into the way it drifts.
          0.5 * math.cos(_phase[i]),
          0.55 + 0.45 * near,
        )
        ..fade(i, (0.6 + 0.4 * near) * _shown);
    }
  }
}
