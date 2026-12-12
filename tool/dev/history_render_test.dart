// Renders the pages of "My capsules" to PNG files (build/history/*.png)
// with the real fonts, to compare them with Figma page 24. Not part of the
// test suite:
//
//   flutter test tool/dev/history_render_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/theme/app_text_styles.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/data/services/geocoding_service.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/history/favorites_store.dart';
import 'package:later/features/history/history_page.dart';
import 'package:later/features/history/own_capsules_store.dart';
import 'package:later/features/history/pages/month_page.dart';
import 'package:later/features/history/pages/other_years_page.dart';
import 'package:later/features/history/pages/town_page.dart';
import 'package:later/features/history/pages/year_page.dart';
import 'package:later/features/history/places/place_names.dart';
import 'package:later/features/history/widgets/today_strip.dart';
import 'package:later/features/map/current_location.dart';
import 'package:later/features/map/map_focus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

const _districts = [
  'Śródmieście',
  'Mokotów',
  'Stare Miasto',
  'Praga-Północ',
  'Wola',
  'Żoliborz',
  'Ochota',
  'Wilanów',
];

/// Names by where the spot is: the districts lie 0.01° apart.
class _Names extends PlaceNames {
  _Names() : super(GeocodingService(), PreferencesStore());

  @override
  String? nameOf(GeoPosition center) {
    final i = ((center.latitude - 52.2) / 0.01).round();
    return i >= 0 && i < _districts.length ? _districts[i] : '';
  }

  @override
  void want(Iterable<GeoPosition> centers) {}
}

var _n = 0;
Capsule _c(
  String title,
  DateTime at, {
  String town = 'Warszawa',
  int district = 0,
  CapsuleColor color = CapsuleColor.red,
  DateTime? openAt,
}) => Capsule(
  id: 'c${_n++}',
  ownerId: 'me',
  title: title,
  privacy: CapsulePrivacy.public,
  color: color,
  placeName: town,
  location: town == 'Warszawa'
      ? GeoPosition(52.2 + district * 0.01, 21)
      : GeoPosition(50 + town.length * 0.1, 19 + town.codeUnitAt(0) * 0.01),
  createdAt: at,
  openAt: openAt,
);

void main() {
  final shot = GlobalKey();
  final now = DateTime.now();
  const colors = CapsuleColor.values;

  setUpAll(() async {
    await _font(kAppFontFamily, [
      'assets/fonts/inria_sans/InriaSans-Regular.ttf',
      'assets/fonts/inria_sans/InriaSans-Bold.ttf',
    ]);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    Directory('build/history').createSync(recursive: true);
    debugDisableShadows = false;
  });

  List<Capsule> sample() => [
    _c(
      'Summer, do not peek',
      DateTime(now.year, now.month, 1, 12),
      district: 1,
      color: CapsuleColor.purple,
      openAt: now.add(const Duration(days: 12)),
    ),
    // This month: one town, two districts.
    for (var i = 0; i < 8; i++)
      _c(
        'December $i',
        DateTime(now.year, now.month, 1, 10 - i),
        district: i < 5 ? 0 : 1,
        color: colors[i % colors.length],
      ),
    // Last month: six towns.
    for (final (i, town) in [
      'Zakopane',
      'Kraków',
      'Gdańsk',
      'Sopot',
      'Warszawa',
      'Zegrze',
    ].indexed)
      for (var k = 0; k < 6 - i; k++)
        _c(
          '$town $k',
          DateTime(now.year, now.month - 1, 28 - i * 3 - k % 2),
          town: town,
          district: 2 + k % 6,
          color: colors[i % colors.length],
        ),
    // March to October; nothing in January and February.
    for (var m = 10; m >= 3; m--)
      for (var k = 0; k < 14; k++)
        _c(
          'Month $m, $k',
          DateTime(now.year, m, 25 - k),
          district: k % 8,
          color: colors[(m + k) % colors.length],
        ),
    for (var k = 0; k < 40; k++)
      _c(
        'Last year $k',
        DateTime(now.year - 1, 12 - k % 12, 20 - k % 9),
        district: k % 8,
        color: colors[k % colors.length],
      ),
    for (var k = 0; k < 6; k++)
      _c('Two years ago $k', DateTime(now.year - 2, 8 - k, 10)),
  ]..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(822, 1828);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final repo = FakeCapsuleRepository();
    final store = OwnCapsulesStore(repo)..attach('me');
    final favorites = FavoritesStore(FakeUserRepository())..attach('me');
    addTearDown(() {
      store
        ..detach()
        ..dispose();
      favorites
        ..detach()
        ..dispose();
    });
    repo.emitOwn(sample());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: favorites),
          ChangeNotifierProvider(create: (_) => CurrentLocation()),
          ChangeNotifierProvider(create: (_) => MapFocus()),
          ChangeNotifierProvider<PlaceNames>(create: (_) => _Names()),
        ],
        child: RepaintBoundary(
          key: shot,
          child: testApp(home: Scaffold(body: page)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> save(WidgetTester tester, String name) async {
    final boundary =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        'build/history/$name.png',
      ).writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('the first page', (tester) async {
    await pump(tester, const HistoryPage());
    await save(tester, '1_home');
    await tester.dragUntilVisible(
      find.textContaining('Other months'),
      find.byType(ListView).first,
      const Offset(0, -300),
    );
    await tester.tap(find.textContaining('Other months'));
    await settle(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await settle(tester);
    await save(tester, '2_other_months');
  });

  testWidgets('today, with a streak', (tester) async {
    Widget strip({int streak = 0, bool risk = false, Capsule? left}) =>
        TodayStrip(
          yours: const [],
          memories: const [],
          now: now,
          shown: (c) => c,
          onYours: (_) {},
          onOpen: (_) {},
          streak: streak,
          streakAtRisk: risk,
          leftToday: left,
          next: _c(
            'Summer, do not peek',
            now,
            color: CapsuleColor.purple,
            openAt: now.add(const Duration(days: 12)),
          ),
        );
    await pump(
      tester,
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          strip(streak: 4, risk: true),
          strip(),
          strip(streak: 5, left: _c('Morning by the river', now)),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await save(tester, '0_today');
  });

  testWidgets('a month', (tester) async {
    await pump(tester, MonthPage(year: now.year, month: now.month - 1));
    await save(tester, '3_month_towns');
    await pump(tester, MonthPage(year: now.year, month: now.month));
    await save(tester, '4_month_one_town');
    await tester.longPress(find.text('Mokotów').first);
    await settle(tester);
    await save(tester, '5_place_menu');
  });

  testWidgets('a town', (tester) async {
    await pump(tester, const TownPage(town: 'Warszawa'));
    await save(tester, '6_town');
    await tester.tap(find.textContaining('Other places'));
    await settle(tester);
    await settle(tester);
    await save(tester, '7_town_places');
    await tester.tap(find.text('Wola'));
    await settle(tester);
    await settle(tester);
    await save(tester, '7b_town_place');
    // A swipe back to "All", half way.
    final g = await tester.startGesture(const Offset(200, 500));
    await g.moveBy(const Offset(30, 0));
    await g.moveBy(const Offset(150, 0));
    await tester.pump();
    await save(tester, '7c_town_swipe');
    await g.up();
    await settle(tester);
  });

  testWidgets('a year', (tester) async {
    await pump(tester, YearPage(year: now.year));
    await save(tester, '8_year');
    await tester.tap(find.text('${now.year}').first);
    await settle(tester);
    await save(tester, '9_years_menu');
  });

  testWidgets('other years', (tester) async {
    await pump(tester, const OtherYearsPage());
    await save(tester, '10_other_years');
    await tester.tap(find.textContaining('in squares').first);
    await settle(tester);
    await save(tester, '11_year_picture');
  });
}
