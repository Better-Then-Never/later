import '../../data/models/capsule.dart';
import '../../data/models/geo_position.dart';
import 'places/history_places.dart';

/// A place close to the phone where the user left a capsule in an earlier
/// year and none this year: "You stood here 2 years ago".
class NearSpot {
  NearSpot({required this.place, required this.byYear, required this.metres});

  final HistoryPlace place;

  /// One capsule a year (the year's first), the oldest year first.
  final List<Capsule> byYear;

  /// From the phone to the place.
  final double metres;

  /// The oldest capsule: the one the card shows.
  Capsule get first => byYear.first;

  static DateTime? at(Capsule c) => (c.capturedAt ?? c.createdAt)?.toLocal();

  /// Calendar years since the first capsule (1 or more).
  int yearsAgo(DateTime now) => now.year - (at(first)?.year ?? now.year);
}

/// "Near you" of the Today strip: the places within [reach] of the phone
/// that have the user's own open photos from earlier years and nothing from
/// this year, the nearest first.
abstract final class NearYou {
  /// How close a place has to be, in metres.
  static const reach = 1000.0;

  /// At most this many cards.
  static const most = 3;

  static List<NearSpot> from(
    PlacesIndex places,
    GeoPosition here,
    DateTime now, {
    required bool Function(Capsule capsule) open,
    bool Function(Capsule capsule)? mine,
  }) {
    final found = <NearSpot>[];
    for (final town in places.towns) {
      for (final place in town.places) {
        final metres = here.distanceTo(place.center);
        if (metres > reach) continue;
        final years = <int, Capsule>{};
        var thisYear = false;
        // Newest first in the place: the last one written for a year is
        // that year's first.
        for (final capsule in place.capsules) {
          final at = NearSpot.at(capsule);
          if (at == null || capsule.pending) continue;
          if (!(mine?.call(capsule) ?? true)) continue;
          if (at.year >= now.year) {
            thisYear = true;
            break;
          }
          if (!open(capsule)) continue;
          final url = capsule.imageUrl;
          if (url == null || url.isEmpty) continue;
          years[at.year] = capsule;
        }
        if (thisYear || years.isEmpty) continue;
        final order = years.keys.toList()..sort();
        found.add(
          NearSpot(
            place: place,
            byYear: [for (final y in order) years[y]!],
            metres: metres,
          ),
        );
      }
    }
    found.sort((a, b) => a.metres.compareTo(b.metres));
    return found.take(most).toList();
  }
}
