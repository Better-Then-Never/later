import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/session/session_controller.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/models/user_settings.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/cache_service.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/friends/friends_store.dart';
import 'package:later/features/settings/device_settings_store.dart';
import 'package:later/features/settings/pages/blocked_users_page.dart';
import 'package:later/features/settings/pages/delete_account_page.dart';
import 'package:later/features/settings/pages/device_settings_page.dart';
import 'package:later/features/settings/pages/email_settings_page.dart';
import 'package:later/features/settings/pages/map_data_page.dart';
import 'package:later/features/settings/pages/name_settings_page.dart';
import 'package:later/features/settings/pages/notification_settings_page.dart';
import 'package:later/features/settings/pages/permissions_settings_page.dart';
import 'package:later/features/settings/pages/username_settings_page.dart';
import 'package:later/features/settings/settings_store.dart';
import 'package:later/features/streak/streak_reminder.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/shared/widgets/confirm_dialog.dart';
import 'package:later/shared/loading/later_loading.dart';
import 'package:later/shared/widgets/page_header.dart';
import 'package:later/shared/widgets/pill_v2.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

void main() {
  group('DeviceSettingsStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('remembers choices per user', () async {
      final prefs = PreferencesStore();
      final store = DeviceSettingsStore(prefs)..attach('alice');
      await pumpEventQueue();
      expect(store.mapLook, MapLook.standard);
      expect(store.startCamera, StartCamera.back);

      await store.setMapLook(MapLook.satellite);
      await store.setStartCamera(StartCamera.front);
      store.detach();
      expect(store.mapLook, MapLook.standard);

      store.attach('bob');
      await pumpEventQueue();
      expect(store.mapLook, MapLook.standard, reason: 'another account');
      store.detach();

      store.attach('alice');
      await pumpEventQueue();
      expect(store.mapLook, MapLook.satellite);
      expect(store.startCamera, StartCamera.front);
    });

    test('unknown stored values fall back to the defaults', () {
      expect(MapLook.parse('3d'), MapLook.standard);
      expect(StartCamera.parse(null), StartCamera.back);
      expect(DistanceUnit.parse('leagues'), DistanceUnit.kilometres);
      expect(PhotoQuality.parse(null), PhotoQuality.standard);
    });

    test('units, photo quality and the gallery copy are kept too', () async {
      final store = DeviceSettingsStore(PreferencesStore())..attach('alice');
      await pumpEventQueue();
      expect(store.distanceUnit, DistanceUnit.kilometres);
      expect(store.photoQuality, PhotoQuality.standard);
      expect(store.saveToGallery, isFalse);
      await store.setDistanceUnit(DistanceUnit.miles);
      await store.setPhotoQuality(PhotoQuality.high);
      await store.setSaveToGallery(true);
      store.detach();
      expect(store.distanceUnit, DistanceUnit.kilometres);

      store.attach('alice');
      await pumpEventQueue();
      expect(store.distanceUnit, DistanceUnit.miles);
      expect(store.photoQuality, PhotoQuality.high);
      expect(store.saveToGallery, isTrue);
    });
  });

  group('DeviceSettingsPage', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('no satellite look on the MapLibre map (its tiles have none)', (
      tester,
    ) async {
      final store = DeviceSettingsStore(PreferencesStore())..attach('alice');
      await tester.pumpWidget(
        ChangeNotifierProvider<DeviceSettingsStore>.value(
          value: store,
          child: testApp(home: const DeviceSettingsPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Satellite'), findsNothing);
      expect(find.text('Satellite with labels'), findsNothing);
      expect(find.text('CAMERA'), findsOneWidget);
      store.detach();
    });
  });

  group('CacheService', () {
    test('measures and clears the cache directory', () async {
      final dir = await Directory.systemTemp.createTemp('later_cache_test');
      addTearDown(() async {
        if (dir.existsSync()) await dir.delete(recursive: true);
      });
      await File('${dir.path}/a.jpg').writeAsBytes(List.filled(1000, 1));
      await Directory('${dir.path}/sub').create();
      await File('${dir.path}/sub/b.jpg').writeAsBytes(List.filled(24, 1));

      var downloadsCleared = false;
      final cache = CacheService(
        directory: () async => dir,
        clearDownloads: () async => downloadsCleared = true,
      );
      expect(await cache.size(), greaterThanOrEqualTo(1024));
      await cache.clear();
      expect(dir.listSync(), isEmpty);
      expect(dir.existsSync(), isTrue);
      expect(downloadsCleared, isTrue);
    });

    test('formats sizes', () {
      expect(CacheService.format(0), '0 B');
      expect(CacheService.format(2048), '2 KB');
      expect(CacheService.format(3 * 1024 * 1024 + 400 * 1024), '3.4 MB');
    });

    test('formats sizes in the app language', () {
      addTearDown(() => AppL10n.update(const Locale('en')));
      const size = 3 * 1024 * 1024 + 400 * 1024;
      AppL10n.update(const Locale('ru'));
      expect(CacheService.format(size), '3,4 МБ');
      AppL10n.update(const Locale('de'));
      expect(CacheService.format(size), '3,4 MB');
      expect(CacheService.format(2048), '2 KB');
    });
  });

  group('NotificationSettingsPage', () {
    testWidgets('switches save, and turning everything off disables the rest', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      final store = SettingsStore(repo, utcOffsetMinutes: () => 0)
        ..attach('alice');
      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsStore>.value(
          value: store,
          child: testApp(home: const NotificationSettingsPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Messages'));
      await tester.pumpAndSettle();
      expect(repo.docs['alice']!.notifications.messages, isFalse);

      await tester.tap(find.text('Push notifications'));
      await tester.pumpAndSettle();
      expect(repo.docs['alice']!.notifications.enabled, isFalse);
      expect(find.text('You get no pushes from Later'), findsOneWidget);

      // Category switches are disabled now.
      await tester.tap(find.text('New followers'));
      await tester.pumpAndSettle();
      expect(repo.docs['alice']!.notifications.follows, isTrue);

      store.detach();
    });

    testWidgets('nothing can change before the saved settings arrive', (
      tester,
    ) async {
      final repo = _SlowSettingsRepository();
      final store = SettingsStore(repo, utcOffsetMinutes: () => 0)
        ..attach('alice');
      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsStore>.value(
          value: store,
          child: testApp(home: const NotificationSettingsPage()),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Push notifications'));
      await tester.tap(find.text('Messages'));
      await tester.pump();
      expect(repo.saves, 0);
      store.detach();
    });

    testWidgets('the streak reminder: this phone, its time, no server push', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      StreakReminder.debugSupported = true;
      addTearDown(() => StreakReminder.debugSupported = null);
      const permissions = MethodChannel(
        'flutter.baseflow.com/permissions/methods',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        permissions,
        (call) async => {Permission.notification.value: 1},
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          permissions,
          null,
        ),
      );
      final repo = FakeSettingsRepository();
      // Turned on before profile v4: the server's evening push.
      await repo.saveNotifications(
        'alice',
        const NotificationSettings(streakReminder: true),
      );
      final store = SettingsStore(repo, utcOffsetMinutes: () => 0)
        ..attach('alice');
      final device = DeviceSettingsStore(PreferencesStore())..attach('alice');
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SettingsStore>.value(value: store),
            ChangeNotifierProvider<DeviceSettingsStore>.value(value: device),
          ],
          child: testApp(home: const NotificationSettingsPage()),
        ),
      );
      await tester.pumpAndSettle();

      final reminder = find.text('Streak reminder');
      await tester.scrollUntilVisible(reminder, 100);
      expect(reminder, findsOneWidget);
      expect(
        find.text(
          'Every day at 8:00 PM, unless a capsule already counts today',
        ),
        findsOneWidget,
      );
      // On the Streak label and in its footer.
      expect(find.textContaining('This phone only'), findsNWidgets(2));
      expect(find.text('Time'), findsNothing);

      await tester.ensureVisible(reminder);
      await tester.pumpAndSettle();
      await tester.tap(reminder);
      await tester.pumpAndSettle();
      expect(device.streakReminder, isTrue);
      expect(repo.docs['alice']!.notifications.streakReminder, isFalse);
      await tester.scrollUntilVisible(find.text('Time'), 100);
      expect(find.text('Time'), findsOneWidget);

      store.detach();
      device.detach();
    });

    testWidgets('quiet hours show their times when on', (tester) async {
      final repo = FakeSettingsRepository();
      final store = SettingsStore(repo, utcOffsetMinutes: () => 0)
        ..attach('alice');
      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsStore>.value(
          value: store,
          child: testApp(home: const NotificationSettingsPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('From'), findsNothing);

      await tester.scrollUntilVisible(find.text('Quiet hours'), 100);
      await tester.ensureVisible(find.text('Quiet hours'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quiet hours'));
      await tester.pumpAndSettle();
      expect(repo.docs['alice']!.notifications.quietHours.enabled, isTrue);
      await tester.scrollUntilVisible(find.text('Until'), 100);
      expect(find.text('From'), findsOneWidget);
      expect(find.text('10:00 PM'), findsOneWidget);
      store.detach();
    });
  });

  group('Account pages', () {
    late FakeAuthRepository auth;
    late FakeUserRepository users;
    late SessionController session;

    setUp(() async {
      auth = FakeAuthRepository();
      auth.accounts['a@x.test'] = 'secret1';
      auth.uidsByEmail['a@x.test'] = 'alice';
      auth.emit('alice');
      users = FakeUserRepository()
        ..put(const UserProfile(uid: 'alice', name: 'Alice', username: 'alice'))
        ..takenUsernames.addAll(['alice', 'bob']);
      session = SessionController(auth: auth, users: users)..start();
      await pumpEventQueue();
    });

    tearDown(() => session.dispose());

    Widget app(Widget home) => MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionController>.value(value: session),
        Provider<AuthRepository>.value(value: auth),
        Provider<UserRepository>.value(value: users),
      ],
      child: testApp(home: home),
    );

    testWidgets('Name: the field holds the name, Save in the header saves it', (
      tester,
    ) async {
      await tester.pumpWidget(app(const NameSettingsPage()));
      await tester.pumpAndSettle();
      expect(find.text('5 / 40'), findsOneWidget);
      expect(find.byType(PageHeaderTextButton), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Alice Walker');
      await tester.pumpAndSettle();
      expect(find.text('12 / 40'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(users.profiles['alice']!.name, 'Alice Walker');
      // The toast goes by itself.
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Username: says whether the typed name is free', (
      tester,
    ) async {
      await tester.pumpWidget(app(const UsernameSettingsPage()));
      await tester.pumpAndSettle();
      expect(find.text('5 / 30'), findsOneWidget);
      expect(find.textContaining('is free'), findsNothing);

      await tester.enterText(find.byType(TextField), 'alicewalker');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('@alicewalker is free'), findsOneWidget);
      expect(find.text('11 / 30'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'bob');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('@bob is taken'), findsOneWidget);
      // Save is off while someone else has the name.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(users.profiles['alice']!.username, 'alice');

      // The user's own name: nothing to say.
      await tester.enterText(find.byType(TextField), 'alice');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.textContaining('is free'), findsNothing);
      expect(find.textContaining('is taken'), findsNothing);
    });

    testWidgets('Email: fields and the pill, or only a note with Google', (
      tester,
    ) async {
      await tester.pumpWidget(app(const EmailSettingsPage()));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Send confirmation link'), findsOneWidget);
      expect(find.text('Your password confirms it is you.'), findsOneWidget);

      auth.hasPassword = false;
      await tester.pumpWidget(app(const EmailSettingsPage()));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(PillV2), findsNothing);
      expect(find.textContaining('comes from your Google account'), findsOne);
    });

    testWidgets('Delete account: the warning, the red pill, the confirm', (
      tester,
    ) async {
      await tester.pumpWidget(app(const DeleteAccountPage()));
      await tester.pumpAndSettle();
      expect(find.textContaining('This cannot be undone'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      final pill = tester.widget<PillV2>(find.byType(PillV2));
      expect(pill.danger, isTrue);
      expect(pill.label, 'Delete my account');

      await tester.tap(find.byType(PillV2));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmDialog), findsOneWidget);
    });
  });

  group('MapDataPage', () {
    testWidgets('the sources, the map links and the licenses', (tester) async {
      await tester.pumpWidget(testApp(home: const MapDataPage()));
      await tester.pumpAndSettle();
      expect(find.text('MAP DATA'), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);
      expect(find.text('Improve this map'), findsOneWidget);
      expect(find.text('Map rendered with MapLibre'), findsOneWidget);
      expect(find.text('Open-source licenses'), findsOneWidget);
    });
  });

  group('BlockedUsersPage', () {
    late FakeFriendsRepository friendsRepo;
    late FakeUserRepository users;
    late FriendsStore friends;

    Future<void> pump(WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      friends = FriendsStore(
        friends: friendsRepo,
        users: users,
        notifications: FakeNotificationRepository(),
      )..attach('me');
      addTearDown(friends.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: friends),
            Provider<UserRepository>.value(value: users),
            ChangeNotifierProvider(create: (_) => UserDirectory(users)),
            ChangeNotifierProvider(
              create: (_) => ProfileImageCache(FakeImageStorageRepository()),
            ),
          ],
          child: testApp(home: const BlockedUsersPage()),
        ),
      );
      await tester.pumpAndSettle();
    }

    setUp(() {
      friendsRepo = FakeFriendsRepository();
      users = FakeUserRepository()
        ..put(const UserProfile(uid: 'me', name: 'Me', username: 'me'))
        ..put(const UserProfile(uid: 'ben', name: 'Ben', username: 'benf'));
    });

    testWidgets('nobody blocked: the empty card', (tester) async {
      await pump(tester);
      expect(find.text('Nobody is blocked'), findsOneWidget);
      expect(find.textContaining('Block someone'), findsOneWidget);
      expect(find.byType(PillV2), findsNothing);
    });

    testWidgets('a blocked person with an Unblock pill', (tester) async {
      friendsRepo.blocks.add('me>ben');
      await pump(tester);
      expect(find.text('Ben'), findsOneWidget);
      expect(find.text('Unblock'), findsOneWidget);
      expect(find.text('Nobody is blocked'), findsNothing);
    });
  });

  group('PermissionsSettingsPage', () {
    testWidgets('the loader, then a row per permission with its state', (
      tester,
    ) async {
      const permissions = MethodChannel(
        'flutter.baseflow.com/permissions/methods',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        permissions,
        (call) async => call.method == 'checkPermissionStatus'
            ? (call.arguments == Permission.camera.value ? 1 : 0)
            : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          permissions,
          null,
        ),
      );
      await tester.pumpWidget(testApp(home: const PermissionsSettingsPage()));
      // Rows in their shape while the statuses are read (Figma "Loading
      // states").
      expect(find.byType(SkeletonRowsCard), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(SkeletonRowsCard), findsNothing);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Granted'), findsOneWidget);
      expect(find.text('Denied'), findsNWidgets(2));
      expect(find.byType(Switch), findsNWidgets(3));
    });
  });
}

/// Never delivers the saved settings (a slow or offline first load).
class _SlowSettingsRepository extends FakeSettingsRepository {
  int saves = 0;

  @override
  Stream<UserSettings> watch(String uid) =>
      StreamController<UserSettings>().stream;

  @override
  Future<void> saveNotifications(
    String uid,
    NotificationSettings settings,
  ) async => saves++;
}
