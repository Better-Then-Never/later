import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/errors/app_failure.dart';
import '../../core/l10n/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../repositories/repositories.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  @override
  Stream<String?> uidChanges() =>
      _auth.authStateChanges().map((user) => user?.uid).distinct();

  @override
  String? get currentUid => _auth.currentUser?.uid;

  /// The account's email; for some Google sign-ins Firebase leaves the
  /// user's own field empty and only the provider carries it.
  @override
  String? get currentEmail {
    final user = _auth.currentUser;
    if (user == null) return null;
    final own = user.email;
    if (own != null && own.isNotEmpty) return own;
    for (final provider in user.providerData) {
      final email = provider.email;
      if (email != null && email.isNotEmpty) return email;
    }
    return own;
  }

  @override
  String? get currentDisplayName {
    final user = _auth.currentUser;
    if (user == null) return null;
    final own = user.displayName;
    if (own != null && own.trim().isNotEmpty) return own.trim();
    for (final provider in user.providerData) {
      final name = provider.displayName;
      if (name != null && name.trim().isNotEmpty) return name.trim();
    }
    return null;
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code), cause: e);
    }
  }

  @override
  Future<String> createAccount(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user!.uid;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code), cause: e);
    }
  }

  @override
  Future<SocialSignInResult?> signInWithGoogle() async {
    try {
      // Always show the account picker.
      await _googleSignIn.signOut();
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      final result = await _auth.signInWithCredential(credential);
      final user = result.user!;
      return SocialSignInResult(
        uid: user.uid,
        email: user.email ?? googleUser.email,
        displayName: user.displayName ?? googleUser.displayName ?? '',
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code), cause: e);
    } catch (e, st) {
      AppLogger.warning('Google sign-in failed', error: e, stackTrace: st);
      throw AuthFailure(AppL10n.current.authGoogleFailed, cause: e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Never says whether an account exists for this email: the page
      // shows "if there is an account, a link is on its way" either way.
      if (e.code == 'user-not-found') return;
      throw AuthFailure(messageFor(e.code), cause: e);
    }
  }

  @override
  bool get emailVerified {
    final user = _auth.currentUser;
    if (user == null) return false;
    return user.emailVerified ||
        user.providerData.any(
          (p) => p.providerId == GoogleAuthProvider.PROVIDER_ID,
        );
  }

  @override
  DateTime? get accountCreatedAt => _auth.currentUser?.metadata.creationTime;

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageFor(e.code), cause: e);
    }
  }

  @override
  Future<bool> refreshEmailVerified() async {
    try {
      await _auth.currentUser?.reload();
    } on FirebaseAuthException catch (e) {
      // Offline: what was last known stands. A removed or disabled
      // account is signed out by the SDK itself.
      AppLogger.warning('Could not refresh the account', error: e);
    }
    return emailVerified;
  }

  @override
  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Not signed in with Google: nothing to do.
    }
  }

  @override
  bool get hasPassword =>
      _auth.currentUser?.providerData.any(
        (p) => p.providerId == EmailAuthProvider.PROVIDER_ID,
      ) ??
      false;

  @override
  bool get hasGoogle =>
      _auth.currentUser?.providerData.any(
        (p) => p.providerId == GoogleAuthProvider.PROVIDER_ID,
      ) ??
      false;

  User get _user {
    final user = _auth.currentUser;
    if (user == null) throw AuthFailure(AppL10n.current.authSignInAgain);
    return user;
  }

  @override
  Future<bool> reauthenticate({String? password}) async {
    final user = _user;
    try {
      final AuthCredential credential;
      if (password != null) {
        credential = EmailAuthProvider.credential(
          email: user.email ?? '',
          password: password,
        );
      } else {
        await _googleSignIn.signOut();
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return false;
        final googleAuth = await googleUser.authentication;
        credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
          accessToken: googleAuth.accessToken,
        );
      }
      await user.reauthenticateWithCredential(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(accountMessageFor(e.code), cause: e);
    }
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    try {
      await _user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(accountMessageFor(e.code), cause: e);
    }
  }

  @override
  Future<void> requestEmailChange(String newEmail) async {
    try {
      await _user.verifyBeforeUpdateEmail(newEmail);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(accountMessageFor(e.code), cause: e);
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(accountMessageFor(e.code), cause: e);
    }
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Not signed in with Google: nothing to do.
    }
  }

  /// Messages for changes to a signed-in account (the sign-in wording of
  /// [messageFor] talks about "email or password").
  static String accountMessageFor(String code) {
    final l10n = AppL10n.current;
    return switch (code) {
      'wrong-password' ||
      'invalid-credential' ||
      'INVALID_LOGIN_CREDENTIALS' => l10n.authErrorWrongPassword,
      'user-mismatch' => l10n.authErrorPickGoogleAccount,
      'requires-recent-login' => l10n.authErrorRecentLogin,
      'email-already-in-use' => l10n.authErrorEmailTaken,
      _ => messageFor(code),
    };
  }

  /// User-facing messages for Firebase Auth error codes, in the app's
  /// language.
  static String messageFor(String code) {
    final l10n = AppL10n.current;
    return switch (code) {
      // One message for all three: which of the email and the password
      // is wrong is never told (it would say who has an account).
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' ||
      'INVALID_LOGIN_CREDENTIALS' => l10n.authErrorInvalidCredential,
      'email-already-in-use' => l10n.authErrorEmailInUse,
      // The second is the project's own password policy refusing it.
      'weak-password' ||
      'password-does-not-meet-requirements' => l10n.authErrorWeakPassword,
      'invalid-email' => l10n.authErrorInvalidEmail,
      'user-disabled' => l10n.authErrorUserDisabled,
      'too-many-requests' => l10n.authErrorTooManyRequests,
      // The server could not be reached or did not answer properly.
      'network-request-failed' ||
      'internal-error' ||
      'unknown' ||
      'timeout' => l10n.commonNoConnection,
      'operation-not-allowed' => l10n.authErrorMethodDisabled,
      _ => l10n.commonErrorGeneric,
    };
  }
}
