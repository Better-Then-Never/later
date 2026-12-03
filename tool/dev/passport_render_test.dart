// Renders the Passport's pages to PNG files (build/passport/*.png) with the
// real fonts and the sample data of the Figma frames, to compare them with
// the design (docs/passport/SPEC.md). Not part of the test suite:
//
//   flutter test tool/dev/passport_render_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/theme/app_text_styles.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/models/world.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/country_names.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/history/own_capsules_store.dart';
import 'package:later/features/passport/passport_book.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/features/world/world_page.dart';
import 'package:provider/provider.dart';

import '../../test/fakes/fake_repositories.dart';
import '../../test/helpers/test_app.dart';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
    );
  }
  await loader.load();
}

CountryVisit _country(
  String code,
  DateTime first,
  DateTime last,
  Map<String, (int, DateTime)> towns,
) => CountryVisit(
  code: code,
  capsules: towns.values.fold(0, (n, t) => n + t.$1),
  cities: {for (final e in towns.entries) e.key: e.value.$1},
  cityFirst: {for (final e in towns.entries) e.key: e.value.$2},
  first: first,
  last: last,
);

/// The Figma frames' sample: seven towns in five countries.
final _sample = WorldSummary(
  countries: [
    _country('PL', DateTime(2025, 10, 18), DateTime(2026, 10, 18), {
      'Warszawa': (5, DateTime(2026, 10, 18)),
      'Kraków': (3, DateTime(2026, 10, 21)),
    }),
    _country('IT', DateTime(2026, 5, 2), DateTime(2026, 8, 14), {
      'Roma': (4, DateTime(2026, 5, 2)),
      'Napoli': (2, DateTime(2026, 5, 5)),
    }),
    _country('ES', DateTime(2026, 6, 14), DateTime(2026, 6, 20), {
      'Barcelona': (5, DateTime(2026, 6, 14)),
    }),
    _country('TR', DateTime(2026, 9, 9), DateTime(2026, 9, 9), {
      'İstanbul': (3, DateTime(2026, 9, 9)),
    }),
    _country('GE', DateTime(2026, 11, 2), DateTime(2026, 11, 2), {
      'Tbilisi': (4, DateTime(2026, 11, 2)),
    }),
  ],
);

final _bob = WorldSummary(
  countries: [
    _country('PL', DateTime(2026, 7, 3), DateTime(2026, 7, 5), {
      'Warszawa': (2, DateTime(2026, 7, 3)),
      'Gdańsk': (1, DateTime(2026, 7, 5)),
    }),
    _country('IT', DateTime(2026, 8, 20), DateTime(2026, 8, 20), {
      'Roma': (1, DateTime(2026, 8, 20)),
    }),
    _country('ES', DateTime(2026, 3, 1), DateTime(2026, 3, 4), {
      'Madrid': (1, DateTime(2026, 3, 1)),
      'Sevilla': (1, DateTime(2026, 3, 4)),
    }),
  ],
);

const _names = {
  'PL': 'Poland',
  'IT': 'Italia',
  'ES': 'España',
  'TR': 'Türkiye',
  'GE': 'Georgia',
};

/// The frames' country names (the phone gives them in the app).
class _Names extends CountryNames {
  @override
  Future<Map<String, String>> of(
    Iterable<String> codes,
    String language,
  ) async => {for (final c in codes) c: _names[c] ?? c};
}

void main() {
  final shot = GlobalKey();
  late FakeSocialRepository social;
  late FakeUserRepository users;

  setUpAll(() async {
    await _font(kAppFontFamily, [
      'assets/fonts/inria_sans/InriaSans-Regular.ttf',
      'assets/fonts/inria_sans/InriaSans-Bold.ttf',
    ]);
    await _font('InriaSerif', ['assets/fonts/inria_serif/InriaSerif-Bold.ttf']);
    await _font('CourierPrime', [
      'assets/fonts/courier_prime/CourierPrime-Regular.ttf',
      'assets/fonts/courier_prime/CourierPrime-Bold.ttf',
    ]);
    await _font('SpaceMono', ['assets/fonts/space_mono/SpaceMono-Regular.ttf']);
    await _font('Caveat', ['assets/fonts/caveat/Caveat.ttf']);
    Directory('build/passport').createSync(recursive: true);
    // Real shadows (tests paint them solid otherwise).
    debugDisableShadows = false;
  });

  setUp(() {
    social = FakeSocialRepository();
    users = FakeUserRepository()
      ..put(
        const UserProfile(
          uid: 'me',
          name: 'Mikita Kutas',
          username: 'amebee3',
          homeTown: 'Warsaw, Poland',
          stats: UserStats(capsules: 23, countries: 5, cities: 7),
        ),
      )
      ..put(
        const UserProfile(
          uid: 'bob',
          name: 'Bob Kowalski',
          username: 'bob',
          stats: UserStats(capsules: 6, countries: 3, cities: 5),
        ),
      );
  });

  Future<void> pump(
    WidgetTester tester, {
    String uid = 'me',
    String? viewer,
    String? focusTown,
  }) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SocialRepository>.value(value: social),
          Provider<CountryNames>(create: (_) => _Names()),
          ChangeNotifierProvider(create: (_) => UserDirectory(users)),
          ChangeNotifierProvider(
            create: (_) => ProfileImageCache(FakeImageStorageRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => OwnCapsulesStore(FakeCapsuleRepository()),
          ),
        ],
        child: RepaintBoundary(
          key: shot,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              padding: EdgeInsets.only(top: 40),
              viewPadding: EdgeInsets.only(top: 40),
            ),
            child: testApp(
              home: WorldPage(
                uid: uid,
                viewerUid: viewer,
                focusTown: focusTown,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester, String name) async {
    final boundary =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        'build/passport/$name.png',
      ).writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> turn(WidgetTester tester, [int pages = 1]) async {
    for (var i = 0; i < pages; i++) {
      await tester.drag(find.byType(PassportBook), const Offset(-300, 0));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('own passport, page by page', (tester) async {
    social.worlds['me'] = _sample;
    await pump(tester);
    await save(tester, '1_cover');
    // The cover half open, then a page half turned.
    final gesture = await tester.startGesture(const Offset(300, 400));
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.moveBy(const Offset(-70, 0));
    await tester.pump();
    await save(tester, '1a_cover_opening');
    await gesture.moveBy(const Offset(-110, 0));
    await tester.pump();
    await save(tester, '1b_cover_over');
    await gesture.up();
    await tester.pumpAndSettle();
    await save(tester, '2_data');
    final page = await tester.startGesture(const Offset(300, 400));
    await page.moveBy(const Offset(-30, 0));
    await page.moveBy(const Offset(-100, 0));
    await tester.pump();
    await save(tester, '2a_page_turning');
    await page.moveBy(const Offset(-100, 0));
    await page.up();
    await tester.pumpAndSettle();
    await save(tester, '3_stamps');
    await turn(tester);
    await save(tester, '4_visas');
    await turn(tester, 2);
    debugDisableShadows = true;
    await save(tester, '5_visas_last');
    await turn(tester);
    await save(tester, '6_year');
  });

  testWidgets('a stamp sheet', (tester) async {
    social.worlds['me'] = _sample;
    await pump(tester, focusTown: 'Roma');
    await tester.pump(const Duration(milliseconds: 520));
    await save(tester, '7a_landing');
    await tester.pumpAndSettle();
    await save(tester, '7b_landed');
    await tester.tap(find.bySemanticsLabel(RegExp('^Roma')));
    await tester.pumpAndSettle();
    await save(tester, '7_sheet');
  });

  testWidgets('a friend', (tester) async {
    social.worlds['me'] = _sample;
    social.worlds['bob'] = _bob;
    await pump(tester, uid: 'bob', viewer: 'me');
    await save(tester, '8_bob_cover');
    await turn(tester);
    await save(tester, '8_together');
  });

  testWidgets('empty', (tester) async {
    await pump(tester);
    await turn(tester, 2);
    await save(tester, '9_empty');
  });
}
