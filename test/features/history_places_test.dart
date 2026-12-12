import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/data/services/geocoding_service.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/history/pages/places_page.dart';
import 'package:later/features/history/places/history_places.dart';
import 'package:later/features/history/places/place_names.dart';
import 'package:later/l10n/gen/app_localizations_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A capsule in [town], [north] metres north of a fixed corner.
Capsule _c(String id, String? town, {double? north, int day = 1}) => Capsule(
  id: id,
  ownerId: 'me',
  title: id,
  privacy: CapsulePrivacy.private,
  color: CapsuleColor.red,
  createdAt: DateTime(2026, 11, day),
  placeName: town,
  location: north == null ? null : GeoPosition(52 + north / 111320, 21),
);

List<String> _ids(Iterable<Capsule> l) => [for (final c in l) c.id];

void main() {
  group('PlacesIndex', () {
    test('capsules close together are one place; towns by their count', () {
      final index = PlacesIndex.of([
        // Newest first, as the list comes.
        _c('e', 'Sopot', north: 0, day: 9),
        _c('d', 'Warszawa', north: 900, day: 8),
        _c('c', 'Warszawa', north: 100, day: 7),
        _c('b', 'Warszawa', north: 0, day: 6),
        _c('a', null, north: 0, day: 5),
        _c('f', 'Warszawa', day: 4),
      ]);
      expect([for (final t in index.towns) t.name], ['Warszawa', 'Sopot']);
      final warszawa = index.town('Warszawa')!;
      expect(warszawa.count, 4, reason: 'the one without a position too');
      expect(
        [for (final p in warszawa.places) _ids(p.capsules)],
        [
          ['c', 'b'],
          ['d'],
        ],
      );
      expect(index.placeCount, 3);
      expect(index.placeOf(_c('c', 'Warszawa', north: 100))!.count, 2);
      expect(index.placeOf(_c('a', null, north: 0)), isNull);
      expect(warszawa.places.first.label, 'Warszawa', reason: 'no name yet');
    });

    test('spots the phone names the same are one place', () {
      final index = PlacesIndex.of([
        _c('c', 'Warszawa', north: 2000, day: 3),
        _c('b', 'Warszawa', north: 1000, day: 2),
        _c('a', 'Warszawa', north: 0, day: 1),
      ], nameOf: (center) => center.latitude > 52.015 ? '' : 'Wola');
      final places = index.town('Warszawa')!.places;
      expect(places.length, 2);
      expect(places.first.name, 'Wola');
      expect(_ids(places.first.capsules), ['b', 'a'], reason: 'newest first');
      expect(places.last.name, isNull, reason: 'the phone has no name');
    });

    test('a month has its own places, the newest first', () {
      final all = [
        _c('c', 'Warszawa', north: 0, day: 3),
        _c('b', 'Sopot', north: 0, day: 2),
        _c('a', 'Warszawa', north: 50, day: 1),
      ];
      final index = PlacesIndex.of(all);
      final month = index.placesOf(all.take(2));
      expect([for (final p in month) p.town], ['Warszawa', 'Sopot']);
      expect(_ids(month.first.capsules), ['c'], reason: 'only the month\'s');
    });

    test('a town is as far as its nearest place', () {
      final index = PlacesIndex.of([
        _c('b', 'Warszawa', north: 5000, day: 2),
        _c('a', 'Warszawa', north: 1000, day: 1),
      ]);
      final metres = index.towns.single.distanceFrom(const GeoPosition(52, 21));
      expect(metres, closeTo(1000, 5));
    });
  });

  test('distances read short', () {
    final l10n = AppLocalizationsEn();
    expect(PlacesPage.distance(348, l10n), '350 m');
    expect(PlacesPage.distance(2400, l10n), '2.4 km');
    expect(PlacesPage.distance(18300, l10n), '18 km');
  });

  group('PlaceNames', () {
    test('asks the phone once per spot and remembers the answer', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PreferencesStore();
      await prefs.init();
      var asked = 0;
      GeocodingService geocoder() => GeocodingService(
        placemarks: (lat, lng) async {
          asked++;
          return [
            Placemark(
              locality: 'Warszawa',
              subLocality: lat > 52.5 ? null : 'Wola',
              thoroughfare: lat > 52.5 ? '12' : 'Karolkowa',
              isoCountryCode: 'PL',
            ),
          ];
        },
      );
      const wola = GeoPosition(52.2, 21);
      const nowhere = GeoPosition(52.9, 21);
      final names = PlaceNames(geocoder(), prefs);
      expect(names.nameOf(wola), isNull);
      var told = 0;
      names
        ..addListener(() => told++)
        ..want([wola, nowhere, wola]);
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(names.nameOf(wola), 'Wola', reason: 'the district');
      expect(names.nameOf(nowhere), '', reason: 'a house number is no name');
      expect(asked, 2);
      expect(told, greaterThan(0));

      // The next run reads them from the phone, without asking.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final again = PlaceNames(geocoder(), prefs)..want([wola, nowhere]);
      expect(again.nameOf(wola), 'Wola');
      expect(asked, 2);
    });
  });
}
