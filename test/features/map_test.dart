import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/core/theme/app_theme.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/features/map/current_location.dart';
import 'package:later/features/map/map_controller.dart';
import 'package:later/features/map/map_focus.dart';
import 'package:later/features/map/map_page.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/features/capsules/opening/capsule_openings.dart';
import 'package:later/core/l10n/app_dates.dart';
import 'package:later/features/map/widgets/capsule_info_panel.dart';
import 'package:later/features/history/widgets/capsule_square.dart';
import 'package:later/shared/widgets/app_network_image.dart';

import 'package:later/data/models/user_profile.dart';

import '../helpers/capsule_host.dart';
import '../helpers/test_app.dart';
import 'package:later/features/map/map_filter.dart';

Capsule _c(String owner, CapsulePrivacy privacy) => Capsule(
  id: '$owner-${privacy.name}',
  ownerId: owner,
  title: 't',
  privacy: privacy,
  color: CapsuleColor.red,
);

/// The app font, so text widths are the real ones rather than the wide test
/// font's.
Future<void> _loadAppFont() async {
  final loader = FontLoader('Irina');
  for (final face in ['Regular', 'Bold']) {
    final bytes = File(
      'assets/fonts/inria_sans/InriaSans-$face.ttf',
    ).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// A capsule that opens [opensIn] from now (already open when null), left
/// by [owner].
Capsule _panelCapsule({Duration? opensIn, String owner = 'me'}) => Capsule(
  id: 'c',
  ownerId: owner,
  title: 'Picnic by the river',
  privacy: CapsulePrivacy.public,
  color: CapsuleColor.red,
  createdAt: DateTime(2026, 10, 16),
  openAt: opensIn == null ? null : DateTime.now().add(opensIn),
);

/// The info panel at the size the map gives it on a 320 dp phone (the card
/// spans the width less 16 dp on each side).
Widget _panel(
  Capsule capsule, {
  Locale locale = const Locale('en'),
  bool dark = false,
  VoidCallback? onMoreInfo,
  CapsuleOpenings? openings,
}) => capsuleHost(
  openings: openings,
  people: const [UserProfile(uid: 'bob', name: 'Bob Stone', username: 'bob')],
  child: testApp(
    locale: locale,
    theme: dark ? AppTheme.dark : AppTheme.light,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 320 - 32,
          height: CapsuleInfoPanel.minHeight,
          child: CapsuleInfoPanel(
            capsule: capsule,
            onMoreInfo: (_) => onMoreInfo?.call(),
          ),
        ),
      ),
    ),
  ),
);

/// The panel capsule's day as the card writes it (no year in this year).
String _left() =>
    AppDates.compact(DateTime(2026, 10, 16), 'en', DateTime.now());

const _locked = Duration(days: 12, hours: 23, minutes: 59, seconds: 59);

void main() {
  test('a source or layer the map has already is no set-up error', () {
    expect(
      mapAlreadyHas(
        PlatformException(
          code: 'layerAlreadyExists',
          message: 'Layer with id heat already exists.',
        ),
      ),
      isTrue,
    );
    expect(
      mapAlreadyHas(PlatformException(code: 'sourceAlreadyExists')),
      isTrue,
    );
    // One that is missing still is.
    expect(mapAlreadyHas(PlatformException(code: 'sourceNotFound')), isFalse);
    expect(mapAlreadyHas(StateError('x')), isFalse);
  });

  setUpAll(_loadAppFont);

  group('capsule info panel', () {
    testWidgets('counts down to a locked capsule', (tester) async {
      await tester.pumpWidget(
        _panel(
          _panelCapsule(
            opensIn: const Duration(days: 2, hours: 3, minutes: 30),
          ),
        ),
      );
      expect(find.textContaining('Opens in 2d 3h'), findsOneWidget);
      expect(find.text('Locked'), findsOneWidget);
      // Your own capsule: when you left it, and the day it opens.
      expect(find.text('Left ${_left()}'), findsOneWidget);
      expect(find.textContaining('Opens on '), findsOneWidget);
      // A locked capsule never shows its photo: no button to open it.
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('names who left a locked capsule', (tester) async {
      await tester.pumpWidget(
        _panel(_panelCapsule(owner: 'bob', opensIn: _locked)),
      );
      await tester.pump();
      // The first name, so the date fits.
      expect(find.text('Left by Bob · ${_left()}'), findsOneWidget);
    });

    test('the wait line runs from the day it was left to the day it opens', () {
      final c = Capsule(
        id: 'w',
        ownerId: 'me',
        title: 'w',
        privacy: CapsulePrivacy.public,
        color: CapsuleColor.red,
        createdAt: DateTime(2026, 1, 1),
        openAt: DateTime(2026, 1, 11),
      );
      expect(CapsuleInfoPanel.waitDone(c, DateTime(2026, 1, 1)), 0);
      expect(
        CapsuleInfoPanel.waitDone(c, DateTime(2026, 1, 6)),
        closeTo(0.5, 0.001),
      );
      expect(CapsuleInfoPanel.waitDone(c, DateTime(2027, 1, 1)), 1);
    });

    test('says when an open capsule opened', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      final now = DateTime(2026, 6, 14, 18);
      Capsule opened(DateTime? at) => Capsule(
        id: 'o',
        ownerId: 'me',
        title: 'o',
        privacy: CapsulePrivacy.public,
        color: CapsuleColor.red,
        openAt: at,
      );
      (String, String?) label(DateTime? at) =>
          CapsuleInfoPanel.openedLabel(opened(at), now, l10n);
      expect(label(null), ('Open anytime', null));
      expect(label(DateTime(2026, 6, 14, 9)), ('Opened today', null));
      expect(label(DateTime(2026, 6, 13, 23)), ('Opened yesterday', null));
      // The day goes on its own line, always with the year.
      expect(label(DateTime(2026, 6, 1)), ('Opened on', '1 Jun 2026'));
      expect(label(DateTime(2025, 12, 22)), ('Opened on', '22 Dec 2025'));
    });

    test(
      'the countdown: days and hours, then minutes, seconds last (M-10)',
      () {
        final l10n = lookupAppLocalizations(const Locale('en'));
        String text(Duration d) => CapsuleInfoPanel.formatDuration(d, l10n);
        expect(
          text(const Duration(days: 281, hours: 14, minutes: 19, seconds: 48)),
          '281d 14h',
        );
        expect(text(const Duration(hours: 3, minutes: 5)), '3h 5m');
        expect(text(const Duration(minutes: 5, seconds: 59)), '5m');
        expect(text(const Duration(seconds: 42)), '42s');
        expect(text(const Duration(seconds: -1)), '');
        // In every language: no seconds beyond the last minute.
        for (final (lang, want) in const [
          ('ru', '98д 4ч'),
          ('pl', '98d 4h'),
          ('de', '98T 4h'),
          ('es', '98d 4h'),
        ]) {
          expect(
            CapsuleInfoPanel.formatDuration(
              const Duration(days: 98, hours: 4, minutes: 24, seconds: 31),
              lookupAppLocalizations(Locale(lang)),
            ),
            want,
            reason: lang,
          );
        }
      },
    );

    testWidgets('an open capsule can be opened', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        _panel(_panelCapsule(), onMoreInfo: () => opened++),
      );
      expect(find.text('Open anytime'), findsOneWidget);
      await tester.tap(find.text('Open'));
      expect(opened, 1);
    });

    testWidgets('one not unwrapped yet is yours to open', (tester) async {
      final openings = await testOpenings(since: DateTime(2026, 10, 1));
      final bobs = _panelCapsule(owner: 'bob');
      await tester.pumpWidget(_panel(bobs, openings: openings));
      expect(find.text('Yours to open'), findsOneWidget);
      // Its wrapping, never its photo, until it is unwrapped.
      expect(find.byType(CapsuleSquare), findsOneWidget);
      expect(find.byType(AppNetworkImage), findsNothing);
      await openings.markOpened('me', bobs.id);
      await tester.pump();
      expect(find.text('Open anytime'), findsOneWidget);
      expect(find.byType(CapsuleSquare), findsNothing);
    });

    testWidgets('speaks the app language', (tester) async {
      await tester.pumpWidget(
        _panel(
          _panelCapsule(
            opensIn: const Duration(days: 2, hours: 3, minutes: 30),
          ),
          locale: const Locale('ru'),
        ),
      );
      expect(find.textContaining('Через 2д 3ч'), findsOneWidget);
      expect(find.text('Закрыта'), findsOneWidget);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      for (final dark in [false, true]) {
        testWidgets('fits in ${locale.languageCode}, '
            '${dark ? 'dark' : 'light'}', (tester) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          for (final opensIn in [null, _locked]) {
            await tester.pumpWidget(
              _panel(
                _panelCapsule(opensIn: opensIn),
                locale: locale,
                dark: dark,
              ),
            );
            expect(tester.takeException(), isNull, reason: '$opensIn');
          }
        });
      }
    }
  });

  group('capsule visibility on the map', () {
    bool visible(Capsule c) =>
        MapController.isVisibleTo(c, uid: 'me', friendIds: {'friend'});

    test('own capsules are always visible', () {
      for (final p in CapsulePrivacy.values) {
        expect(visible(_c('me', p)), isTrue, reason: p.name);
      }
    });

    test('public capsules of anyone are visible', () {
      expect(visible(_c('stranger', CapsulePrivacy.public)), isTrue);
    });

    test('friends-only capsules only from friends', () {
      expect(visible(_c('friend', CapsulePrivacy.friends)), isTrue);
      expect(visible(_c('stranger', CapsulePrivacy.friends)), isFalse);
    });

    test('capsules the user made with a friend are visible', () {
      const together = Capsule(
        id: 'together',
        ownerId: 'stranger',
        title: 't',
        privacy: CapsulePrivacy.private,
        color: CapsuleColor.red,
        coAuthors: ['me'],
      );
      expect(visible(together), isTrue);
      expect(
        MapController.isVisibleTo(together, uid: 'other', friendIds: {}),
        isFalse,
      );
    });

    test("other people's private capsules are never visible", () {
      expect(visible(_c('friend', CapsulePrivacy.private)), isFalse);
      expect(visible(_c('stranger', CapsulePrivacy.private)), isFalse);
    });
  });

  group('map filter (B5)', () {
    final now = DateTime(2026, 10, 17);
    Capsule c(
      String owner,
      CapsulePrivacy privacy, {
      CapsuleColor color = CapsuleColor.red,
      DateTime? openAt,
    }) => Capsule(
      id: '$owner-${privacy.name}-${color.name}',
      ownerId: owner,
      title: 't',
      privacy: privacy,
      color: color,
      openAt: openAt,
    );
    bool shows(MapFilter f, Capsule capsule) =>
        f.accepts(capsule, uid: 'me', friendIds: {'friend'}, now: now);

    test(
      'whose: mine, friends\' (also their public ones), everyone else\'s',
      () {
        const mineOnly = MapFilter(owners: {MapOwner.mine});
        expect(shows(mineOnly, c('me', CapsulePrivacy.private)), isTrue);
        expect(shows(mineOnly, c('friend', CapsulePrivacy.public)), isFalse);
        const friendsOnly = MapFilter(owners: {MapOwner.friends});
        expect(shows(friendsOnly, c('friend', CapsulePrivacy.public)), isTrue);
        expect(
          shows(friendsOnly, c('stranger', CapsulePrivacy.public)),
          isFalse,
        );
        const others = MapFilter(owners: {MapOwner.others});
        expect(shows(others, c('stranger', CapsulePrivacy.public)), isTrue);
      },
    );

    test('open or later, and colours (none chosen: all)', () {
      const later = MapFilter(states: {MapOpenState.locked});
      expect(
        shows(later, c('me', CapsulePrivacy.public, openAt: DateTime(2027))),
        isTrue,
      );
      expect(shows(later, c('me', CapsulePrivacy.public)), isFalse);
      const blue = MapFilter(colors: {CapsuleColor.blue});
      expect(
        shows(blue, c('me', CapsulePrivacy.public, color: CapsuleColor.blue)),
        isTrue,
      );
      expect(shows(blue, c('me', CapsulePrivacy.public)), isFalse);
      expect(
        shows(MapFilter.all, c('stranger', CapsulePrivacy.public)),
        isTrue,
      );
    });

    test('kept as text; never empty by accident', () {
      const f = MapFilter(
        owners: {MapOwner.mine, MapOwner.friends},
        states: {MapOpenState.open},
        colors: {CapsuleColor.green},
      );
      expect(MapFilter.decode(f.encode()), f);
      expect(f.activeCount, 3);
      expect(MapFilter.all.isDefault, isTrue);
      expect(MapFilter.decode('||'), MapFilter.all);
      expect(MapFilter.decode('nonsense'), MapFilter.all);
    });
  });

  test('MapFocus hands a capsule over exactly once', () {
    final focus = MapFocus();
    var notified = 0;
    focus.addListener(() => notified++);
    final capsule = _c('me', CapsulePrivacy.public);
    focus.focus(capsule);
    expect(notified, 1);
    expect(focus.take(), capsule);
    expect(focus.take(), isNull);
  });

  test('CurrentLocation notifies only on real changes', () {
    final location = CurrentLocation();
    var notified = 0;
    location.addListener(() => notified++);
    location.update(const GeoPosition(1, 2));
    location.update(const GeoPosition(1, 2));
    location.update(null);
    expect(notified, 1);
    expect(location.position, const GeoPosition(1, 2));
  });

  // Like Android 14+: small text grows by the full factor, large text less.
  const nonlinear130 = _NonlinearScaler(1.3);
  for (final (name, scaler) in [
    ('100 %', TextScaler.noScaling),
    ('130 %', const TextScaler.linear(1.3)),
    ('200 %', const TextScaler.linear(2)),
    ('130 %, nonlinear like Android', nonlinear130),
  ]) {
    testWidgets('the card fits its button with system text at $name', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(411, 914)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final opensIn in [null, _locked]) {
        await tester.pumpWidget(
          capsuleHost(
            child: testApp(
              home: MediaQuery(
                data: MediaQueryData(
                  size: const Size(411, 914),
                  textScaler: scaler,
                ),
                child: Scaffold(
                  body: Builder(
                    builder: (context) => Center(
                      child: SizedBox(
                        width: 379,
                        height: CapsuleInfoPanel.heightFor(context),
                        child: CapsuleInfoPanel(
                          capsule: _panelCapsule(opensIn: opensIn),
                          onMoreInfo: (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'no overflow $opensIn');
        expect(find.text(opensIn == null ? 'Open' : 'Locked'), findsOneWidget);
      }
    });
  }
}

/// Android 14+'s font scaling in short: [factor] up to 20 sp, fading to no
/// growth for large text.
class _NonlinearScaler extends TextScaler {
  const _NonlinearScaler(this.factor);

  final double factor;

  @override
  double scale(double fontSize) =>
      fontSize <= 20 ? fontSize * factor : fontSize + 20 * (factor - 1);

  @override
  double get textScaleFactor => factor;
}
