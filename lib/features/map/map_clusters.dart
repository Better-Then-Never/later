import 'dart:math' as math;

import '../../data/models/capsule.dart';
import '../../data/models/geo_position.dart';
import 'pin_fan.dart';

/// A latitude/longitude rectangle (the part of the map on screen). [west]
/// may be greater than [east] when it crosses the 180° meridian.
class GeoBounds {
  const GeoBounds({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  final double south;
  final double west;
  final double north;
  final double east;

  double get _width => east >= west ? east - west : east + 360 - west;

  bool contains(GeoPosition p) {
    if (p.latitude < south || p.latitude > north) return false;
    return east >= west
        ? p.longitude >= west && p.longitude <= east
        : p.longitude >= west || p.longitude <= east;
  }

  /// The rectangle grown by [fraction] of its size on every side, so pins
  /// just outside the screen are ready when it pans a little.
  GeoBounds grownBy(double fraction) {
    final dLat = (north - south) * fraction;
    final dLng = math.min(_width * fraction, 180.0);
    double wrap(double lng) => (lng + 540) % 360 - 180;
    return GeoBounds(
      south: math.max(-85, south - dLat),
      north: math.min(85, north + dLat),
      west: wrap(west - dLng),
      east: wrap(east + dLng),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GeoBounds &&
      other.south == south &&
      other.west == west &&
      other.north == north &&
      other.east == east;

  @override
  int get hashCode => Object.hash(south, west, north, east);
}

/// Something the map shows: one capsule's pin, or a numbered bubble for
/// [count] capsules close together.
class MapItem {
  /// [shownAt]: where its pin is drawn when that is not the capsule's own
  /// place (on a ring around a spot it shares with others: PinFan).
  MapItem.pin(Capsule this.capsule, {GeoPosition? shownAt})
    : id = 'capsule:${capsule.id}',
      count = 1,
      bounds = null,
      position = shownAt;

  const MapItem.cluster({
    required this.id,
    required this.count,
    required GeoBounds this.bounds,
    required this.position,
  }) : capsule = null;

  final String id;
  final Capsule? capsule;
  final int count;

  /// Where the bubble's capsules are (a tap zooms to them).
  final GeoBounds? bounds;

  /// A bubble's place; a pin's when it is drawn away from its capsule's.
  final GeoPosition? position;

  bool get isCluster => capsule == null;

  /// Where the marker stands.
  GeoPosition get at => position ?? capsule!.location!;
}

/// Groups the capsules around [view] into what the map shows (F-10, D-19).
///
/// Capsules are bucketed on a grid of [cellPx] map pixels at the floor of
/// [zoom] (the Web Mercator pixels Google Maps draws in, about one dp each):
/// a bucket with one capsule is its pin, a fuller one a numbered bubble at
/// the members' mean position. Only capsules in [view] grown by half its
/// size count, and the grid coarsens until at most [maxItems] remain, so the
/// map never receives more than that many markers. Every marker update runs
/// on Android's main thread, where Flutter's vsync comes from: 1,200 pins at
/// once froze the app for seconds (docs/feel/PERFORMANCE.md).
/// From this zoom level up, every capsule is its own pin.
const pinsOnlyZoom = 19;

List<MapItem> clusterCapsules(
  List<Capsule> capsules, {
  required GeoBounds view,
  required double zoom,
  double cellPx = 64,
  int maxItems = 150,
}) {
  final area = view.grownBy(0.5);
  final inView = [
    for (final c in capsules)
      if (c.location != null && area.contains(c.location!)) c,
  ];
  final z = zoom.floor().clamp(0, 22);
  final scale = 256.0 * math.pow(2, z);
  // Street level: pins only, so capsules in the very same spot can still be
  // reached (a bubble there would only zoom in).
  if (z >= pinsOnlyZoom && inView.length <= maxItems) {
    return _pins(inView, scale);
  }
  var cell = cellPx;
  for (;;) {
    final buckets = <(int, int), List<Capsule>>{};
    for (final c in inView) {
      final p = c.location!;
      final key = (
        (_x(p.longitude, scale) / cell).floor(),
        (_y(p.latitude, scale) / cell).floor(),
      );
      (buckets[key] ??= []).add(c);
    }
    if (buckets.length <= maxItems || cell > 4096) {
      return [
        ..._pins([
          for (final members in buckets.values)
            if (members.length == 1) members.single,
        ], scale),
        for (final members in buckets.values)
          if (members.length > 1) _cluster(members),
      ];
    }
    cell *= 1.5;
  }
}

/// A bubble's id comes from its capsules, not its grid cell: the same
/// capsules make the same bubble at every zoom level, so it stays on the map
/// as it is instead of going and coming back (M-04).
MapItem _cluster(List<Capsule> members) {
  var south = 90.0, north = -90.0, west = 180.0, east = -180.0;
  var lat = 0.0, lng = 0.0;
  for (final c in members) {
    final p = c.location!;
    south = math.min(south, p.latitude);
    north = math.max(north, p.latitude);
    west = math.min(west, p.longitude);
    east = math.max(east, p.longitude);
    lat += p.latitude;
    lng += p.longitude;
  }
  return MapItem.cluster(
    id: 'cluster:${Object.hashAllUnordered(members.map((c) => c.id))}',
    count: members.length,
    bounds: GeoBounds(south: south, west: west, north: north, east: east),
    position: GeoPosition(lat / members.length, lng / members.length),
  );
}

/// Each capsule's pin. Those on a spot they share stand on a ring around it,
/// [PinFan.spacing] dp apart at this zoom ([scale]: the world's width in map
/// pixels, about a dp each), so none hides another; the ring is sized again
/// at the next whole zoom level, as the bubbles are (owner, 3 Dec).
List<MapItem> _pins(List<Capsule> capsules, double scale) {
  final fan = PinFan.offsets([
    for (final c in capsules)
      (
        id: c.id,
        x: _x(c.location!.longitude, scale),
        y: _y(c.location!.latitude, scale),
      ),
  ]);
  return [
    for (final c in capsules)
      if (fan[c.id] case (final dx, final dy))
        MapItem.pin(
          c,
          shownAt: GeoPosition(
            _latitudeOf(_y(c.location!.latitude, scale) + dy, scale),
            _longitudeOf(_x(c.location!.longitude, scale) + dx, scale),
          ),
        )
      else
        MapItem.pin(c),
  ];
}

double _x(double longitude, double scale) => (longitude + 180) / 360 * scale;

double _longitudeOf(double x, double scale) => x / scale * 360 - 180;

double _latitudeOf(double y, double scale) {
  final n = math.pi * (1 - 2 * y / scale);
  return math.atan((math.exp(n) - math.exp(-n)) / 2) * 180 / math.pi;
}

double _y(double latitude, double scale) {
  final s = math.sin(latitude * math.pi / 180).clamp(-0.9999, 0.9999);
  return (0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi)) * scale;
}
