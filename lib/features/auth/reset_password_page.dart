import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../shared/motion/app_motion_widgets.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import 'auth_controller.dart';
import 'auth_scope.dart';
import 'widgets/auth_ui.dart';
import 'widgets/mail_sent.dart';

/// "Forgot your password?" (Figma "Sign in / Reset password"): one field,
/// then "Check your inbox". The second page says the same thing whether
/// or not an account has that email, so nobody learns who is on Later.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, this.email = ''});

  /// What was already typed on the log in page.
  final String email;

  @override
  Widget build(BuildContext context) => AuthScope(child: _Reset(email: email));
}

class _Reset extends StatefulWidget {
  const _Reset({required this.email});

  final String email;

  @override
  State<_Reset> createState() => _ResetState();
}

class _ResetState extends State<_Reset> {
  late final _email = TextEditingController(text: widget.email.trim());
  String? _error;

  /// The address the link went to; null while the form shows.
  String? _sentTo;
  ResendClock? _clock;

  @override
  void dispose() {
    _email.dispose();
    _clock?.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    final result = await context.read<AuthController>().sendPasswordReset(
      email,
    );
    if (!mounted || result.ignored) return;
    final failure = result.failure;
    if (failure != null) {
      if (result.field != null && _sentTo == null) {
        setState(() => _error = failure.message);
      } else {
        PopupNotificationService.showError(
          context: context,
          message: failure.message,
        );
      }
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _sentTo = email;
      (_clock ??= ResendClock()).restart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthController, bool>((c) => c.busy);
    final l10n = context.l10n;
    final sentTo = _sentTo;
    void back() => Navigator.of(context).pop();
    return AppFadeSwitcher(
      child: sentTo == null
          ? AuthPage(
              key: const ValueKey('form'),
              title: l10n.authResetTitle,
              subtitle: l10n.authResetDescription,
              onBack: back,
              children: [
                AuthFieldCard(
                  error: _error != null,
                  children: [
                    AuthField(
                      controller: _email,
                      label: l10n.authEmailHint,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      autofocus: widget.email.trim().isEmpty,
                      enabled: !busy,
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onSubmitted: (_) => _send(),
                    ),
                  ],
                ),
                AppSize(
                  child: _error == null
                      ? const SizedBox(width: double.infinity)
                      : AuthNote(_error!, tone: AuthNoteTone.error),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AuthStyle.textSide,
                  ),
                  child: AuthButton(
                    label: l10n.authResetSend,
                    busy: busy,
                    onPressed: _send,
                  ),
                ),
              ],
            )
          : MailSentView(
              key: const ValueKey('sent'),
              tint: AppColors.infoBlue,
              strength: 0.14,
              top: AuthTopRow(onBack: back),
              title: l10n.authResetSentTitle,
              text: l10n.authResetSentText(sentTo),
              actions: [
                AuthButton(
                  kind: AuthButtonKind.white,
                  label: l10n.authBackToLogin,
                  onPressed: back,
                ),
                const SizedBox(height: 14),
                ListenableBuilder(
                  listenable: _clock!,
                  builder: (context, _) {
                    final ready = _clock!.ready && !busy;
                    return Semantics(
                      button: ready,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: ready ? _send : null,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Center(
                            child: Text(
                              _clock!.ready
                                  ? l10n.authResetNoEmail
                                  : l10n.authResetNoEmailIn(_clock!.label),
                              textAlign: TextAlign.center,
                              style: AuthStyle.label(context).copyWith(
                                color: _clock!.ready
                                    ? context.palette.accentText
                                    : context.palette.textTertiary,
                                fontWeight: _clock!.ready
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
