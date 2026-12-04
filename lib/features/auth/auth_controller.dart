import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/foundation.dart';

import '../../core/errors/app_failure.dart';
import '../../core/l10n/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/preferences_store.dart';
import 'auth_rules.dart';

/// Where a failure belongs on the page.
enum AuthSlot { email, password }

/// The outcome of a sign-in action: [ok], or what to show and under which
/// field. [ignored] is a second tap while the first is still running:
/// neither a success nor an error.
class AuthResult {
  const AuthResult._(this.failure, this.field, {this.ignored = false});

  static const ok = AuthResult._(null, null);
  static const busy = AuthResult._(null, null, ignored: true);

  factory AuthResult.failed(AppFailure failure, [AuthSlot? field]) =>
      AuthResult._(failure, field);

  final AppFailure? failure;
  final AuthSlot? field;
  final bool ignored;

  bool get succeeded => failure == null && !ignored;
}

/// Log in, create an account, Google sign-in and password reset.
///
/// An account and its profile are two steps: this makes (or signs in to)
/// the account only, and the session then shows the profile step for an
/// account without a profile ("Almost there"), for a new email account
/// and a first Google sign-in alike. Nothing is rolled back and no
/// username is invented: an app killed between the two steps simply opens
/// on the profile step again.
class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRepository auth,
    required UserRepository users,
    PreferencesStore? preferences,
    this.onNewAccount,
  }) : _auth = auth,
       _users = users,
       _preferences = preferences;

  final AuthRepository _auth;
  final UserRepository _users;
  final PreferencesStore? _preferences;

  /// Told true right before an account is made (it has no profile yet,
  /// SessionController.expectNoProfile), false when it was not made.
  final void Function(bool expected)? onNewAccount;

  /// Per account on this phone: 'pending' after a new email account was
  /// sent its confirmation link, 'done' once confirmed or put off.
  static const emailCheckKey = 'email_check';
  static const emailCheckPending = 'pending';
  static const emailCheckDone = 'done';

  bool _busy = false;
  bool _disposed = false;
  bool get busy => _busy;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<AuthResult> _run(
    Future<void> Function() action, {
    AuthSlot? field,
  }) async {
    if (_busy) return AuthResult.busy;
    _busy = true;
    notifyListeners();
    try {
      await action();
      return AuthResult.ok;
    } on AppFailure catch (f) {
      return AuthResult.failed(f, _aboutTheFields(f) ? field : null);
    } catch (e, st) {
      AppLogger.error('Auth action failed', error: e, stackTrace: st);
      return AuthResult.failed(AppFailure.from(e));
    } finally {
      _busy = false;
      // A successful sign-in replaces the page (and disposes this
      // controller) before the action returns.
      if (!_disposed) notifyListeners();
    }
  }

  /// What the server may refuse about what was typed. Anything else (no
  /// connection, the service down) is not the fields' fault: it is said
  /// in a toast, and the fields are not marked red.
  static const _fieldCodes = {
    'invalid-email',
    'email-already-in-use',
    'weak-password',
    'wrong-password',
    'user-not-found',
    'invalid-credential',
    'INVALID_LOGIN_CREDENTIALS',
    'user-disabled',
  };

  static bool _aboutTheFields(AppFailure failure) {
    if (failure is! AuthFailure) return false;
    final cause = failure.cause;
    return cause is! FirebaseAuthException || _fieldCodes.contains(cause.code);
  }

  AuthResult? _checkEmail(String email) {
    final l10n = AppL10n.current;
    if (email.isEmpty) {
      return AuthResult.failed(
        ValidationFailure(l10n.authEnterEmail),
        AuthSlot.email,
      );
    }
    if (!AuthRules.isEmail(email)) {
      return AuthResult.failed(
        ValidationFailure(l10n.authErrorInvalidEmail),
        AuthSlot.email,
      );
    }
    return null;
  }

  Future<AuthResult> login({required String email, required String password}) {
    final trimmed = email.trim();
    final invalid = _checkEmail(trimmed);
    if (invalid != null) return Future.value(invalid);
    if (password.isEmpty) {
      return Future.value(
        AuthResult.failed(
          ValidationFailure(AppL10n.current.authEnterPassword),
          AuthSlot.password,
        ),
      );
    }
    return _run(
      () => _auth.signInWithEmail(trimmed, password),
      field: AuthSlot.password,
    );
  }

  /// Makes the account and sends its "confirm your email" link. The
  /// profile (name, username) is the next step, shown by the session.
  Future<AuthResult> createAccount({
    required String email,
    required String password,
  }) async {
    final l10n = AppL10n.current;
    final trimmed = email.trim();
    final invalid = _checkEmail(trimmed);
    if (invalid != null) return invalid;
    if (password.length < AuthRules.minPassword) {
      return AuthResult.failed(
        ValidationFailure(l10n.authPasswordTooShort(AuthRules.minPassword)),
        AuthSlot.password,
      );
    }
    if (!AuthRules.acceptsPassword(password)) {
      return AuthResult.failed(
        ValidationFailure(l10n.authPasswordTooCommon),
        AuthSlot.password,
      );
    }
    final result = await _run(() async {
      onNewAccount?.call(true);
      final uid = await _auth.createAccount(trimmed, password);
      // Marked before the email goes out: the "confirm your email" step
      // follows the profile step even if the app is closed in between.
      await _preferences?.setString(uid, emailCheckKey, emailCheckPending);
      try {
        await _auth.sendEmailVerification();
      } catch (e) {
        // The step offers "Send again".
        AppLogger.warning('Could not send the confirmation email', error: e);
      }
    }, field: AuthSlot.email);
    if (!result.succeeded) onNewAccount?.call(false);
    return result;
  }

  /// [AuthResult.ok] also when the user closed the Google dialog.
  Future<AuthResult> signInWithGoogle() => _run(() async {
    final result = await _auth.signInWithGoogle();
    if (result == null) return;
    try {
      // A first sign-in: straight to the profile step, no wait.
      if (await _users.getProfile(result.uid) == null) {
        onNewAccount?.call(true);
      }
    } catch (e) {
      // The session finds out by itself, a little later.
      AppLogger.warning('Could not look up the profile', error: e);
    }
  });

  /// Succeeds whether or not an account has this email: the page says
  /// "if there is an account, a link is on its way".
  Future<AuthResult> sendPasswordReset(String email) {
    final trimmed = email.trim();
    final invalid = _checkEmail(trimmed);
    if (invalid != null) return Future.value(invalid);
    return _run(() => _auth.sendPasswordReset(trimmed), field: AuthSlot.email);
  }
}
