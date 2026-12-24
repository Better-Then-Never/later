// Settings > Snow: the row, there in winter only, and the page behind it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/appearance/appearance_controller.dart';
import 'package:later/app/appearance/ui_scale_view.dart';
import 'package:later/app/session/session_controller.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/core/theme/app_theme.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/friends/friends_store.dart';
import 'package:later/features/settings/device_settings_store.dart';
import 'package:later/features/settings/pages/snow_settings_page.dart';
import 'package:later/features/settings/settings_page.dart';
import 'package:later/features/settings/settings_store.dart';
import 'package:later/features/settings/widgets/settings_scaffold.dart';
import 'package:later/features/snow/snow.dart';
import 'package:later/shared/widgets/options/options_section.dart';
import 'package:later/shared/widgets/options/options_settings_row.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

void main() {
  late PreferencesStore prefs;
  late SnowSettings snow;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PreferencesStore();
    await prefs.init();
    snow = SnowSettings(prefs, now: () => DateTime(2026, 12, 24));
  });

  /// A phone with room for the whole page, so that every row is built.
  void onPhone(WidgetTester tester, {double width = 411}) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 4000);
    addTearDown(tester.view.reset);
  }

  group('The row in Settings', () {
    Future<void> pump(WidgetTester tester) async {
      onPhone(tester);
      final auth = FakeAuthRepository()..uidsByEmail['a@x.test'] = 'alice';
      final users = FakeUserRepository()
        ..put(const UserProfile(uid: 'alice', name: 'Alice', username: 'al'));
      final session = SessionController(auth: auth, users: users)..start();
      auth.emit('alice');
      addTearDown(session.dispose);
      final images = FakeImageStorageRepository();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SessionController>.value(value: session),
            Provider<AuthRepository>.value(value: auth),
            Provider<UserRepository>.value(value: users),
            Provider<ImageStorageRepository>.value(value: images),
            ChangeNotifierProvider(
              create: (_) => ProfileImageCache(images, evict: (_) async {}),
            ),
            ChangeNotifierProvider(create: (_) => AppearanceController(prefs)),
            ChangeNotifierProvider(create: (_) => DeviceSettingsStore(prefs)),
            ChangeNotifierProvider(
              create: (_) => SettingsStore(FakeSettingsRepository()),
            ),
            ChangeNotifierProvider(
              create: (_) => FriendsStore(
                friends: FakeFriendsRepository(),
                users: users,
                notifications: FakeNotificationRepository(),
              ),
            ),
            ChangeNotifierProvider.value(value: snow),
          ],
          child: testApp(home: const SettingsPage(), theme: AppTheme.light),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Finder row(String title) => find.widgetWithText(OptionsSettingsRow, title);

    testWidgets('comes after Appearance, with what the switch says', (
      tester,
    ) async {
      await pump(tester);
      final rows = tester
          .widgetList<OptionsSettingsRow>(find.byType(OptionsSettingsRow))
          .map((row) => row.title)
          .toList();
      expect(rows[rows.indexOf('Appearance') + 1], 'Snow');
      expect(rows[rows.indexOf('Snow') + 1], 'Language');
      expect(
        find.descendant(of: row('Snow'), matching: find.text('On')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row('Snow'), matching: find.byType(OptionsDivider)),
        findsOneWidget,
      );

      await tester.tap(find.text('Snow'));
      await tester.pumpAndSettle();
      expect(find.byType(SnowSettingsPage), findsOneWidget);
      await tester.tap(find.widgetWithText(OptionsSwitchRow, 'Snow'));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: row('Snow'), matching: find.text('Off')),
        findsOneWidget,
      );
    });

    testWidgets('is not there in summer', (tester) async {
      snow = SnowSettings(prefs, now: () => DateTime(2026, 7));
      await pump(tester);
      expect(row('Appearance'), findsOneWidget);
      expect(row('Snow'), findsNothing);
    });
  });

  group('SnowSettingsPage', () {
    Widget app({Locale locale = const Locale('en'), Widget? home}) =>
        ChangeNotifierProvider<SnowSettings>.value(
          value: snow,
          child: testApp(
            home: home ?? const SnowSettingsPage(),
            theme: AppTheme.light,
            locale: locale,
          ),
        );

    /// The options of the card under [label], the chosen one in brackets.
    List<String> card(WidgetTester tester, String label) => [
      for (final row in tester.widgetList<SettingsChoiceRow>(
        find.descendant(
          of: find.widgetWithText(OptionsSection, label),
          matching: find.byType(SettingsChoiceRow),
        ),
      ))
        row.selected ? '[${row.title}]' : row.title,
    ];

    Finder option(String label, String title) => find.descendant(
      of: find.widgetWithText(OptionsSection, label),
      matching: find.text(title),
    );

    bool isOn(WidgetTester tester, String title) => tester
        .widget<OptionsSwitchRow>(find.widgetWithText(OptionsSwitchRow, title))
        .value;

    testWidgets('every choice counts at once and outlives a restart', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      expect(card(tester, 'AMOUNT'), ['[Auto]', 'Light', 'Normal', 'Heavy']);
      expect(card(tester, 'SPEED'), ['Calm', '[Normal]', 'Brisk']);
      expect(isOn(tester, 'Snow piles up'), isTrue);
      expect(isOn(tester, 'React to phone movement'), isTrue);

      await tester.tap(option('AMOUNT', 'Heavy'));
      await tester.tap(option('SPEED', 'Calm'));
      await tester.tap(find.text('Snow piles up'));
      await tester.tap(find.text('React to phone movement'));
      await tester.pumpAndSettle();
      expect(snow.amount, SnowAmount.heavy);
      expect(snow.speed, SnowSpeed.calm);
      expect(snow.drifts, isFalse);
      expect(snow.reactsToMovement, isFalse);

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        final restarted = PreferencesStore();
        await restarted.init();
        snow = SnowSettings(restarted, now: () => DateTime(2026, 12, 24));
      });
      await tester.pumpWidget(app());
      expect(card(tester, 'AMOUNT'), ['Auto', 'Light', 'Normal', '[Heavy]']);
      expect(card(tester, 'SPEED'), ['[Calm]', 'Normal', 'Brisk']);
      expect(isOn(tester, 'Snow piles up'), isFalse);
      expect(isOn(tester, 'React to phone movement'), isFalse);
    });

    testWidgets('off hides the rest, on brings it back as it was', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      await tester.tap(option('AMOUNT', 'Light'));
      await tester.tap(find.text('React to phone movement'));
      await tester.tap(find.widgetWithText(OptionsSwitchRow, 'Snow'));
      await tester.pumpAndSettle();
      expect(snow.enabled, isFalse);
      expect(find.byType(SettingsChoiceRow), findsNothing);
      expect(find.byType(OptionsSwitchRow), findsOneWidget);

      await tester.tap(find.widgetWithText(OptionsSwitchRow, 'Snow'));
      await tester.pumpAndSettle();
      expect(snow.enabled, isTrue);
      expect(card(tester, 'AMOUNT'), ['Auto', '[Light]', 'Normal', 'Heavy']);
      expect(isOn(tester, 'React to phone movement'), isFalse);
    });

    for (final (who, features) in [
      ('Android', const FakeAccessibilityFeatures(disableAnimations: true)),
      ('an iPhone', const FakeAccessibilityFeatures(reduceMotion: true)),
    ]) {
      testWidgets('says why nothing falls with motion reduced on $who', (
        tester,
      ) async {
        onPhone(tester);
        final note = find.text(
          'Your phone is set to reduce animations, so no snow falls.',
        );
        await tester.pumpWidget(app());
        expect(note, findsNothing);

        await tester.pumpWidget(const SizedBox());
        tester.platformDispatcher.accessibilityFeaturesTestValue = features;
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(app());
        expect(note, findsOneWidget);
        await tester.tap(find.widgetWithText(OptionsSwitchRow, 'Snow'));
        await tester.pumpAndSettle();
        expect(note, findsNothing);
      });
    }

    testWidgets('a screen reader says each row with its state', (tester) async {
      onPhone(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(app());
      for (final (title, selected) in [('Auto', true), ('Heavy', false)]) {
        expect(
          tester.getSemantics(option('AMOUNT', title)),
          matchesSemantics(
            label: title == 'Auto'
                ? 'Auto\nAs much as this phone can show smoothly'
                : title,
            isButton: true,
            hasSelectedState: true,
            isSelected: selected,
            // The tick.
            isImage: selected,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      for (final (title, hint, isOn) in [
        (
          'Snow piles up',
          'On the menu and the message field. Sweep it off with your finger.',
          true,
        ),
        (
          'React to phone movement',
          'Tilt your phone and the snow goes with it. Uses a little more '
              'battery.',
          true,
        ),
      ]) {
        expect(
          tester.getSemantics(find.text(title)),
          matchesSemantics(
            label: '$title\n$hint',
            hasToggledState: true,
            isToggled: isOn,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      semantics.dispose();
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('fits a small phone with everything large: $locale', (
        tester,
      ) async {
        onPhone(tester, width: 360);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        // With the note as well.
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          app(
            locale: locale,
            home: UiScaleView(
              scale: UiSize.large.scale,
              child: const SnowSettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // An overflow would have failed the test by now. Everything is built:
        expect(find.byType(SettingsChoiceRow), findsNWidgets(7));
        expect(find.byType(OptionsSwitchRow), findsNWidgets(3));
        expect(find.byType(OptionsNote), findsOneWidget);
      });
    }
  });
}
