import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_routes.dart';
import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../shared/motion/app_motion_widgets.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import 'auth_controller.dart';
import 'auth_rules.dart';
import 'auth_scope.dart';
import 'widgets/auth_ui.dart';
import 'widgets/legal_notice.dart';

/// Step 1 of 2 (Figma "Sign in / Create account"): an email and a
/// password, nothing else. The name and the username are the next page,
/// which the session shows as soon as the account exists.
class CreateAccountPage extends StatelessWidget {
  const CreateAccountPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const AuthScope(child: _CreateAccount());
}

class _CreateAccount extends StatefulWidget {
  const _CreateAccount();

  @override
  State<_CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<_CreateAccount> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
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
      if (result.field == AuthSlot.password) _passwordFocus.requestFocus();
    } else {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    }
  }

  Future<void> _create() async {
    final result = await context.read<AuthController>().createAccount(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted || result.ignored) return;
    if (!result.succeeded) return _show(result);
    // Offers to save the new password in the phone's password manager.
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
      title: l10n.authSignupTitle,
      subtitle: l10n.authSignupSubtitle,
      step: 1,
      onBack: canPop ? () => Navigator.of(context).pop() : null,
      footer: AuthLinkLine(
        text: l10n.authHaveAccount,
        link: l10n.authGoToLogIn,
        onTap: () => AppRoutes.toLogin(context, replace: canPop),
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
                  AutofillHints.newUsername,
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
                maxLength: AuthRules.maxPassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !busy,
                onChanged: (_) => _clearError(),
                onSubmitted: (_) => _create(),
              ),
            ],
          ),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _password,
          builder: (context, value, _) =>
              PasswordStrength(password: value.text),
        ),
        AppSize(
          child: _error == null
              ? AuthNote(l10n.authPasswordHelp(AuthRules.minPassword))
              : AuthNote(_error!, tone: AuthNoteTone.error),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AuthStyle.textSide),
          child: AuthButton(
            label: l10n.commonContinue,
            busy: busy,
            onPressed: _create,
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
        const SizedBox(height: 16),
        const LegalNotice(),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Four bars and a word under the password: how hard it is to guess
/// (AuthRules.strength). Empty until something is typed.
class PasswordStrength extends StatelessWidget {
  const PasswordStrength({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final strength = AuthRules.strength(password);
    final (color, word) = switch (strength) {
      0 => (palette.disabled, ''),
      1 => (
        AppColors.danger,
        AuthRules.isCommon(password) && password.length >= AuthRules.minPassword
            ? l10n.authStrengthCommon
            : l10n.authStrengthShort,
      ),
      2 => (AppColors.warningOrange, l10n.authStrengthFair),
      3 => (AppColors.brandGreen, l10n.authStrengthGood),
      _ => (AppColors.brandGreen, l10n.authStrengthStrong),
    };
    final ink = switch (strength) {
      1 => AppColors.danger,
      2 => palette.textSecondary,
      _ => palette.accentText,
    };
    return Semantics(
      liveRegion: true,
      label: word,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 14, 32, 0),
          child: Row(
            children: [
              for (var i = 0; i < 4; i++)
                AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.standard),
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: i < strength ? color : palette.disabled,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              const Spacer(),
              Text(
                word,
                style: AuthStyle.caption(
                  context,
                ).copyWith(fontWeight: FontWeight.bold, color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
