import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/features/history/near_you.dart';
import 'package:later/features/history/places/history_places.dart';

/// A capsule in [town], [north] metres north of a fixed corner.
Capsule _c(
  String id,
  String town,
  DateTime at, {
  double north = 0,
  String owner = 'me',
}) => Capsule(
  id: id,
  ownerId: owner,
  title: id,
  imageUrl: 'https://example.test/$id.jpg',
  privacy: CapsulePrivacy.private,
  color: CapsuleColor.red,
  createdAt: at,
  placeName: town,
  location: GeoPosition(52 + north / 111320, 21),
);

void main() {
  final now = DateTime(2026, 12, 7);
  const here = GeoPosition(52, 21);

  List<NearSpot> near(List<Capsule> capsules, {Set<String> locked = const {}}) {
    // Newest first, as the list comes.
    capsules.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    return NearYou.from(
      PlacesIndex.of(capsules),
      here,
      now,
      open: (c) => !locked.contains(c.id),
      mine: (c) => c.ownerId == 'me',
    );
  }

  test('a place of earlier years with nothing from this year', () {
    final found = near([
      _c('a24', 'Wola', DateTime(2024, 6, 10), north: 350),
      _c('a25', 'Wola', DateTime(2025, 6, 12), north: 360),
      _c('a25b', 'Wola', DateTime(2025, 8, 1), north: 355),
    ]);
    expect(found, hasLength(1));
    final spot = found.single;
    expect([for (final c in spot.byYear) c.id], ['a24', 'a25']);
    expect(spot.first.id, 'a24');
    expect(spot.yearsAgo(now), 2);
    expect(spot.metres, closeTo(350, 5));
  });

  test('not when this year has a photo there, nor when it is far', () {
    expect(
      near([
        _c('old', 'Wola', DateTime(2024, 6, 10), north: 300),
        _c('new', 'Wola', DateTime(2026, 3, 1), north: 310),
        _c('far', 'Bemowo', DateTime(2023, 6, 10), north: 5000),
      ]),
      isEmpty,
    );
  });

  test('waiting capsules and other people\'s are not shown', () {
    expect(
      near(
        [
          _c('sealed', 'Wola', DateTime(2024, 6, 10), north: 100),
          _c('theirs', 'Ochota', DateTime(2024, 6, 10), owner: 'bob'),
        ],
        locked: {'sealed'},
      ),
      isEmpty,
    );
  });

  test('the nearest first, three at most', () {
    final found = near([
      for (var i = 0; i < 5; i++)
        _c('p$i', 'Town$i', DateTime(2022, 1, 1 + i), north: 900.0 - i * 200),
    ]);
    expect([for (final s in found) s.first.id], ['p4', 'p3', 'p2']);
  });
}
