import 'dart:math' as math;

/// A latitude/longitude pair, independent of Firestore and Google Maps types.
class GeoPosition {
  const GeoPosition(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// A real place: in range, finite, and not 0,0 (what a failed location
  /// fix looks like; the rules reject it too) (F-18).
  bool get isValid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180 &&
      !(latitude.abs() < 1e-4 && longitude.abs() < 1e-4);

  /// Rounded to two decimals (about a kilometre), for approximate places.
  GeoPosition get approximate => GeoPosition(
    (latitude * 100).roundToDouble() / 100,
    (longitude * 100).roundToDouble() / 100,
  );

  /// A point picked at random inside the cell [approximate] rounds to, for
  /// an approximate capsule: rounded, every capsule made from one place
  /// landed on the very same point (owner, 3 Dec). The point is uniform
  /// over the cell and does not depend on where in it the true place is, so
  /// many capsules averaged give away no more than the rounding already
  /// does (a random offset around the true place would average back to it).
  /// Kept a hair inside the cell's edges, so it rounds back to the same
  /// cell.
  GeoPosition randomInCell(math.Random random) {
    final cell = approximate;
    double pick(double middle, double limit) =>
        (middle + (random.nextDouble() - 0.5) * _cellInside).clamp(
          -limit,
          limit,
        );
    return GeoPosition(pick(cell.latitude, 90), pick(cell.longitude, 180));
  }

  /// The cell's side in degrees (0.01) less a hair.
  static const _cellInside = 0.0099;

  /// Great-circle distance in metres (haversine).
  double distanceTo(GeoPosition other) {
    const earthRadius = 6371000.0;
    final dLat = _rad(other.latitude - latitude);
    final dLng = _rad(other.longitude - longitude);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(latitude)) *
            math.cos(_rad(other.latitude)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _rad(double deg) => deg * math.pi / 180;

  @override
  bool operator ==(Object other) =>
      other is GeoPosition &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPosition($latitude, $longitude)';
}
