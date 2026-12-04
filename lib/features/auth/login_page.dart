import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_routes.dart';
import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/motion/app_motion_widgets.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import 'auth_controller.dart';
import 'auth_scope.dart';
import 'widgets/auth_ui.dart';

/// "Welcome back" (Figma "Sign in / Log in"): email and password in one
/// card, what went wrong written under it, Google as the other way in.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => const AuthScope(child: _Login());
}

class _Login extends StatefulWidget {
  const _Login();

  @override
  State<_Login> createState() => _LoginState();
}

class _LoginState extends State<_Login> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  /// What was refused, shown under the card until something is retyped.
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  void _show(AuthResult result) {
    final failure = result.failure;
    if (failure == null) return;
    if (result.field != null) {
      setState(() => _error = failure.message);
      if (result.field == AuthSlot.password) {
        _password.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _password.text.length,
        );
        _passwordFocus.requestFocus();
      }
    } else {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    }
  }

  Future<void> _login() async {
    final result = await context.read<AuthController>().login(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted || result.ignored) return;
    if (!result.succeeded) return _show(result);
    // Lets the phone's password manager save or update what was typed.
    TextInput.finishAutofillContext();
    AppRoutes.backToRoot();
  }

  Future<void> _google() async {
    final result = await context.read<AuthController>().signInWithGoogle();
    if (!mounted || result.ignored) return;
    if (!result.succeeded) return _show(result);
    AppRoutes.backToRoot();
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthController, bool>((c) => c.busy);
    final l10n = context.l10n;
    // Not the navigator's canPop: right after a log-out the old pages
    // still lie over this one for a frame, and an arrow that stayed
    // popped the root itself (a black screen; owner, 4 Dec).
    final canPop = !(ModalRoute.of(context)?.isFirst ?? true);
    return AuthPage(
      title: l10n.authLoginTitle,
      subtitle: l10n.authLoginSubtitle,
      onBack: canPop ? () => Navigator.of(context).pop() : null,
      footer: AuthLinkLine(
        text: l10n.authNoAccount,
        link: l10n.authGoToSignUp,
        onTap: () => AppRoutes.toCreateAccount(context, replace: canPop),
      ),
      children: [
        AutofillGroup(
          child: AuthFieldCard(
            error: _error != null,
            children: [
              AuthField(
                controller: _email,
                label: l10n.authEmailHint,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                enabled: !busy,
                onChanged: (_) => _clearError(),
              ),
              AuthField(
                controller: _password,
                focusNode: _passwordFocus,
                label: l10n.authPasswordHint,
                password: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                enabled: !busy,
                onChanged: (_) => _clearError(),
                onSubmitted: (_) => _login(),
              ),
            ],
          ),
        ),
        AppSize(
          child: _error == null
              ? const SizedBox(width: double.infinity)
              : AuthNote(_error!, tone: AuthNoteTone.error),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  AppRoutes.toResetPassword(context, email: _email.text),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 14, 32, 18),
                child: Text(
                  l10n.authForgotPassword,
                  style: AppTextStyles.body.copyWith(
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                    color: context.palette.accentText,
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AuthStyle.textSide),
          child: AuthButton(
            label: l10n.authLogInButton,
            busy: busy,
            onPressed: _login,
          ),
        ),
        const SizedBox(height: 22),
        const AuthOr(),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AuthStyle.textSide),
          child: AuthButton(
            kind: AuthButtonKind.white,
            icon: AppIcons.authGoogle,
            label: l10n.authContinueWithGoogle,
            onPressed: busy ? null : _google,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
