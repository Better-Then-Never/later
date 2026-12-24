import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'snow_crumbs.dart';

/// The snow lying along the top of a bar: how high it is in each column.
///
/// It grows by itself to a full, wavy shape, breaks where a finger passes
/// ([sweep]) and slides off a bar that leans too far. Only growing adds snow:
/// whatever leaves the drift flies off as [SnowCrumbs].
///
/// Places are in dp from the bar's top left corner, y down. Column `i` stands
/// at `i * spacing`; its snow reaches from [edge]`[i]` up by [heights]`[i]`.
/// Painters read these lists and repaint when the drift notifies. A resting
/// clock has to be woken after [resize] and [sweep]: there is room to grow.
class SnowDrift extends ChangeNotifier {
  /// [snowedFor]: how long it has been snowing already (s). The bar starts
  /// with the snow it would have by then.
  SnowDrift(this._crumbs, {double snowedFor = 0, math.Random? random})
    : _snowedFor = snowedFor,
      _dice = random ?? math.Random();

  final SnowCrumbs _crumbs;
  final double _snowedFor;
  final math.Random _dice;

  /// The most snow a column can hold (dp); the waves leave about four fifths
  /// of it on average. The owner chose it to look as in the video. It covers a
  /// little of what stands above the bars, such as the lowest few dp of a card
  /// over the navbar. Where that has to stay readable, [resize] takes a limit.
  static const double highest = 20;

  /// No higher than this share of the bar's width: on a round button lies a
  /// cap, not a tall hat.
  static const double _share = 0.22;

  /// The snow's ends rise over this much longer a way than the bar's corners
  /// (dp), but no farther than to its middle: round shoulders instead of a
  /// lid.
  static const double _shoulder = 12;

  /// Every so many seconds the snow gains two thirds of what it misses:
  /// quickly at first, then slower, until it is full after about 30.
  static const double _pace = 6;

  /// Between two columns (dp), about.
  static const double _column = 3;

  /// Growth nobody sees (dp): not worth a repaint.
  static const double _unseen = 0.1;

  /// How far around itself a finger clears (dp), and what it leaves there.
  static const double _finger = 26;
  static const double _thinLine = 0.6;

  /// A finger this far below the bar's edge (dp) is on the bar, not in the
  /// snow: tapping a button leaves the snow alone.
  static const double _onBar = 10;

  /// By how much a fingertip may miss the snow (dp). Only a little: the last
  /// message of a chat ends 24 dp above the field, and swipes there are its.
  static const double _nearMiss = highest < 22 ? 22 - highest : 0;

  /// Snow that makes one crumb (dp²).
  @visibleForTesting
  static const double crumb = 70;

  /// How high a finger tosses crumbs at most, as a share of the snow's own
  /// height. With the drag of the air it comes to a quarter less.
  static const double _tossed = 1.6;

  /// How fast sliding snow gains speed on a bar standing upright (dp/s²), and
  /// how soon it stops once the bar is level again (s).
  static const double _slip = 800;
  static const double _stop = 0.1;

  double _width = 0;
  double _radius = 0;
  double _limit = 0;

  double get spacing => _spacing;
  double _spacing = 0;

  Float64List get heights => _heights;
  Float64List _heights = Float64List(0);

  /// How far below its top the bar's edge lies: 0 but at the rounded ends.
  Float64List get edge => _edge;
  Float64List _edge = Float64List(0);

  /// How far to the right all slides together have carried the snow (dp): the
  /// grain in it goes along.
  double get carried => _carried;
  double _carried = 0;

  /// What each column can hold, and what it grows to.
  Float64List _room = Float64List(0);
  Float64List _full = Float64List(0);

  /// Where the waves of the full shape begin: no two drifts look alike.
  late final double _longWave = _dice.nextDouble() * 2 * math.pi;
  late final double _shortWave = _dice.nextDouble() * 2 * math.pi;

  /// Seconds of growth that do not show yet.
  double _waited = 0;

  /// The slide that is going on: its speed (dp/s), how far it got (dp), and
  /// the snow as it lay before.
  double _speed = 0;
  double _slid = 0;
  Float64List _unslid = Float64List(0);

  /// Snow that left the drift but is too little for a crumb yet (dp²).
  double _loose = 0;

  /// Fits the drift to a bar [width] dp wide with corners of [radius], where
  /// the snow may lie up to [limit] dp high. The snow stays where it lies: what
  /// is above a new limit is gone, what a wider bar adds is bare. Returns
  /// whether that changed anything. Does not notify: a painter may call it.
  bool resize(double width, double radius, {double limit = highest}) {
    if (width <= 0) return false;
    if (width == _width && radius == _radius && limit == _limit) return false;
    _width = width;
    _radius = radius;
    _limit = limit;
    final before = _heights;
    final spacingBefore = _spacing;
    final count = math.max(2, (width / _column).round() + 1);
    _spacing = width / (count - 1);
    _heights = Float64List(count);
    _edge = Float64List(count);
    _room = Float64List(count);
    _full = Float64List(count);
    _unslid = Float64List(count);
    final corner = math.max(1.0, math.min(radius, width / 2));
    final shoulder = math.min(corner + _shoulder, math.max(corner, width / 2));
    final top = math.min(limit, width * _share);
    for (var i = 0; i < count; i++) {
      final x = i * _spacing;
      final inwards = math.min(x, width - x);
      // A long and a short wave, at most 1 together.
      final wave =
          0.81 +
          0.12 * math.sin(x / 24 + _longWave) +
          0.07 * math.sin(x / 10.5 + _shortWave);
      _edge[i] = corner * (1 - _arc(inwards / corner));
      _room[i] = top * _arc(inwards / shoulder);
      _full[i] = _room[i] * wave;
      _heights[i] = before.isEmpty
          ? _full[i] * (1 - _missingAfter(_snowedFor))
          : math.min(_full[i], _at(before, x / spacingBefore));
    }
    _waited = 0;
    _slid = 0;
    return true;
  }

  /// A `SnowStep`. [pull] is how hard a leaning bar pulls its snow along: 1
  /// all the way to the right, -1 to the left, 0 while the snow holds.
  double step(double dt, {double pull = 0}) {
    if (pull != 0 && _heights.every((height) => height == 0)) {
      _speed = 0;
      return double.infinity;
    }
    if (pull == 0 && _speed == 0) return _grow(dt);
    final before = _speed;
    if (pull != 0) {
      _speed += pull * _slip * dt;
    } else {
      _speed = before.abs() < 4 ? 0 : before * math.exp(-dt / _stop);
    }
    _slide((before + _speed) / 2 * dt);
    return 0;
  }

  /// Whether a finger at [place] is the snow's: where it lies once full, be
  /// it swept bare just now. People wipe back and forth.
  bool claims(Offset place) {
    if (place.dx < 0 || place.dx > _width || _heights.isEmpty) return false;
    final i = (place.dx / _spacing).round();
    return place.dy <= _edge[i] && place.dy >= _edge[i] - _full[i] - _nearMiss;
  }

  /// A finger went [from] one place [to] another, [speed] dp a second to the
  /// right. Returns whether it touched any snow.
  bool sweep(Offset from, Offset to, {double speed = 0}) {
    if (_heights.isEmpty) return false;
    // As if it rested at every column it passed: it leaves the same however
    // fast it goes.
    final stops = ((to.dx - from.dx).abs() / _spacing).ceil();
    var swept = false;
    for (var i = 0; i <= stops; i++) {
      final place = stops == 0 ? to : Offset.lerp(from, to, i / stops)!;
      swept |= _clearRound(place, speed);
    }
    if (swept) _changed();
    return swept;
  }

  /// Takes the snow round a [finger], as smooth walls: all of it or none.
  bool _clearRound(Offset finger, double speed) {
    // On the bar or not is judged by the edge under the finger, or by where
    // the outermost snow lies. Judged column by column, a tap on a round
    // button would take the snow's low ends and leave its middle standing.
    final under = math.min(finger.dx / _spacing, _edge.length - 2.0);
    if (finger.dy > _at(_edge, math.max(1.0, under)) + _onBar) return false;
    final first = math.max(0, ((finger.dx - _finger) / _spacing).ceil());
    final last = math.min(
      _heights.length - 1,
      ((finger.dx + _finger) / _spacing).floor(),
    );
    var swept = false;
    for (var i = first; i <= last; i++) {
      // Down to the finger's lower side. The walls reach up to full snow, not
      // to what is left of it: a finger held still takes nothing more.
      final floor = math.max(_thinLine, _edge[i] - finger.dy - _finger);
      final away = (i * _spacing - finger.dx).abs() / _finger;
      final wall = away * away * (3 - 2 * away);
      final top = math.max(_full[i], _heights[i]);
      final stays = floor + (top - floor) * wall;
      if (_heights[i] <= stays) continue;
      _shed((_heights[i] - stays) * _spacing, () => _toss(i, top, speed));
      _heights[i] = stays;
      swept = true;
    }
    return swept;
  }

  /// The share of its full height a bare column still misses after [seconds].
  static double _missingAfter(double seconds) => math.exp(-seconds / _pace);

  /// Seconds until a column that misses [missing] dp gains enough to see.
  static double _untilSeen(double missing) =>
      missing < _unseen ? double.infinity : _unseen / missing * _pace;

  double _grow(double dt) {
    _waited += dt;
    var missing = 0.0;
    for (var i = 0; i < _heights.length; i++) {
      missing = math.max(missing, _full[i] - _heights[i]);
    }
    // Also if it is due before another step as long as this one: so the
    // drifts on several bars grow in the same frames while the clock sleeps.
    if (_waited + dt / 2 >= _untilSeen(missing)) {
      final left = _missingAfter(_waited);
      for (var i = 0; i < _heights.length; i++) {
        final gap = _full[i] - _heights[i];
        if (gap > 0) _heights[i] = _full[i] - gap * left;
      }
      missing *= left;
      _changed();
    }
    return _untilSeen(missing) - _waited;
  }

  /// Slides all of the snow by [distance], in one piece. What the low end has
  /// no room for falls off there.
  void _slide(double distance) {
    // Each step moves the snow as it lay before the slide: moving it on from
    // step to step would wear its shape down. Turning back is a new slide,
    // or what fell off would return.
    if (_slid * distance <= 0) {
      _unslid.setAll(0, _heights);
      _slid = 0;
    }
    final slid = _slid + distance;
    var gone = 0.0;
    for (var i = 0; i < _heights.length; i++) {
      final stays = math.min(_room[i], _at(_unslid, i - slid / _spacing));
      gone += _heights[i] - stays;
      _heights[i] = stays;
    }
    // From somewhere over the rounded corner.
    final fromEnd = _dice.nextDouble() * math.min(_radius, _width / 2);
    final x = distance > 0 ? _width - fromEnd : fromEnd;
    final end = (x / _spacing).round();
    _shed(gone * _spacing, () => _drop(end, distance.sign));
    _changed();
    _slid = slid;
    _carried += distance;
  }

  /// [amount] of snow (dp²) leaves the drift: [throwOne] for every crumb it
  /// makes. Too little for a crumb waits for more.
  void _shed(double amount, void Function() throwOne) {
    _loose += amount;
    while (_loose >= crumb) {
      _loose -= crumb;
      throwOne();
    }
  }

  /// A finger tosses a crumb out of column [i], [height] dp high when full: up
  /// to a little higher than that, and along at a sixth of the finger's
  /// [speed].
  void _toss(int i, double height, double speed) => _crumbs.add(
    i * _spacing,
    _edge[i] - height * _dice.nextDouble(),
    (speed / 6).clamp(-150.0, 150.0) + 90 * (_dice.nextDouble() - 0.5),
    -SnowCrumbs.speedToRise(height * _tossed * _dice.nextDouble()),
  );

  /// A crumb falls off the end of sliding snow, outwards to the right or, with
  /// [side] -1, to the left.
  void _drop(int i, double side) => _crumbs.add(
    i * _spacing,
    _edge[i] - _heights[i] * _dice.nextDouble(),
    30 * side + 60 * (_dice.nextDouble() - 0.5),
    30 - 70 * _dice.nextDouble(),
  );

  /// The snow lies differently: it grows, or slides, on from this shape.
  void _changed() {
    _waited = 0;
    _slid = 0;
    notifyListeners();
  }

  /// A quarter circle, from 0 at its foot to 1 on top, [way] of the way in.
  static double _arc(double way) {
    final left = 1 - way.clamp(0.0, 1.0);
    return math.sqrt(1 - left * left);
  }

  /// The height at [place], between two columns; nothing past the ends.
  static double _at(Float64List heights, double place) {
    final i = place.floor();
    final left = i >= 0 && i < heights.length ? heights[i] : 0.0;
    final right = i >= -1 && i < heights.length - 1 ? heights[i + 1] : 0.0;
    return left + (right - left) * (place - i);
  }
}
