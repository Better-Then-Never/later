import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/errors/app_failure.dart';
import 'package:later/core/theme/app_colors.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/services/geocoding_service.dart';
import 'package:later/features/history/favorites_store.dart';
import 'package:later/features/history/history_page.dart';
import 'package:later/features/history/pages/year_page.dart';
import 'package:later/features/history/history_controller.dart';
import 'package:later/features/history/own_capsules_store.dart';
import 'package:later/features/map/current_location.dart';
import 'package:later/features/map/map_focus.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';
import 'package:later/features/settings/device_settings_store.dart';
import 'package:later/data/services/preferences_store.dart';

Capsule _c(
  String id, {
  String? title,
  CapsuleColor color = CapsuleColor.red,
  CapsulePrivacy privacy = CapsulePrivacy.public,
  GeoPosition? location,
  DateTime? createdAt,
  DateTime? openAt,
}) => Capsule(
  id: id,
  ownerId: 'me',
  title: title ?? id,
  privacy: privacy,
  color: color,
  location: location,
  createdAt: createdAt,
  openAt: openAt,
);

class _FailingUsers extends FakeUserRepository {
  @override
  Future<void> setFavorite(String uid, String capsuleId, bool favorite) =>
      Future.error(const NetworkFailure('offline'));
}

void main() {
  group('HistoryController', () {
    final list = [
      _c(
        'b',
        title: 'Beach',
        color: CapsuleColor.blue,
        createdAt: DateTime(2024, 2),
        location: const GeoPosition(10, 0),
      ),
      _c(
        'a',
        title: 'Alps',
        privacy: CapsulePrivacy.private,
        createdAt: DateTime(2024, 1),
        location: const GeoPosition(1, 0),
      ),
      _c('n', title: 'No place'),
    ];
    List<String> ids(List<Capsule> l) => [for (final c in l) c.id];

    test('keeps the repository order (newest first) by default', () {
      expect(ids(HistoryController().apply(list)), ['b', 'a', 'n']);
    });

    test('searches titles case-insensitively', () {
      final c = HistoryController()..updateSearchQuery('  ALP ');
      expect(ids(c.apply(list)), ['a']);
    });

    test('combines colour, privacy and favourite filters', () {
      final c = HistoryController()..setColorFilter(CapsuleColor.red);
      expect(ids(c.apply(list)), ['a', 'n']);
      c.setPrivacyFilter(CapsulePrivacy.public);
      expect(ids(c.apply(list)), ['n']);
      c
        ..resetFilters()
        ..setFavoritesOnly(true);
      expect(ids(c.apply(list, favorites: {'b'})), ['b']);
      expect(c.activeFilterLabel(), 'Favorite');
    });

    test('date sorts put a pending timestamp (null) as newest', () {
      final c = HistoryController()..setSort(HistorySort.oldest);
      expect(ids(c.apply(list)), ['a', 'b', 'n']);
      c.setSort(HistorySort.newest);
      expect(ids(c.apply(list)), ['n', 'b', 'a']);
      expect(c.activeSortLabel(), 'Newest first');
    });

    test('distance sorts keep capsules without a location last', () {
      const here = GeoPosition(0, 0);
      final c = HistoryController()..setSort(HistorySort.closest);
      expect(ids(c.apply(list, from: here)), ['a', 'b', 'n']);
      c.setSort(HistorySort.farthest);
      expect(ids(c.apply(list, from: here)), ['b', 'a', 'n']);
      expect(ids(c.apply(list)), [
        'b',
        'a',
        'n',
      ], reason: 'unknown position: unchanged order');
    });

    test('button labels name the active sort and filters', () {
      final c = HistoryController();
      expect(c.activeSortLabel(), 'Sort By');
      expect(c.activeFilterLabel(), 'Filter By');
      c
        ..setSort(HistorySort.farthest)
        ..setColorFilter(CapsuleColor.purple)
        ..setPrivacyFilter(CapsulePrivacy.friends)
        ..setFavoritesOnly(true);
      expect(c.activeSortLabel(), 'Farthest first');
      expect(c.activeFilterLabel(), 'Purple · Friends · Favorite');
      c.resetAll();
      expect(c.activeSortLabel(), 'Sort By');
      expect(c.activeFilterLabel(), 'Filter By');
    });

    test('selection drops capsules that disappeared', () {
      final c = HistoryController()
        ..toggleSelection('a')
        ..toggleSelection('b');
      c.retainSelection(['b']);
      expect(c.selectedIds, {'b'});
      c.toggleSelection('b');
      expect(c.isSelectionMode, isFalse);
    });
  });

  group('OwnCapsulesStore', () {
    test('follows the session and deletes through the repository', () async {
      final repo = FakeCapsuleRepository()..own = [_c('x'), _c('y')];
      final store = OwnCapsulesStore(repo)..attach('me');
      await pumpEventQueue();
      expect(store.isLoaded, isTrue);
      expect(store.capsules, hasLength(2));

      expect(await store.delete(['y', 'unknown']), isNull);
      expect(repo.deleted, ['y']);

      store.detach();
      expect(store.capsules, isEmpty);
      expect(store.isLoaded, isFalse);
    });

    test(
      'capsules made with friends join the list; deleting one leaves it',
      () async {
        final theirs = Capsule(
          id: 'theirs',
          ownerId: 'anna',
          title: 'Together',
          privacy: CapsulePrivacy.private,
          color: CapsuleColor.blue,
          createdAt: DateTime(2024, 3),
          coAuthors: const ['me'],
        );
        final repo = FakeCapsuleRepository()
          ..own = [
            _c('new', createdAt: DateTime(2024, 4)),
            _c('old', createdAt: DateTime(2024, 1)),
          ]
          ..coAuthored = [theirs];
        final store = OwnCapsulesStore(repo)..attach('me');
        await pumpEventQueue();
        expect(
          [for (final c in store.capsules) c.id],
          ['new', 'theirs', 'old'],
        );
        expect(store.isCoAuthored('theirs'), isTrue);
        expect(store.isCoAuthored('new'), isFalse);

        expect(await store.delete(['theirs']), isNull);
        expect(repo.deleted, isEmpty, reason: 'never deletes theirs');
        expect(repo.left, [('theirs', 'me')]);
        await pumpEventQueue();
        expect([for (final c in store.capsules) c.id], ['new', 'old']);

        repo.emitCoAuthored([theirs]);
        await pumpEventQueue();
        expect(await store.leave('theirs'), isNull);
        expect(repo.left, hasLength(2));
        store
          ..detach()
          ..dispose();
      },
    );
  });

  group('FavoritesStore (BUG-066)', () {
    test('toggles optimistically and follows the profile', () async {
      final users = FakeUserRepository()
        ..put(const UserProfile(uid: 'me', name: 'Me', username: 'me'));
      final store = FavoritesStore(users)..attach('me');
      await pumpEventQueue();

      final pending = store.toggle('c1');
      expect(store.isFavorite('c1'), isTrue, reason: 'shown immediately');
      expect(await pending, isNull);
      await pumpEventQueue();
      expect(store.favorites, {'c1'});
      expect(users.profiles['me']!.favorites, {'c1'});

      await store.toggle('c1');
      await pumpEventQueue();
      expect(store.isFavorite('c1'), isFalse);
    });

    test('rolls back when the write fails', () async {
      final users = _FailingUsers()
        ..put(const UserProfile(uid: 'me', name: 'Me', username: 'me'));
      final store = FavoritesStore(users)..attach('me');
      await pumpEventQueue();

      final failure = await store.toggle('c1');
      expect(failure, isA<AppFailure>());
      expect(store.isFavorite('c1'), isFalse);
    });
  });

  testWidgets('empty: what a capsule is and a way to make one; no match: '
      'a way back to all of them', (tester) async {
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
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: favorites),
          ChangeNotifierProvider(create: (_) => CurrentLocation()),
          ChangeNotifierProvider(create: (_) => MapFocus()),
          Provider(create: (_) => GeocodingService()),
          ChangeNotifierProvider(
            create: (_) => DeviceSettingsStore(PreferencesStore()),
          ),
        ],
        child: testApp(home: const Scaffold(body: HistoryPage())),
      ),
    );
    await tester.pump();
    expect(find.text('No capsules yet'), findsOneWidget);
    expect(find.text('Create a capsule'), findsOneWidget);

    repo.emitOwn([_c('a', title: 'Beach', createdAt: DateTime(2026, 5, 2))]);
    await tester.pump();
    expect(find.text('Beach'), findsOneWidget);
    // The search is behind its icon; open, it takes the chips' place.
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.bySemanticsLabel('Find Capsules...'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No capsules match your search'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Beach'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a long year: the month stays at the top, the months stand '
      'at the side, a touch on them goes to the month and names it; the '
      'title lists the years', (tester) async {
    tester.view
      ..physicalSize = const Size(411, 800)
      ..devicePixelRatio = 1;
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
    repo.emitOwn([
      for (var month = 12; month >= 1; month--)
        for (var i = 0; i < 12; i++)
          _c('c$month-$i', createdAt: DateTime(2024, month, 20 - i)),
      _c('older', createdAt: DateTime(2023, 5, 5)),
    ]);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: favorites),
          ChangeNotifierProvider(create: (_) => CurrentLocation()),
          ChangeNotifierProvider(create: (_) => MapFocus()),
        ],
        child: testApp(home: const Scaffold(body: YearPage(year: 2024))),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('DECEMBER · 12'), findsOneWidget);

    // No chips of months in the header; the rail has every month.
    expect(find.text('All'), findsNothing);
    expect(find.text('Dec'), findsOneWidget);
    expect(find.text('Jan'), findsOneWidget);

    // Scrolled into November: its name stays at the top.
    await tester.drag(find.text('DECEMBER · 12'), const Offset(0, -340));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('2024 · NOVEMBER'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // A finger on the rail goes to its month and names it beside it.
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Jun')),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(find.text('June 2024'), findsOneWidget);
    expect(find.text('JUNE · 12'), findsOneWidget);
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 26));
    await tester.pump();
    expect(find.text('April 2024'), findsOneWidget);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('April 2024'), findsNothing);
    expect(tester.takeException(), isNull);

    // At the very end of the page the rail marks the last month, though
    // January cannot reach the top.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -9000));
    await tester.pumpAndSettle();
    Color? ink(String month) =>
        tester.widget<Text>(find.text(month)).style?.color;
    expect(ink('Jan'), AppColors.onAccent);
    expect(ink('May'), isNot(AppColors.onAccent));

    // The title lists the years, plainly; another year shows.
    await tester.tap(find.text('2024').first);
    await tester.pumpAndSettle();
    expect(find.text('2023'), findsOneWidget);
    expect(find.text('Pick a month'), findsNothing);
    await tester.tap(find.text('2023'));
    await tester.pumpAndSettle();
    expect(find.text('MAY · 1'), findsOneWidget);
    // In place, not as a new page: the other year's squares are gone.
    expect(find.text('DECEMBER · 12'), findsNothing);
    expect(find.byType(YearPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the page: waiting apart, months as lists, chips narrow it', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(411, 2600)
      ..devicePixelRatio = 1;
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
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 1, 10);
    repo.emitOwn([
      for (var i = 0; i < 7; i++)
        _c('m$i', title: 'This month $i', createdAt: thisMonth),
      _c(
        'w',
        title: 'Waits',
        createdAt: thisMonth.add(const Duration(hours: 1)),
        openAt: now.add(const Duration(days: 40)),
      ),
      _c('old', title: 'Long ago', createdAt: DateTime(now.year - 2, 3, 3)),
    ]);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider.value(value: favorites),
          ChangeNotifierProvider(create: (_) => CurrentLocation()),
          ChangeNotifierProvider(create: (_) => MapFocus()),
        ],
        child: testApp(home: const Scaffold(body: HistoryPage())),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('WAITING · 1'), findsOneWidget);
    expect(find.text('Waiting'), findsOneWidget);
    // In the Waiting block, in its month, and in Today as the next one
    // to open; nothing left today, so Today asks for a capsule.
    expect(find.text('Waits'), findsNWidgets(3));
    expect(find.textContaining('Opens next'), findsOneWidget);
    expect(find.text('Leave a capsule'), findsOneWidget);
    // Five of the month's eight, and a way to the rest.
    expect(find.textContaining('This month '), findsNWidgets(4));
    expect(find.textContaining('Show all 8 from'), findsOneWidget);
    expect(find.text('Other years'), findsOneWidget);
    expect(find.text('Long ago'), findsNothing);
    expect(find.text('9 capsules'), findsOneWidget);

    await tester.tap(find.text('Waiting'));
    await tester.pumpAndSettle();
    expect(find.text('1 CAPSULE FOUND'), findsOneWidget);
    expect(find.text('Waits'), findsOneWidget);
    expect(find.textContaining('This month '), findsNothing);

    // Holding a capsule opens its menu: a waiting one cannot be shared.
    await tester.longPress(find.text('Waits'));
    await tester.pumpAndSettle();
    expect(find.text('Add to favorites'), findsOneWidget);
    expect(find.text('Share'), findsNothing);
    // The menu's, and the bar's that waits under the page.
    expect(find.text('Delete'), findsNWidgets(2));
    // "Choose several" starts choosing, as on Notifications: the header
    // counts and has Cancel; Delete floats at the bottom.
    await tester.tap(find.text('Choose several'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('My capsules'), findsOneWidget);

    // The sort and filter sheet changes a draft; its button applies it.
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Sort and filter'));
    await tester.pumpAndSettle();
    expect(find.text('Show 9 capsules'), findsOneWidget);
    await tester.tap(find.text('Waiting').last);
    await tester.pumpAndSettle();
    expect(find.text('Show 1 capsule'), findsOneWidget);
    expect(find.text('1 CAPSULE FOUND'), findsNothing, reason: 'a draft');
    await tester.tap(find.text('Show 1 capsule'));
    await tester.pumpAndSettle();
    expect(find.text('1 CAPSULE FOUND'), findsOneWidget);
    // Its chip takes the filter off again.
    await tester.tap(find.bySemanticsLabel('Remove Waiting'));
    await tester.pumpAndSettle();
    expect(find.text('1 CAPSULE FOUND'), findsNothing);
    expect(find.text('Other years'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
