// The Passport booklet (Figma page 19, direction A, P2 light paper): the
// cover, the data page, the stamps and their pop-up, the visas, the year,
// an empty passport, and You and a friend; pages turned by a drag.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/models/world.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/country_names.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/history/own_capsules_store.dart';
import 'package:later/features/passport/passport_book.dart';
import 'package:later/features/passport/passport_cover.dart';
import 'package:later/features/passport/passport_data.dart';
import 'package:later/features/passport/passport_sheets.dart';
import 'package:later/features/passport/passport_visas_page.dart';
import 'package:later/features/passport/passport_year_page.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/features/world/world_page.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

final _world = WorldSummary(
  countries: [
    CountryVisit(
      code: 'PL',
      capsules: 9,
      cities: const {'Warszawa': 6, 'Kraków': 2, 'Gdańsk': 1},
      cityFirst: {'Warszawa': DateTime(2025, 3, 12)},
      first: DateTime(2025, 3, 12),
      last: DateTime(2025, 9, 1),
    ),
    CountryVisit(
      code: 'DE',
      capsules: 3,
      cities: const {'Berlin': 3},
      first: DateTime(2025, 8, 8),
      last: DateTime(2025, 8, 20),
    ),
  ],
);

const _alice = UserProfile(
  uid: 'me',
  name: 'Alice Walker',
  username: 'alice',
  about: 'Collecting small moments',
  homeTown: 'Warszawa',
  stats: UserStats(capsules: 102),
);

const _bob = UserProfile(uid: 'bob', name: 'Bob Stone', username: 'bob');

void main() {
  late FakeSocialRepository social;
  late FakeUserRepository users;

  setUp(() {
    social = FakeSocialRepository();
    users = FakeUserRepository()
      ..put(_alice)
      ..put(_bob);
  });

  Widget providers(Widget child, {double textScale = 1}) => MultiProvider(
    providers: [
      Provider<SocialRepository>.value(value: social),
      Provider(create: (_) => CountryNames()),
      ChangeNotifierProvider(create: (_) => UserDirectory(users)),
      ChangeNotifierProvider(
        create: (_) => ProfileImageCache(FakeImageStorageRepository()),
      ),
      ChangeNotifierProvider(
        create: (_) => OwnCapsulesStore(FakeCapsuleRepository()),
      ),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: child,
    ),
  );

  Future<void> pumpPassport(
    WidgetTester tester, {
    String uid = 'me',
    String? viewer,
    String? focusTown,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      providers(
        testApp(
          home: WorldPage(uid: uid, viewerUid: viewer, focusTown: focusTown),
        ),
        textScale: textScale,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Turns the book by a page's drag (left: forward).
  Future<void> turn(WidgetTester tester, {bool back = false}) async {
    await tester.drag(find.byType(PassportBook), Offset(back ? 300 : -300, 0));
    await tester.pumpAndSettle();
  }

  testWidgets('the cover: foil words, the holder, the totals', (tester) async {
    social.worlds['me'] = _world;
    await pumpPassport(tester);
    expect(find.byType(PassportCover), findsOneWidget);
    expect(find.text('LATER'), findsOneWidget);
    expect(find.text('PASSPORT'), findsOneWidget);
    expect(find.text('ALICE WALKER'), findsOneWidget);
    expect(find.text('2 COUNTRIES · 4 TOWNS'), findsOneWidget);
    expect(find.text('Tap or swipe to open'), findsOneWidget);
    expect(find.bySemanticsLabel('Share this page'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
  });

  testWidgets('a tap opens the data page: fields, numbers, signature, MRZ', (
    tester,
  ) async {
    social.worlds['me'] = _world;
    await pumpPassport(tester);
    await tester.tap(find.byType(PassportCover));
    await tester.pumpAndSettle();
    expect(find.text('SURNAME'), findsOneWidget);
    expect(find.text('WALKER'), findsOneWidget);
    expect(find.text('GIVEN NAMES'), findsOneWidget);
    expect(find.text('ALICE'), findsOneWidget);
    expect(find.text('@alice'), findsOneWidget);
    expect(find.text('HOME TOWN'), findsOneWidget);
    expect(find.text('WARSZAWA'), findsOneWidget);
    expect(find.text('FIRST STAMP'), findsOneWidget);
    expect(find.text('12 MAR 2025'), findsOneWidget);
    expect(find.text('102'), findsOneWidget);
    expect(find.text('02'), findsOneWidget, reason: 'countries');
    expect(find.text('04'), findsOneWidget, reason: 'towns');
    expect(find.text("HOLDER'S SIGNATURE"), findsOneWidget);
    expect(find.text('Alice W.'), findsOneWidget);
    expect(find.textContaining('P<LTRWALKER<<ALICE<'), findsOneWidget);
    expect(
      find.text('Tilt: the laminate shines · swipe to turn'),
      findsOneWidget,
    );
  });

  testWidgets('a one-word name is just NAME; no home town', (tester) async {
    users.put(const UserProfile(uid: 'me', name: 'Cher', username: 'cher'));
    social.worlds['me'] = _world;
    await pumpPassport(tester);
    await tester.tap(find.byType(PassportCover));
    await tester.pumpAndSettle();
    expect(find.text('NAME'), findsOneWidget);
    expect(find.text('CHER'), findsOneWidget);
    expect(find.text('SURNAME'), findsNothing);
    expect(find.text('HOME TOWN'), findsNothing);
  });

  testWidgets('pages turn under a drag, back and forth', (tester) async {
    social.worlds['me'] = _world;
    await pumpPassport(tester);
    await turn(tester);
    expect(find.text('SURNAME'), findsOneWidget);
    await turn(tester);
    expect(find.text('STAMPS'), findsOneWidget);
    await turn(tester, back: true);
    expect(find.text('SURNAME'), findsOneWidget);
    await turn(tester, back: true);
    expect(find.text('ALICE WALKER'), findsOneWidget);
    // A short drag springs back.
    await tester.drag(find.byType(PassportBook), const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(find.text('Tap or swipe to open'), findsOneWidget);
  });

  testWidgets('a new stamp opens its page; a stamp opens its pop-up', (
    tester,
  ) async {
    social.worlds['me'] = _world;
    await pumpPassport(tester, focusTown: 'Kraków');
    expect(find.text('STAMPS'), findsOneWidget);
    expect(find.bySemanticsLabel('Kraków. PL. 2 capsules'), findsOneWidget);
    expect(find.text('Tap a stamp · swipe to turn'), findsOneWidget);
    // Pressed just now: "new!" is written beside it.
    expect(find.text('new!'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('^Kraków')));
    await tester.pumpAndSettle();
    expect(find.byType(PassportStampSheet), findsOneWidget);
    expect(find.text('Kraków'), findsOneWidget);
    expect(find.text('PL'), findsOneWidget, reason: 'no day of its own');
    expect(find.text('2 capsules there now'), findsOneWidget);
    // None of them on this phone: nothing to show or open.
    expect(find.text('See on map'), findsNothing);
    expect(find.text('Open capsules'), findsNothing);
  });

  testWidgets("a town's pop-up knows its first day", (tester) async {
    social.worlds['me'] = _world;
    await pumpPassport(tester, focusTown: 'Warszawa');
    await tester.tap(find.bySemanticsLabel(RegExp('^Warszawa')));
    await tester.pumpAndSettle();
    expect(find.text('PL · first visit 12 Mar 2025'), findsOneWidget);
    expect(find.text('6 capsules there now'), findsOneWidget);
  });

  testWidgets('the empty passport: the first stamp to come', (tester) async {
    await pumpPassport(tester, focusTown: 'Gdańsk');
    expect(find.text('YOUR FIRST STAMP'), findsOneWidget);
    expect(
      find.text(
        'Leave a capsule in a town and its stamp is pressed right here.',
      ),
      findsOneWidget,
    );
    expect(find.text('Leave a capsule'), findsOneWidget);
    expect(find.text('Your passport grows a page at a time'), findsOneWidget);
  });

  testWidgets('the empty cover counts nothing', (tester) async {
    await pumpPassport(tester);
    expect(find.text('0 COUNTRIES · 0 TOWNS'), findsOneWidget);
  });

  testWidgets("a friend's passport opens at You and Bob", (tester) async {
    social.worlds['me'] = _world;
    social.worlds['bob'] = const WorldSummary(
      countries: [
        CountryVisit(
          code: 'PL',
          capsules: 4,
          cities: {'Warszawa': 3, 'Zakopane': 1},
        ),
        CountryVisit(code: 'IS', capsules: 1, cities: {'Reykjavík': 1}),
      ],
    );
    await pumpPassport(tester, uid: 'bob', viewer: 'me');
    expect(find.text('BOB STONE'), findsOneWidget, reason: 'his cover');
    await tester.tap(find.byType(PassportCover));
    await tester.pumpAndSettle();
    expect(find.text('YOU & BOB'), findsOneWidget);
    expect(find.text('1 COUNTRY IN COMMON'), findsOneWidget);
    expect(find.text('YOU'), findsOneWidget);
    expect(find.text('BOB'), findsOneWidget);
    expect(find.text('both: Warszawa'), findsOneWidget);
    expect(find.bySemanticsLabel('Zakopane. PL'), findsOneWidget);
    expect(find.text("Swipe for Bob's own pages"), findsOneWidget);
    await turn(tester, back: true);
    expect(find.text('BOB STONE'), findsOneWidget);
  });

  testWidgets('nothing in common with a friend', (tester) async {
    social.worlds['bob'] = const WorldSummary(
      countries: [CountryVisit(code: 'IS', capsules: 1)],
    );
    await pumpPassport(tester, uid: 'bob', viewer: 'me');
    await tester.tap(find.byType(PassportCover));
    await tester.pumpAndSettle();
    expect(find.text('NO COUNTRIES IN COMMON YET'), findsOneWidget);
    expect(find.text('No towns in common yet'), findsOneWidget);
  });

  testWidgets('a large text size still fits the data page', (tester) async {
    social.worlds['me'] = _world;
    users.put(
      const UserProfile(
        uid: 'me',
        name: 'Maria Magdalena Konstantynopolitańczykowska',
        username: 'maria_magdalena_long',
        homeTown: 'Gorzów Wielkopolski',
      ),
    );
    await pumpPassport(tester, textScale: 1.6);
    await tester.tap(find.byType(PassportCover));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'no overflow');
    expect(find.text('KONSTANTYNOPOLITAŃCZYKOWSKA'), findsOneWidget);
  });

  testWidgets('visas: the name, first entry, towns and capsules, the line', (
    tester,
  ) async {
    await tester.pumpWidget(
      providers(
        testApp(
          home: Scaffold(
            body: SizedBox.fromSize(
              size: PassportBook.pageSize,
              child: PassportVisasPage(
                countries: _world.countries,
                world: _world,
                number: 3,
                countryName: (code) => code == 'PL' ? 'Poland' : 'Germany',
                onTap: (country) => PassportVisaSheet.show(
                  tester.element(find.byType(PassportVisasPage)),
                  country: country,
                  style: PassportData.styleOf(_world, country.code),
                  name: country.code == 'PL' ? 'Poland' : 'Germany',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('VISAS'), findsOneWidget);
    expect(find.text('VISA · PL'), findsOneWidget);
    expect(find.text('VISA · POLAND'), findsOneWidget, reason: 'the band');
    expect(find.text('POLAND'), findsOneWidget);
    expect(find.text('GERMANY'), findsOneWidget);
    expect(find.text('FIRST ENTRY'), findsNWidgets(2));
    expect(find.text('LAST VISIT'), findsNWidgets(2));
    expect(find.text('12 MAR 2025'), findsOneWidget);
    expect(find.text('9'), findsOneWidget, reason: "Poland's capsules");
    expect(
      find.textContaining('V<PL<<WARSZAWA<<KRAKÓW<<GDAŃSK'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel(RegExp('^Poland')));
    await tester.pumpAndSettle();
    expect(find.text('First capsule in Poland on 12 Mar 2025'), findsOneWidget);
    expect(find.text('Warszawa'), findsOneWidget);
    expect(find.text('6 capsules'), findsOneWidget);
  });

  testWidgets('your year: the log of its countries and the exit stamp', (
    tester,
  ) async {
    final world = WorldSummary(
      countries: [
        ..._world.countries,
        CountryVisit(
          code: 'NO',
          capsules: 6,
          cities: const {'Stavanger': 4, 'Bergen': 2},
          first: DateTime(2026, 6, 14),
          last: DateTime(2026, 6, 30),
        ),
      ],
    );
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: SizedBox.fromSize(
            size: PassportBook.pageSize,
            child: PassportYearPage(
              year: PassportData.year(world, 2026)!,
              world: world,
              number: 5,
              countryName: (code) => code == 'NO' ? 'Norway' : code,
            ),
          ),
        ),
      ),
    );
    expect(find.text('YOUR YEAR'), findsOneWidget);
    expect(find.text('2026'), findsNWidgets(2), reason: 'title and stamp');
    expect(find.text('A YEAR IN LATER'), findsOneWidget);
    expect(find.text('NORWAY'), findsOneWidget);
    expect(find.text('FIRST VISIT'), findsOneWidget);
    expect(find.text('14 JUN'), findsOneWidget, reason: 'new: first visit');
    expect(find.text('1 COUNTRY · 2 TOWNS'), findsOneWidget);
    expect(find.text('6 CAPSULES LEFT'), findsOneWidget);
    expect(find.text('NEW: NORWAY'), findsOneWidget);
    expect(find.text('STAVANGER · 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the year page is last in your own passport only', (
    tester,
  ) async {
    final now = DateTime.now();
    social.worlds['me'] = WorldSummary(
      countries: [
        CountryVisit(
          code: 'PL',
          capsules: 1,
          cities: const {'Warszawa': 1},
          first: now,
          last: now,
        ),
      ],
    );
    await pumpPassport(tester);
    // Cover, data, stamps, visas, year.
    for (var i = 0; i < 4; i++) {
      await turn(tester);
    }
    expect(find.text('YOUR YEAR'), findsOneWidget);
    // The year is made to be shown: a pill under it sends the page.
    expect(find.text('Share this page'), findsOneWidget);
  });

  testWidgets('while it loads the book is its closed cover', (tester) async {
    final late = StreamController<WorldSummary>();
    addTearDown(late.close);
    social.worldStreams['me'] = late.stream;
    await pumpPassport(tester);
    expect(find.byType(PassportCover), findsOneWidget);
    expect(find.text('ALICE WALKER'), findsOneWidget);
    // Nothing to open yet.
    await tester.tap(find.byType(PassportCover));
    await tester.pumpAndSettle();
    expect(find.text('SURNAME'), findsNothing);
    late.add(_world);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PassportCover));
    await tester.pumpAndSettle();
    expect(find.text('SURNAME'), findsOneWidget);
  });

  testWidgets('back closes the book before the page leaves', (tester) async {
    social.worlds['me'] = _world;
    await pumpPassport(tester);
    await turn(tester);
    await turn(tester);
    expect(find.text('STAMPS'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump(const Duration(milliseconds: 200));
    // Still here, closing.
    expect(find.byType(WorldPage), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(WorldPage), findsNothing);
  });

  testWidgets('it grows out of what opened it and flies back', (tester) async {
    social.worlds['me'] = _world;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      providers(
        testApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: GestureDetector(
                  onTap: () => Navigator.of(
                    context,
                  ).push(WorldPage.route(uid: 'me', heroTag: 'row')),
                  child: const PassportSource(tag: 'row', child: Text('Row')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Row'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Mid-flight: the row stays where it is while the passport grows.
    expect(find.text('Row'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.text('ALICE WALKER'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(WorldPage), findsNothing);
    expect(find.text('Row'), findsOneWidget);
  });
}
