// Golden images of a few shared widgets, rendered with the app font, so
// unintended visual changes show up as test failures.
//
// Update after an intended change: flutter test --update-goldens test/goldens
// Goldens depend on the host's font rasteriser: they were generated on
// Windows; on other platforms run with --update-goldens first or skip the
// `golden` tag (flutter test --exclude-tags golden).
@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/theme/app_text_styles.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/data/services/geocoding_service.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/friends/widgets/requests/friend_requests_received_row.dart';
import 'package:later/features/history/widgets/history_capsule_row.dart';
import 'package:later/features/map/current_location.dart';
import 'package:later/features/profile/widgets/image_options_sheet.dart';
import 'package:later/features/stamps/new_stamp_moment.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/shared/widgets/user/profile_stamp.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/features/settings/device_settings_store.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
    );
  }
  await loader.load();
}

/// The app font, plus Material Icons from the Flutter SDK (tests render
/// icons as boxes otherwise).
Future<void> _loadFonts() async {
  await _loadFont(kAppFontFamily, [
    'assets/fonts/inria_sans/InriaSans-Regular.ttf',
    'assets/fonts/inria_sans/InriaSans-Bold.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final icons = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  if (flutterRoot != null && icons.existsSync()) {
    await _loadFont('MaterialIcons', [icons.path]);
  }
}

/// Decodes every asset image on screen so it appears in the golden.
Future<void> _precacheImages(WidgetTester tester) async {
  // Picture lookups (fake, immediate) finish first: avatars then show their
  // final image, not the skeleton of a pending lookup.
  await tester.pump();
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final image = element.widget as Image;
      await precacheImage(image.image, element);
    }
  });
  await tester.pump();
}

/// Fixed place name instead of the platform geocoder.
class _FixedGeocoding extends GeocodingService {
  @override
  Future<String?> placeName(GeoPosition position) async => 'Mountain View';
}

Widget _app(Widget child) => MultiProvider(
  providers: [
    Provider<GeocodingService>(create: (_) => _FixedGeocoding()),
    ChangeNotifierProvider(
      create: (_) =>
          CurrentLocation()..update(const GeoPosition(37.42, -122.08)),
    ),
    ChangeNotifierProvider(
      create: (_) => ProfileImageCache(FakeImageStorageRepository()),
    ),
    ChangeNotifierProvider(
      create: (_) => DeviceSettingsStore(PreferencesStore()),
    ),
    ChangeNotifierProvider(
      create: (_) => UserDirectory(
        FakeUserRepository()..put(
          const UserProfile(
            uid: 'dave',
            name: 'Dave Miller',
            username: 'davem',
          ),
        ),
      ),
    ),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: ThemeData(fontFamily: kAppFontFamily),
    home: Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      // Laid out like in the app's lists: full width, natural height.
      body: ListView(
        padding: const EdgeInsets.only(top: 40),
        children: [child],
      ),
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> phone(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
  }

  testWidgets('capsule row of My capsules', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      _app(
        HistoryCapsuleRow(
          now: DateTime(2026, 12, 7, 12),
          capsule: Capsule(
            id: 'c1',
            ownerId: 'me',
            title: 'Beach day',
            privacy: CapsulePrivacy.public,
            color: CapsuleColor.yellow,
            location: const GeoPosition(37.35, -121.95),
            createdAt: DateTime(2026, 10, 15),
            openAt: DateTime(2026, 12, 19, 16),
            placeName: 'Kraków',
          ),
          isFavorite: true,
          onFavoriteTap: () {},
        ),
      ),
    );
    await _precacheImages(tester);
    await expectLater(
      find.byType(HistoryCapsuleRow),
      matchesGoldenFile('history_capsule_row.png'),
    );
  });

  testWidgets('received friend request row', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.all(15),
          child: FriendRequestsReceivedRow(
            uid: 'dave',
            name: 'Dave Miller',
            username: 'davem',
            mutualFriends: 3,
            onTap: () {},
            onAccept: () {},
            onReject: () {},
          ),
        ),
      ),
    );
    await _precacheImages(tester);
    await expectLater(
      find.byType(FriendRequestsReceivedRow),
      matchesGoldenFile('friend_request_received_row.png'),
    );
  });

  testWidgets('image options sheet', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      _app(
        const ImageOptionsSheet(
          title: 'Profile picture',
          deleteLabel: 'Delete profile icon',
        ),
      ),
    );
    await _precacheImages(tester);
    await expectLater(
      find.byType(ImageOptionsSheet),
      matchesGoldenFile('image_options_sheet.png'),
    );
  });

  testWidgets('new stamp (Figma 7039:1172)', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      _app(
        Center(
          child: NewStampMoment(
            town: 'Gdańsk',
            number: 22,
            color: CapsuleColor.orange,
            countryCode: 'PL',
            day: DateTime(2026, 10, 20),
          ),
        ),
      ),
    );
    // The stamp lands.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(NewStampMoment),
      matchesGoldenFile('new_stamp_moment.png'),
    );
  });

  testWidgets('profile stamps: six shapes, a few colours (Figma 7177:3811)', (
    tester,
  ) async {
    await phone(tester);
    Widget row(List<ProfileStampStyle> styles) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in styles)
          ProfileStamp(style: s, size: 52, initial: 'A', caption: 'alice'),
      ],
    );
    await tester.pumpWidget(
      _app(
        ColoredBox(
          key: const ValueKey('stamps'),
          color: const Color(0xFFF2F2F2),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row([
                  for (final s in StampShape.values)
                    ProfileStampStyle(shape: s),
                ]),
                const SizedBox(height: 16),
                row([
                  for (final (s, c) in [
                    (StampShape.classic, 'green'),
                    (StampShape.round, 'yellow'),
                    (StampShape.soft, 'blue'),
                    (StampShape.rounded, 'paper'),
                    (StampShape.ticket, 'forest'),
                    (StampShape.polaroid, 'black'),
                  ])
                    ProfileStampStyle(shape: s, color: StampColor.named(c)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('stamps')),
      matchesGoldenFile('profile_stamps.png'),
    );
  });
}
