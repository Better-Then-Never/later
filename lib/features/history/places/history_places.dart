import '../../../data/models/capsule.dart';
import '../../../data/models/geo_position.dart';

/// A place of "My capsules": capsules left close together in one town
/// (within [PlacesIndex.radius] of the first of them), or those the phone
/// names the same (one street, one district).
class HistoryPlace {
  HistoryPlace({
    required this.town,
    required this.center,
    required this.capsules,
    this.name,
    this.shade = 0,
  });

  /// Which of the places' colours it has: the town's places in the order
  /// they were first left a capsule at.
  final int shade;

  final String town;

  /// The street or district; null until the phone has named it (the town's
  /// name shows meanwhile).
  final String? name;

  /// Where its first capsule was left.
  final GeoPosition center;

  /// Newest first.
  final List<Capsule> capsules;

  int get count => capsules.length;

  /// What to call it: its own name, else its town's.
  String get label => name ?? town;
}

/// A town of "My capsules" with its places.
class HistoryTownPlaces {
  HistoryTownPlaces(this.name, this.capsules, this.places);

  final String name;

  /// Every capsule that names the town, newest first.
  final List<Capsule> capsules;

  /// The place with the most capsules first.
  final List<HistoryPlace> places;

  int get count => capsules.length;

  /// Metres from [from] to its nearest place; null without places.
  double? distanceFrom(GeoPosition from) {
    double? nearest;
    for (final place in places) {
      final d = from.distanceTo(place.center);
      if (nearest == null || d < nearest) nearest = d;
    }
    return nearest;
  }
}

/// The user's capsules by where they were left: towns (the names capsules
/// carry) and, inside them, places. Built from the list on every change;
/// the names of places come from the phone ([nameOf]) as it learns them.
class PlacesIndex {
  PlacesIndex._(this.towns, this._placeOf, this._townShade);

  /// Capsules this close to a place's first capsule are at that place.
  static const radius = 150.0;

  /// [capsules] newest first. [nameOf] gives a place's name from where it
  /// is: null while unknown, empty when the phone has no name for it.
  factory PlacesIndex.of(
    Iterable<Capsule> capsules, {
    String? Function(GeoPosition center)? nameOf,
  }) {
    final byTown = <String, List<Capsule>>{};
    for (final capsule in capsules) {
      final town = capsule.placeName?.trim();
      if (town == null || town.isEmpty) continue;
      byTown.putIfAbsent(town, () => []).add(capsule);
    }
    final towns = <HistoryTownPlaces>[];
    final placeOf = <String, HistoryPlace>{};
    for (final MapEntry(key: town, value: list) in byTown.entries) {
      // Oldest first: a place is where its first capsule was left.
      final spots = <({GeoPosition center, List<Capsule> capsules})>[];
      for (final capsule in list.reversed) {
        final at = capsule.location;
        if (at == null) continue;
        var found = false;
        for (final spot in spots) {
          if (spot.center.distanceTo(at) <= radius) {
            spot.capsules.insert(0, capsule);
            found = true;
            break;
          }
        }
        if (!found) spots.add((center: at, capsules: [capsule]));
      }
      // Spots the phone names the same are one place.
      final named = <String, HistoryPlace>{};
      final places = <HistoryPlace>[];
      for (final spot in spots) {
        final name = nameOf?.call(spot.center)?.trim();
        if (name == null || name.isEmpty) {
          places.add(
            HistoryPlace(
              town: town,
              center: spot.center,
              capsules: spot.capsules,
              shade: places.length,
            ),
          );
          continue;
        }
        final known = named[name];
        if (known == null) {
          final place = HistoryPlace(
            town: town,
            name: name,
            center: spot.center,
            capsules: [...spot.capsules],
            shade: places.length,
          );
          named[name] = place;
          places.add(place);
        } else {
          known.capsules.addAll(spot.capsules);
        }
      }
      for (final place in places) {
        // The list's order (newest first) inside a joined place.
        if (place.name != null) {
          final order = {for (final (i, c) in list.indexed) c.id: i};
          place.capsules.sort((a, b) => order[a.id]!.compareTo(order[b.id]!));
        }
        for (final capsule in place.capsules) {
          placeOf[capsule.id] = place;
        }
      }
      places.sort((a, b) => b.count.compareTo(a.count));
      towns.add(HistoryTownPlaces(town, list, places));
    }
    final townShade = townShades(capsules);
    towns.sort((a, b) => b.count.compareTo(a.count));
    return PlacesIndex._(towns, placeOf, townShade);
  }

  /// The town with the most capsules first.
  final List<HistoryTownPlaces> towns;
  final Map<String, HistoryPlace> _placeOf;
  final Map<String, int> _townShade;

  /// Which of the places' colours each town of [capsules] has: by when its
  /// first capsule was left, so a new town changes no other town's.
  static Map<String, int> townShades(Iterable<Capsule> capsules) {
    final first = <String, DateTime>{};
    final zero = DateTime.fromMillisecondsSinceEpoch(0);
    for (final capsule in capsules) {
      final town = capsule.placeName?.trim();
      if (town == null || town.isEmpty) continue;
      final at = capsule.createdAt ?? zero;
      final known = first[town];
      if (known == null || at.isBefore(known)) first[town] = at;
    }
    final towns = first.keys.toList()
      ..sort((a, b) {
        final byDay = first[a]!.compareTo(first[b]!);
        return byDay != 0 ? byDay : a.compareTo(b);
      });
    return {for (final (i, t) in towns.indexed) t: i};
  }

  /// The colour of [town] for a person whose towns are [shades]: its own
  /// there, else one past theirs, steady for the name.
  static int shadeOf(Map<String, int> shades, String town) {
    final known = shades[town];
    if (known != null) return known;
    var sum = 0;
    for (final unit in town.codeUnits) {
      sum = (sum * 31 + unit) & 0xffff;
    }
    return shades.length + sum % 24;
  }

  /// Which of the places' colours [town] has.
  int townShade(String town) => _townShade[town] ?? 0;

  int get placeCount => towns.fold(0, (sum, t) => sum + t.places.length);

  /// The place [capsule] was left at; null without a town or a position.
  HistoryPlace? placeOf(Capsule capsule) => _placeOf[capsule.id];

  HistoryTownPlaces? town(String name) {
    for (final town in towns) {
      if (town.name == name) return town;
    }
    return null;
  }

  /// Where every place is, for the phone to name.
  Iterable<GeoPosition> get centers sync* {
    for (final town in towns) {
      for (final place in town.places) {
        yield place.center;
      }
    }
  }

  /// The places of [capsules] (a month's), in the order their newest
  /// capsule comes in [capsules], each with only those capsules.
  List<HistoryPlace> placesOf(Iterable<Capsule> capsules) {
    final found = <HistoryPlace, HistoryPlace>{};
    for (final capsule in capsules) {
      final place = _placeOf[capsule.id];
      if (place == null) continue;
      found
          .putIfAbsent(
            place,
            () => HistoryPlace(
              town: place.town,
              name: place.name,
              center: place.center,
              shade: place.shade,
              capsules: [],
            ),
          )
          .capsules
          .add(capsule);
    }
    return found.values.toList();
  }
}
