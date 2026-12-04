// The sign-in pages (Figma "20 · Sign in rework"): they fit a small phone
// in every language and theme, say what went wrong under the fields, and
// never tell whether an email has an account.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/session/session_controller.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/core/theme/app_theme.dart';
import 'package:later/data/firebase/firebase_auth_repository.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/auth/auth_controller.dart';
import 'package:later/features/auth/auth_rules.dart';
import 'package:later/features/auth/create_account_page.dart';
import 'package:later/features/auth/email_check_page.dart';
import 'package:later/features/auth/login_page.dart';
import 'package:later/features/auth/profile_setup_page.dart';
import 'package:later/features/auth/reset_password_page.dart';
import 'package:later/features/auth/welcome_page.dart';
import 'package:later/features/auth/widgets/auth_ui.dart';
import 'package:later/features/auth/widgets/legal_notice.dart';
import 'package:later/features/auth/widgets/mail_sent.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

class _World {
  _World() {
    SharedPreferences.setMockInitialValues({});
    session = SessionController(
      auth: auth,
      users: users,
      missingProfileGrace: const Duration(milliseconds: 1),
    )..start();
  }

  final auth = FakeAuthRepository();
  final users = FakeUserRepository();
  late final preferences = PreferencesStore();
  late final SessionController session;

  Widget wrap(Widget child) => MultiProvider(
    providers: [
      Provider<AuthRepository>.value(value: auth),
      Provider<UserRepository>.value(value: users),
      Provider<PreferencesStore>.value(value: preferences),
      ChangeNotifierProvider<SessionController>.value(value: session),
    ],
    child: child,
  );
}

/// The app font, so text widths (and line breaks) are the real ones rather
/// than the wide test font's.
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

/// The Figma frame, so nothing a test taps is below the fold.
void _phone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(411, 914)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _type(WidgetTester tester, int field, String text) =>
    tester.enterText(find.byType(TextField).at(field), text);

void main() {
  setUpAll(_loadAppFont);
  tearDown(() => AppL10n.update(const Locale('en')));

  group('sign-in pages', () {
    final pages = <String, Widget Function()>{
      'welcome': () => const WelcomePage(),
      'log in': () => const LoginPage(),
      'create account': () => const CreateAccountPage(),
      'password reset': () => const ResetPasswordPage(),
      'profile': () => const ProfileSetupPage(),
      'confirm email': () => EmailCheckPage(onDone: () {}),
    };

    for (final locale in AppLocalizations.supportedLocales) {
      for (final dark in [false, true]) {
        testWidgets('fit a 320 dp phone in ${locale.languageCode}, '
            '${dark ? 'dark' : 'light'}', (tester) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          for (final page in pages.entries) {
            final world = _World();
            world.auth.uidsByEmail['alice@later.test'] = 'u1';
            world.auth.emit('u1');
            await tester.pumpWidget(
              world.wrap(
                testApp(
                  home: page.value(),
                  locale: locale,
                  theme: dark ? AppTheme.dark : AppTheme.light,
                ),
              ),
            );
            await tester.pump(const Duration(seconds: 1));
            expect(tester.takeException(), isNull, reason: page.key);
            // The pages' timers (the resend clock, the email poll).
            await tester.pumpWidget(const SizedBox());
          }
        });
      }
    }

    testWidgets('the welcome page offers every way in at once', (tester) async {
      _phone(tester);
      final world = _World();
      await tester.pumpWidget(world.wrap(testApp(home: const WelcomePage())));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Leave a moment\nwhere it happened'), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.textContaining('Log in', findRichText: true), findsWidgets);

      // The second page is a swipe away; the buttons stay.
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Friends open it\nwhen they get there'), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
    });

    testWidgets('log in says what is wrong under the fields', (tester) async {
      _phone(tester);
      final world = _World();
      world.auth.accounts['alice@later.test'] = 'right-password';
      world.auth.uidsByEmail['alice@later.test'] = 'u1';
      await tester.pumpWidget(world.wrap(testApp(home: const LoginPage())));
      expect(find.text('Welcome back'), findsOneWidget);

      await tester.tap(find.text('Log in'));
      await tester.pump();
      expect(find.text('Type your email.'), findsOneWidget);

      await _type(tester, 0, 'alice@later.test');
      await tester.pump();
      expect(find.text('Type your email.'), findsNothing, reason: 'retyped');

      await _type(tester, 1, 'wrong');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      // The fake server's words; the real ones are checked below.
      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(world.auth.currentUid, isNull);

      await _type(tester, 1, 'right-password');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(world.auth.currentUid, 'u1');
    });

    testWidgets('log in as the first page (after a log-out) has no way '
        'back; opened from the welcome page it has', (tester) async {
      _phone(tester);
      final world = _World();
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        world.wrap(
          MaterialApp(
            navigatorKey: nav,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            // Old pages still lie over it when it is first built.
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => const SizedBox()),
            onGenerateInitialRoutes: (_) => [
              MaterialPageRoute<void>(builder: (_) => const LoginPage()),
              MaterialPageRoute<void>(builder: (_) => const Scaffold()),
            ],
          ),
        ),
      );
      nav.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.bySemanticsLabel('Back'), findsNothing);

      unawaited(
        nav.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Back'), findsOneWidget);
    });

    testWidgets('the password is hidden until the eye is pressed', (
      tester,
    ) async {
      _phone(tester);
      final world = _World();
      await tester.pumpWidget(world.wrap(testApp(home: const LoginPage())));
      TextField password() =>
          tester.widget<TextField>(find.byType(TextField).at(1));
      expect(password().obscureText, isTrue);
      expect(password().enableSuggestions, isFalse);
      expect(password().autocorrect, isFalse);
      await tester.tap(find.bySemanticsLabel('Show password'));
      await tester.pumpAndSettle();
      expect(password().obscureText, isFalse);
    });

    testWidgets('create account: the strength shows, then the account is '
        'made and marked for its email check', (tester) async {
      _phone(tester);
      final world = _World();
      await tester.pumpWidget(
        world.wrap(testApp(home: const CreateAccountPage())),
      );
      expect(find.text('Create your account'), findsOneWidget);
      await _type(tester, 0, 'new@later.test');
      await _type(tester, 1, 'abc');
      await tester.pump();
      expect(find.text('Too short'), findsOneWidget);
      await _type(tester, 1, '12345678');
      await tester.pump();
      expect(find.text('Easy to guess'), findsOneWidget);
      await _type(tester, 1, 'lisbon-tram-28');
      await tester.pump();
      expect(find.text('Good password'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(world.auth.currentUid, isNotNull);
      expect(world.auth.calls, ['create:new@later.test', 'verify']);
      expect(world.users.profiles, isEmpty);
    });

    testWidgets('password reset says the same for any email', (tester) async {
      _phone(tester);
      final world = _World();
      await tester.pumpWidget(
        world.wrap(
          testApp(home: const ResetPasswordPage(email: 'nobody@later.test')),
        ),
      );
      expect(find.text('Forgot your password?'), findsOneWidget);
      await tester.tap(find.text('Send the link'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Check your inbox'), findsOneWidget);
      expect(
        find.text(
          'If there is a Later account for nobody@later.test, a link to '
          'choose a new password is on its way.',
        ),
        findsOneWidget,
      );
      expect(world.auth.calls, ['reset:nobody@later.test']);

      // Another one only after a minute.
      expect(find.textContaining('send it again in 1:00'), findsOneWidget);
      await tester.tap(find.textContaining('send it again in'));
      await tester.pump();
      expect(world.auth.calls, hasLength(1));
      await tester.pump(const Duration(seconds: 61));
      await tester.tap(find.textContaining('send it again'));
      await tester.pump();
      expect(world.auth.calls, hasLength(2));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the profile step suggests a free username and says when '
        'one is taken', (tester) async {
      _phone(tester);
      final world = _World();
      world.auth.uidsByEmail['alice@later.test'] = 'u1';
      world.auth.currentDisplayName = 'Alice Walker';
      world.auth.emit('u1');
      world.users.takenUsernames.add('bob');
      await tester.pumpWidget(
        world.wrap(testApp(home: const ProfileSetupPage())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Almost there'), findsOneWidget);
      expect(find.text('Alice Walker'), findsOneWidget);
      expect(find.text('alice'), findsOneWidget);
      expect(find.text('@alice is free'), findsOneWidget);
      expect(find.text('A'), findsOneWidget, reason: 'the stamp');

      await _type(tester, 1, 'bob');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.text('@bob is taken'), findsOneWidget);

      await _type(tester, 1, 'alice.w');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(world.users.profiles['u1']!.username, 'alice.w');
      expect(world.users.profiles['u1']!.name, 'Alice Walker');
    });

    testWidgets('confirm email: noticed by itself', (tester) async {
      _phone(tester);
      final world = _World();
      world.auth.uidsByEmail['alice@later.test'] = 'u1';
      world.auth.emit('u1');
      var done = 0;
      await tester.pumpWidget(
        world.wrap(testApp(home: EmailCheckPage(onDone: () => done++))),
      );
      expect(find.text('Confirm your email'), findsOneWidget);
      expect(find.textContaining('alice@later.test'), findsOneWidget);
      expect(find.text('Send again in 1:00'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      expect(done, 0);
      world.auth.emailVerified = true;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(done, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('confirm email can be sent again after a minute', (
      tester,
    ) async {
      _phone(tester);
      final world = _World();
      world.auth.uidsByEmail['alice@later.test'] = 'u1';
      world.auth.emit('u1');
      var done = 0;
      await tester.pumpWidget(
        world.wrap(testApp(home: EmailCheckPage(onDone: () => done++))),
      );
      await tester.pump(const Duration(seconds: 61));
      await tester.tap(find.text('Send again'));
      await tester.pump();
      expect(world.auth.calls, ['verify']);
      await tester.pump(const Duration(seconds: 4));
      // There is no way round it: only confirming (or logging out).
      expect(find.text('I’ll do it later'), findsNothing);
      expect(find.text('Log out'), findsOneWidget);
      expect(done, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('AuthRules', () {
    test('emails', () {
      expect(AuthRules.isEmail(' alice@later.test '), isTrue);
      expect(AuthRules.isEmail('alice@later'), isFalse);
      expect(AuthRules.isEmail('alice later@x.io'), isFalse);
      expect(AuthRules.isEmail('@x.io'), isFalse);
    });

    test('only email accounts made since the link is sent must confirm', () {
      final after = AuthRules.confirmEmailFrom.add(const Duration(days: 1));
      final before = AuthRules.confirmEmailFrom.subtract(
        const Duration(days: 1),
      );
      bool must({
        bool hasPassword = true,
        bool verified = false,
        DateTime? createdAt,
      }) => AuthRules.mustConfirmEmail(
        hasPassword: hasPassword,
        verified: verified,
        createdAt: createdAt,
      );
      expect(must(createdAt: after), isTrue);
      expect(must(createdAt: after, verified: true), isFalse);
      expect(
        must(createdAt: after, hasPassword: false),
        isFalse,
        reason: 'Google',
      );
      expect(must(createdAt: before), isFalse, reason: 'never sent a link');
      expect(must(), isFalse, reason: 'unknown: nobody is locked out');
    });

    test('password strength: length first, then variety', () {
      expect(AuthRules.strength(''), 0);
      expect(AuthRules.strength('abc'), 1);
      expect(AuthRules.strength('12345678'), 1, reason: 'well known');
      expect(AuthRules.strength('aaaaaaaaaaaa'), 1, reason: 'one character');
      expect(AuthRules.strength('abcdefgh'), 2);
      expect(AuthRules.strength('lisbon-tram-28'), 3);
      expect(AuthRules.strength('Abcdef12'), 3, reason: 'three kinds');
      expect(AuthRules.strength('correcthorsebattery'), 4);
      expect(AuthRules.acceptsPassword('abcdefgh'), isTrue);
      expect(AuthRules.acceptsPassword('password'), isFalse);
    });
  });

  group('ResendClock', () {
    testWidgets('counts a minute down, then is ready', (tester) async {
      final clock = ResendClock();
      expect(clock.ready, isFalse);
      expect(clock.label, '1:00');
      await tester.pump(const Duration(seconds: 18));
      expect(clock.label, '0:42');
      await tester.pump(const Duration(seconds: 45));
      expect(clock.ready, isTrue);
      clock.dispose();
    });
  });

  group('LegalNotice', () {
    testWidgets('puts the links where the sentence wants them', (tester) async {
      await tester.pumpWidget(
        testApp(home: const Scaffold(body: LegalNotice())),
      );
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .toList();
      expect(texts, [
        'By continuing you agree to the ',
        'Terms of Use',
        ' and the ',
        'Privacy Policy',
      ]);
    });
  });

  group('AuthButton', () {
    testWidgets('busy takes no taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          home: Scaffold(
            body: AuthButton(label: 'Go', busy: true, onPressed: () => taps++),
          ),
        ),
      );
      await tester.tap(find.byType(AuthButton));
      expect(taps, 0);
      expect(find.text('Go'), findsNothing);
    });
  });

  group('messages follow the app language', () {
    test('validation failures', () async {
      final controller = AuthController(
        auth: FakeAuthRepository(),
        users: FakeUserRepository(),
      );
      AppL10n.update(const Locale('de'));
      expect(
        (await controller.login(email: '', password: '')).failure?.message,
        'Gib deine E-Mail-Adresse ein.',
      );
    });

    test('a password the project policy refuses is called too weak', () {
      expect(
        FirebaseAuthRepository.messageFor(
          'password-does-not-meet-requirements',
        ),
        'The password provided is too weak.',
      );
    });

    test('Firebase Auth errors never tell which of the two is wrong', () {
      const one =
          'The email or the password is not right. '
          'Try again, or choose a new password.';
      for (final code in [
        'user-not-found',
        'wrong-password',
        'invalid-credential',
        'INVALID_LOGIN_CREDENTIALS',
      ]) {
        expect(FirebaseAuthRepository.messageFor(code), one, reason: code);
      }
      expect(
        FirebaseAuthRepository.accountMessageFor('wrong-password'),
        'Wrong password.',
      );
      AppL10n.update(const Locale('es'));
      expect(
        FirebaseAuthRepository.messageFor('network-request-failed'),
        'Sin conexión. Inténtalo de nuevo.',
      );
    });
  });
}
