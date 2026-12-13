import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/router/app_link_handler.dart';
import 'package:later/app/session/session_controller.dart';
import 'package:later/core/errors/app_failure.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/features/auth/auth_controller.dart';
import 'package:later/features/settings/account_settings.dart';

import '../fakes/fake_repositories.dart';

class _RecordingScope extends SessionScoped {
  final events = <String>[];

  @override
  void attach(String uid) => events.add('attach:$uid');

  @override
  void detach() => events.add('detach');

  @override
  Future<void> beforeSignOut(String uid) async =>
      events.add('beforeSignOut:$uid');
}

/// A cleanup that waits forever, like a Firestore write while offline.
class _FailingUsers extends FakeUserRepository {
  @override
  Stream<UserProfile?> watchProfile(String uid) =>
      Stream.error(StateError('permission-denied'));
}

class _StuckScope extends SessionScoped {
  @override
  void attach(String uid) {}

  @override
  void detach() {}

  @override
  Future<void> beforeSignOut(String uid) => Completer<void>().future;
}

void main() {
  group('SessionController', () {
    late FakeAuthRepository auth;
    late FakeUserRepository users;
    late _RecordingScope scope;
    late SessionController session;

    setUp(() {
      auth = FakeAuthRepository();
      users = FakeUserRepository();
      scope = _RecordingScope();
      session = SessionController(auth: auth, users: users, scoped: [scope])
        ..start();
    });

    tearDown(() => session.dispose());

    test('starts unknown, then follows the auth state', () async {
      expect(
        SessionController(auth: auth, users: users).status,
        SessionStatus.unknown,
        reason: 'before start()',
      );
      await pumpEventQueue();
      expect(session.status, SessionStatus.signedOut);

      users.put(const UserProfile(uid: 'u1', name: 'A', username: 'a'));
      auth.emit('u1');
      await pumpEventQueue();
      expect(session.status, SessionStatus.signedIn);
      expect(session.uid, 'u1');
      expect(session.profile?.username, 'a');
      expect(scope.events, ['attach:u1']);
    });

    test('switching users detaches the previous user first', () async {
      auth.emit('u1');
      await pumpEventQueue();
      auth.emit('u2');
      await pumpEventQueue();
      expect(scope.events, ['attach:u1', 'detach', 'attach:u2']);
      expect(session.profile, isNull, reason: 'u1 profile must not leak');
    });

    test('explicit sign-out cleans up while authenticated', () async {
      auth.emit('u1');
      await pumpEventQueue();
      await session.signOut();
      await pumpEventQueue();
      expect(scope.events, ['attach:u1', 'beforeSignOut:u1', 'detach']);
      expect(session.status, SessionStatus.signedOut);
      expect(session.signedOutByUser, isTrue);
      expect(auth.signOuts, 1);
    });

    test(
      'a cleanup that never finishes does not block sign-out (POL-003)',
      () async {
        final stuck = SessionController(
          auth: auth,
          users: users,
          scoped: [_StuckScope()],
          cleanupTimeout: const Duration(milliseconds: 50),
        )..start();
        auth.emit('u1');
        await pumpEventQueue();
        await stuck.signOut().timeout(const Duration(seconds: 2));
        await pumpEventQueue();
        expect(auth.signOuts, 1);
        expect(stuck.status, SessionStatus.signedOut);
        stuck.dispose();
      },
    );
  });

  group('Missing profile (POL-002)', () {
    test(
      'reported only after the grace period, cleared once created',
      () async {
        final auth = FakeAuthRepository();
        final users = FakeUserRepository();
        final session = SessionController(
          auth: auth,
          users: users,
          missingProfileGrace: const Duration(milliseconds: 50),
        )..start();
        auth.emit('u1');
        await pumpEventQueue();
        expect(session.status, SessionStatus.signedIn);
        expect(session.profileMissing, isFalse, reason: 'signup gap');
        expect(
          session.profileKnown,
          isFalse,
          reason: 'the launch picture stays, not the home screen (M-07)',
        );

        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(session.profileMissing, isTrue);
        expect(session.profileKnown, isTrue);

        expect(
          await AccountSettings.completeProfile(
            users,
            auth,
            'u1',
            name: ' ',
            username: 'ann',
          ),
          isA<ValidationFailure>(),
        );
        expect(
          await AccountSettings.completeProfile(
            users,
            auth,
            'u1',
            name: 'Ann',
            username: ' Ann ',
          ),
          isNull,
        );
        await pumpEventQueue();
        expect(session.profileMissing, isFalse);
        expect(session.profile!.username, 'ann');
        session.dispose();
      },
    );

    test('a profile that arrives in time never counts as missing', () async {
      final auth = FakeAuthRepository();
      final users = FakeUserRepository();
      final session = SessionController(
        auth: auth,
        users: users,
        missingProfileGrace: const Duration(milliseconds: 50),
      )..start();
      auth.emit('u2');
      await pumpEventQueue();
      expect(session.profileKnown, isFalse);
      await users.createProfile(uid: 'u2', name: 'B', username: 'bee');
      await pumpEventQueue();
      expect(session.profileKnown, isTrue, reason: 'home from here on');
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(session.profileMissing, isFalse);
      auth.emit(null);
      await pumpEventQueue();
      expect(session.profileMissing, isFalse);
      session.dispose();
    });

    test(
      'a profile stream that fails never keeps the launch picture',
      () async {
        final auth = FakeAuthRepository();
        final session = SessionController(
          auth: auth,
          users: _FailingUsers(),
          missingProfileGrace: const Duration(milliseconds: 50),
        )..start();
        auth.emit('u3');
        await pumpEventQueue();
        expect(session.profileKnown, isTrue);
        expect(session.profileMissing, isFalse);
        // ...and never opens the app without a profile: "try again".
        expect(session.profileFailed, isTrue);
        session.retryProfile();
        expect(session.profileFailed, isFalse, reason: 'reading again');
        await pumpEventQueue();
        expect(session.profileFailed, isTrue);
        session.dispose();
      },
    );
  });

  group('A new account goes straight to the profile step', () {
    test('no grace wait when the account is known to be new', () async {
      final auth = FakeAuthRepository();
      final users = FakeUserRepository();
      final session = SessionController(
        auth: auth,
        users: users,
        missingProfileGrace: const Duration(minutes: 1),
      )..start();
      await pumpEventQueue();
      session.expectNoProfile();
      auth.emit('new');
      await pumpEventQueue();
      expect(session.profileMissing, isTrue);
      expect(session.profileKnown, isTrue);

      // The next account on this phone waits as usual.
      auth.emit(null);
      await pumpEventQueue();
      auth.emit('old');
      await pumpEventQueue();
      expect(session.profileMissing, isFalse);
      session.dispose();
    });

    test('told after the sign-in (Google): the wait is cut short', () async {
      final auth = FakeAuthRepository();
      final session = SessionController(
        auth: auth,
        users: FakeUserRepository(),
        missingProfileGrace: const Duration(minutes: 1),
      )..start();
      auth.emit('g1');
      await pumpEventQueue();
      expect(session.profileMissing, isFalse);
      session.expectNoProfile();
      expect(session.profileMissing, isTrue);
      session.dispose();
    });

    test('taken back when the account was not made', () async {
      final auth = FakeAuthRepository();
      final session = SessionController(
        auth: auth,
        users: FakeUserRepository(),
        missingProfileGrace: const Duration(minutes: 1),
      )..start();
      await pumpEventQueue();
      session
        ..expectNoProfile()
        ..expectNoProfile(false);
      auth.emit('u1');
      await pumpEventQueue();
      expect(session.profileMissing, isFalse);
      session.dispose();
    });
  });

  group('AuthController', () {
    late FakeAuthRepository auth;
    late FakeUserRepository users;
    late AuthController controller;
    late List<bool> newAccount;

    setUp(() {
      auth = FakeAuthRepository();
      users = FakeUserRepository();
      newAccount = [];
      controller = AuthController(
        auth: auth,
        users: users,
        onNewAccount: newAccount.add,
      );
    });

    test('log in checks the fields before asking the server', () async {
      var result = await controller.login(email: '', password: 'x');
      expect(result.failure?.message, 'Type your email.');
      expect(result.field, AuthSlot.email);
      result = await controller.login(email: 'not an email', password: 'x');
      expect(result.failure?.message, 'The email address is not valid.');
      result = await controller.login(email: 'a@b.co', password: '');
      expect(result.failure?.message, 'Type your password.');
      expect(result.field, AuthSlot.password);
      expect(auth.calls, isEmpty);
    });

    test('log in: a refusal belongs under the fields; then it works', () async {
      auth.accounts['a@b.co'] = 'secret';
      auth.uidsByEmail['a@b.co'] = 'u1';
      final refused = await controller.login(email: 'a@b.co', password: 'bad');
      expect(refused.failure, isA<AuthFailure>());
      expect(refused.field, AuthSlot.password);
      expect(refused.succeeded, isFalse);
      final ok = await controller.login(email: ' a@b.co ', password: 'secret');
      expect(ok.succeeded, isTrue);
      expect(auth.currentUid, 'u1');
    });

    test('a second tap while busy is neither success nor error', () async {
      auth.accounts['a@b.co'] = 'secret';
      auth.uidsByEmail['a@b.co'] = 'u1';
      final first = controller.login(email: 'a@b.co', password: 'secret');
      final second = await controller.login(
        email: 'a@b.co',
        password: 'secret',
      );
      expect(second.ignored, isTrue);
      expect(second.succeeded, isFalse);
      expect(second.failure, isNull);
      expect((await first).succeeded, isTrue);
    });

    test('the page may close (and dispose it) while signing in', () async {
      auth.accounts['a@b.co'] = 'secret';
      auth.uidsByEmail['a@b.co'] = 'u1';
      final pending = controller.login(email: 'a@b.co', password: 'secret');
      controller.dispose(); // AuthGate swapped the login page out.
      expect((await pending).succeeded, isTrue);
    });

    test(
      'create account: the account only, and its confirmation email',
      () async {
        final result = await controller.createAccount(
          email: ' alice@x.io ',
          password: 'lisbon-tram-28',
        );
        expect(result.succeeded, isTrue);
        expect(auth.calls, ['create:alice@x.io', 'verify']);
        expect(users.profiles, isEmpty, reason: 'the profile is the next step');
        expect(newAccount, [true]);
      },
    );

    test('create account refuses short and well-known passwords', () async {
      var result = await controller.createAccount(
        email: 'a@x.io',
        password: 'short',
      );
      expect(result.failure?.message, 'Use 8 or more characters.');
      expect(result.field, AuthSlot.password);
      result = await controller.createAccount(
        email: 'a@x.io',
        password: '12345678',
      );
      expect(result.failure, isA<ValidationFailure>());
      result = await controller.createAccount(
        email: 'a@x',
        password: 'lisbon-tram-28',
      );
      expect(result.field, AuthSlot.email);
      expect(auth.calls, isEmpty);
      expect(newAccount, isEmpty);
    });

    test('create account: an email in use is said under the email', () async {
      auth.accounts['a@x.io'] = 'other';
      final result = await controller.createAccount(
        email: 'a@x.io',
        password: 'lisbon-tram-28',
      );
      expect(result.failure, isA<AuthFailure>());
      expect(result.field, AuthSlot.email);
      expect(newAccount, [true, false], reason: 'taken back');
      expect(auth.currentUid, isNull);
    });

    test('create account survives a confirmation email that fails', () async {
      auth.failNext['verify'] = StateError('offline');
      final result = await controller.createAccount(
        email: 'a@x.io',
        password: 'lisbon-tram-28',
      );
      expect(result.succeeded, isTrue);
      expect(auth.currentUid, isNotNull);
    });

    test('a first Google sign-in makes no profile, only says so', () async {
      auth.googleResult = const SocialSignInResult(
        uid: 'g1',
        email: 'John@gmail.com',
        displayName: 'John Doe',
      );
      expect((await controller.signInWithGoogle()).succeeded, isTrue);
      expect(users.profiles, isEmpty);
      expect(newAccount, [true]);
      expect(auth.currentUid, 'g1');
    });

    test('Google sign-in keeps an existing profile untouched', () async {
      users.put(const UserProfile(uid: 'g1', name: 'Old', username: 'old'));
      auth.googleResult = const SocialSignInResult(
        uid: 'g1',
        email: 'x@gmail.com',
        displayName: 'New',
      );
      expect((await controller.signInWithGoogle()).succeeded, isTrue);
      expect(users.profiles['g1']!.name, 'Old');
      expect(newAccount, isEmpty);
    });

    test('cancelled Google sign-in is not an error', () async {
      expect((await controller.signInWithGoogle()).succeeded, isTrue);
      expect(users.profiles, isEmpty);
      expect(newAccount, isEmpty);
    });

    test('password reset checks the email and sends', () async {
      expect(
        (await controller.sendPasswordReset(' ')).failure?.message,
        'Type your email.',
      );
      expect((await controller.sendPasswordReset('a@x.io')).succeeded, isTrue);
      expect(auth.calls, ['reset:a@x.io']);
    });
  });

  group('completing a profile', () {
    test('a name that cannot be copied to the account is no failure', () async {
      final auth = FakeAuthRepository();
      final users = FakeUserRepository();
      auth.failNext['displayName'] = StateError('offline');
      expect(
        await AccountSettings.completeProfile(
          users,
          auth,
          'u1',
          name: 'Ann',
          username: 'ann',
        ),
        isNull,
      );
      expect(users.profiles['u1']!.username, 'ann');
    });
  });

  group('AppLinkHandler', () {
    test('parses app and web profile links', () {
      expect(AppLinkHandler.profileUserId('later://profile/abc'), 'abc');
      expect(
        AppLinkHandler.profileUserId('https://later-da778.web.app/?userId=xyz'),
        'xyz',
      );
      expect(
        AppLinkHandler.profileUserId('https://evil.example/?userId=x'),
        isNull,
      );
      expect(AppLinkHandler.profileUserId('later://profile/'), isNull);
      // The address since 13 Dec 2026: /u/<username>, or /u/<uid>.
      expect(
        AppLinkHandler.profileUserId('https://later-da778.web.app/u/bob.stone'),
        'bob.stone',
      );
      expect(
        AppLinkHandler.profileUserId('https://later-da778.web.app/u/Ab12Cd'),
        'Ab12Cd',
      );
      expect(
        AppLinkHandler.profileUserId('https://later-da778.web.app/u/a/b'),
        isNull,
      );
      expect(
        AppLinkHandler.profileUserId('https://evil.example/u/bob'),
        isNull,
      );
      expect(
        AppLinkHandler.profileUserId('https://later-da778.web.app/x/bob'),
        isNull,
      );
      expect(AppLinkHandler.isUsername('bob.stone'), isTrue);
      expect(
        AppLinkHandler.isUsername('Ab12Cd34Ef56Gh78Ij90Kl12Mn34'),
        isFalse,
      );
      expect(
        AppLinkHandler.profileWebLink('u1'),
        'https://later-da778.web.app/u/u1',
      );
      expect(
        AppLinkHandler.profileWebLink('u1', username: 'Bob.Stone'),
        'https://later-da778.web.app/u/bob.stone',
      );
    });

    test('parses capsule links; capsule links go to their own handler', () {
      expect(AppLinkHandler.capsuleId('later://capsule/c1'), 'c1');
      expect(
        AppLinkHandler.capsuleId('https://later-da778.web.app/?capsuleId=c2'),
        'c2',
      );
      expect(
        AppLinkHandler.capsuleId('https://evil.example/?capsuleId=c'),
        isNull,
      );
      expect(AppLinkHandler.capsuleId('later://capsule/a%2Fb'), isNull);
      expect(AppLinkHandler.capsuleId('later://profile/abc'), isNull);
      expect(
        AppLinkHandler.capsuleId('https://later-da778.web.app/c/c4'),
        'c4',
      );
      expect(
        AppLinkHandler.capsuleId('https://later-da778.web.app/u/c4'),
        isNull,
      );
      expect(
        AppLinkHandler.capsuleWebLink('c3'),
        'https://later-da778.web.app/c/c3',
      );
      final profiles = <String>[];
      final capsules = <String>[];
      final handler = AppLinkHandler(
        onOpenProfile: profiles.add,
        onOpenCapsule: capsules.add,
      )..onHomeReady();
      handler.handleLink('later://capsule/c1');
      handler.handleLink('later://profile/u1');
      expect(capsules, ['c1']);
      expect(profiles, ['u1']);
    });

    test('queues a link until the home screen is ready', () {
      final opened = <String>[];
      final handler = AppLinkHandler(onOpenProfile: opened.add);
      handler.handleLink('later://profile/abc');
      expect(opened, isEmpty);
      handler.onHomeReady();
      expect(opened, ['abc']);
      handler.onHomeGone();
      handler.handleLink('later://profile/def');
      expect(opened, ['abc']);
    });
  });
}
