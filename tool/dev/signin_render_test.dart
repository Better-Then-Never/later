// Renders the sign-in pages to PNG files (build/signin/*.png) at the Figma
// frame's size (411 x 914) with the real fonts and pictures, to compare
// them with the design (Figma "20 · Sign in rework"). Not part of the
// test suite:
//
//   flutter test tool/dev/signin_render_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/session/session_controller.dart';
import 'package:later/core/assets/app_assets.dart';
import 'package:later/core/theme/app_text_styles.dart';
import 'package:later/core/theme/app_theme.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/auth/create_account_page.dart';
import 'package:later/features/auth/email_check_page.dart';
import 'package:later/features/auth/login_page.dart';
import 'package:later/features/auth/profile_setup_page.dart';
import 'package:later/features/auth/reset_password_page.dart';
import 'package:later/features/auth/welcome_page.dart';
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

void main() {
  final shot = GlobalKey();

  setUpAll(() async {
    await _font(kAppFontFamily, [
      'assets/fonts/inria_sans/InriaSans-Regular.ttf',
      'assets/fonts/inria_sans/InriaSans-Bold.ttf',
    ]);
    await _font('InriaSerif', ['assets/fonts/inria_serif/InriaSerif-Bold.ttf']);
    await _font('MaterialIcons', [
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    Directory('build/signin').createSync(recursive: true);
    debugDisableShadows = false;
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    bool dark = false,
    Size size = const Size(411, 914),
    void Function(FakeAuthRepository auth, FakeUserRepository users)? arrange,
  }) async {
    debugDisableShadows = false;
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthRepository();
    final users = FakeUserRepository();
    auth.uidsByEmail['alice@later.test'] = 'u1';
    auth.emit('u1');
    arrange?.call(auth, users);
    final session = SessionController(
      auth: auth,
      users: users,
      missingProfileGrace: const Duration(milliseconds: 1),
    )..start();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: auth),
          Provider<UserRepository>.value(value: users),
          Provider<PreferencesStore>(create: (_) => PreferencesStore()),
          ChangeNotifierProvider<SessionController>.value(value: session),
        ],
        child: RepaintBoundary(
          key: shot,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: const EdgeInsets.only(top: 44, bottom: 24),
              viewPadding: const EdgeInsets.only(top: 44, bottom: 24),
            ),
            child: testApp(
              home: page,
              theme: dark ? AppTheme.dark : AppTheme.light,
            ),
          ),
        ),
      ),
    );
    // The pictures' images decode outside the fake clock.
    await tester.runAsync(() async {
      final context = tester.element(find.byType(Scaffold).first);
      for (final asset in [...AppIcons.all, AppImages.laterLogo]) {
        await precacheImage(AssetImage(asset), context);
      }
    });
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> save(WidgetTester tester, String name) async {
    final boundary =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        'build/signin/$name.png',
      ).writeAsBytesSync(data!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  }

  Future<void> type(WidgetTester tester, int field, String text) =>
      tester.enterText(find.byType(TextField).at(field), text);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('welcome, three pages ($mode)', (tester) async {
      for (var i = 0; i < 3; i++) {
        await pump(tester, const WelcomePage(), dark: dark);
        for (var j = 0; j < i; j++) {
          await tester.drag(find.byType(PageView), const Offset(-400, 0));
          await tester.pumpAndSettle();
        }
        await save(tester, 'welcome_${i + 1}_$mode');
      }
    });

    testWidgets('log in ($mode)', (tester) async {
      await pump(tester, const LoginPage(), dark: dark);
      await type(tester, 0, 'alice@later.test');
      await type(tester, 1, 'right-password');
      await tester.pump();
      await save(tester, 'login_$mode');

      await pump(tester, const LoginPage(), dark: dark);
      await type(tester, 0, 'alice@later.test');
      await type(tester, 1, 'wrong');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      await save(tester, 'login_error_$mode');
    });

    testWidgets('create account ($mode)', (tester) async {
      await pump(tester, const CreateAccountPage(), dark: dark);
      await type(tester, 0, 'alice@later.test');
      await type(tester, 1, 'lisbon-tram-28');
      await tester.tap(find.bySemanticsLabel('Show password'));
      await tester.pumpAndSettle();
      await save(tester, 'create_account_$mode');
    });

    testWidgets('profile ($mode)', (tester) async {
      await pump(
        tester,
        const ProfileSetupPage(),
        dark: dark,
        arrange: (auth, users) => auth.currentDisplayName = 'Alice Walker',
      );
      await type(tester, 1, 'alicewalker');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 300));
      await save(tester, 'profile_$mode');
    });

    testWidgets('confirm email ($mode)', (tester) async {
      await pump(tester, EmailCheckPage(onDone: () {}), dark: dark);
      await save(tester, 'confirm_email_$mode');
    });

    testWidgets('password reset ($mode)', (tester) async {
      await pump(
        tester,
        const ResetPasswordPage(email: 'alice@later.test'),
        dark: dark,
      );
      await save(tester, 'reset_$mode');

      await pump(
        tester,
        const ResetPasswordPage(email: 'alice@later.test'),
        dark: dark,
      );
      await tester.tap(find.text('Send the link'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await save(tester, 'reset_sent_$mode');
    });
  }

  testWidgets('welcome on a small phone (360 x 640)', (tester) async {
    await pump(tester, const WelcomePage(), size: const Size(360, 640));
    await save(tester, 'welcome_small');
  });
}
