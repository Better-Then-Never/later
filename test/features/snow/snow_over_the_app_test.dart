// The app itself, as it starts: it snows over it, and a change of the
// interface size does not begin a new winter.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/appearance/appearance_controller.dart';
import 'package:later/app/later_app.dart';
import 'package:later/app/session/session_controller.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/settings/settings_store.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_repositories.dart';
import 'snow_test_kit.dart';

void main() {
  testWidgets('it snows over the whole app', (tester) async {
    final settings = await snowSettings();
    final prefs = PreferencesStore();
    await prefs.init();
    final appearance = AppearanceController(prefs);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: appearance),
          ChangeNotifierProvider(
            create: (_) => SettingsStore(FakeSettingsRepository()),
          ),
          // Not started: the splash shows.
          ChangeNotifierProvider(
            create: (_) => SessionController(
              auth: FakeAuthRepository(),
              users: FakeUserRepository(),
            ),
          ),
        ],
        child: const LaterApp(),
      ),
    );
    await letSnow(tester, 1);
    final weather = weatherIn(tester);
    expect(weather.isSnowing, isTrue);
    expect(weather.flakes.isGone, isFalse);

    unawaited(appearance.setUiSize(UiSize.large));
    await letSnow(tester, 1);
    expect(weatherIn(tester), same(weather));

    unawaited(settings.setEnabled(false));
    await letSnow(tester, 1);
    expect(weather.flakes.isGone, isTrue);
  });
}
