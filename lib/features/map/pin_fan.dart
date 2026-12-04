import 'dart:math' as math;

/// One pin to fan: its id and where it stands, in dp at the zoom it is
/// shown at (any origin: only the distances between pins count).
typedef FanPin = ({String id, double x, double y});

/// Pins that stand on (nearly) the same spot, spread on a small ring around
/// it so each one is seen and can be tapped. Four capsules in one place
/// showed as one pin, the others hidden under it, found only by tapping
/// (owner, 3 Dec).
///
/// The spread is in screen space (dp), so it looks the same at every zoom:
/// MapLibre draws it as each pin's icon offset, the Google map as a place
/// moved by that many dp at its zoom. It only moves the pictures: the
/// capsules keep their places.
abstract final class PinFan {
  /// The gap between the tips of neighbouring pins on a ring (dp). The pin
  /// is 48 dp square with transparent sides: at this gap they touch, but
  /// each one is whole enough to see and tap.
  static const spacing = 36.0;

  /// Pins whose tips are closer than this (dp) stand on the same spot. Pins
  /// further apart overlap only partly, and each can still be tapped.
  static const sameSpotDp = 12.0;

  /// The most pins on the first ring; more go on wider rings around it.
  static const firstRing = 8;

  /// The offset (dp; x to the right, y down) of each pin that shares its
  /// spot with others; a pin alone is not in the map. Groups are formed the
  /// way the bubbles are: each pin, in the order of their ids, takes the
  /// ungrouped pins within [sameSpot] of it. Within a group the pins take
  /// the ring's places in the order of their ids, so a pin keeps its place
  /// when the data changes a little.
  static Map<String, (double, double)> offsets(
    Iterable<FanPin> pins, {
    double sameSpot = sameSpotDp,
  }) {
    final sorted = [...pins]..sort((a, b) => a.id.compareTo(b.id));
    final cells = <(int, int), List<int>>{};
    (int, int) cellOf(FanPin p) =>
        ((p.x / sameSpot).floor(), (p.y / sameSpot).floor());
    for (var i = 0; i < sorted.length; i++) {
      (cells[cellOf(sorted[i])] ??= []).add(i);
    }
    final taken = List<bool>.filled(sorted.length, false);
    final out = <String, (double, double)>{};
    for (var i = 0; i < sorted.length; i++) {
      if (taken[i]) continue;
      taken[i] = true;
      final seed = sorted[i];
      final members = [seed];
      final (cx, cy) = cellOf(seed);
      for (var dx = -1; dx <= 1; dx++) {
        for (var dy = -1; dy <= 1; dy++) {
          for (final j in cells[(cx + dx, cy + dy)] ?? const <int>[]) {
            if (taken[j]) continue;
            final o = sorted[j];
            final ex = o.x - seed.x, ey = o.y - seed.y;
            if (ex * ex + ey * ey > sameSpot * sameSpot) continue;
            taken[j] = true;
            members.add(o);
          }
        }
      }
      if (members.length < 2) continue;
      members.sort((a, b) => a.id.compareTo(b.id));
      final places = ring(members.length);
      for (var k = 0; k < members.length; k++) {
        out[members[k].id] = places[k];
      }
    }
    return out;
  }

  /// [count] places around a spot (dp), [spacing] apart: two side by side,
  /// three to [firstRing] on a ring starting at the top, more on rings
  /// further out, each ring as full as its length allows.
  static List<(double, double)> ring(int count) {
    if (count < 2) return const [(0, 0)];
    if (count == 2) {
      return const [(-spacing / 2, 0), (spacing / 2, 0)];
    }
    final out = <(double, double)>[];
    var left = count;
    var radius = _radiusFor(math.min(count, firstRing));
    var first = true;
    while (left > 0) {
      final room = first
          ? math.min(count, firstRing)
          : (2 * math.pi * radius / spacing).floor();
      final here = math.min(left, room);
      for (var k = 0; k < here; k++) {
        final angle = -math.pi / 2 + 2 * math.pi * k / here;
        out.add((radius * math.cos(angle), radius * math.sin(angle)));
      }
      left -= here;
      radius += spacing;
      first = false;
    }
    return out;
  }

  /// The radius at which [n] pins on a ring are [spacing] apart.
  static double _radiusFor(int n) => spacing / (2 * math.sin(math.pi / n));
}
