import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/session/session_controller.dart';
import '../../core/errors/app_failure.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/repositories.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import 'widgets/auth_ui.dart';
import 'widgets/mail_sent.dart';

/// "Confirm your email" (Figma "Sign in / Confirm email"), once, right
/// after a new email account got its profile. The link was sent when the
/// account was made; the page notices by itself when it has been opened
/// (on coming back from the mail app, and every few seconds), and can be
/// put off: [onDone] either way.
class EmailCheckPage extends StatefulWidget {
  const EmailCheckPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<EmailCheckPage> createState() => _EmailCheckPageState();
}

class _EmailCheckPageState extends State<EmailCheckPage>
    with WidgetsBindingObserver {
  final _clock = ResendClock();
  Timer? _poll;
  bool _sending = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _clock.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_check());
  }

  Future<void> _check() async {
    if (_done) return;
    final verified = await context
        .read<AuthRepository>()
        .refreshEmailVerified();
    if (!mounted || _done || !verified) return;
    _done = true;
    PopupNotificationService.showSuccess(
      context: context,
      message: context.l10n.authVerifyDone,
    );
    widget.onDone();
  }

  Future<void> _sendAgain() async {
    if (_sending || !_clock.ready) return;
    setState(() => _sending = true);
    AppFailure? failure;
    try {
      await context.read<AuthRepository>().sendEmailVerification();
    } catch (e) {
      failure = AppFailure.from(e);
    }
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure != null) {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
      return;
    }
    _clock.restart();
    PopupNotificationService.showSuccess(
      context: context,
      message: context.l10n.authVerifySent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.read<SessionController>();
    return MailSentView(
      tint: AppColors.brandGreen,
      strength: 0.2,
      top: AuthTopRow(leading: l10n.settingsLogOut, onLeading: session.signOut),
      title: l10n.authVerifyTitle,
      text: l10n.authVerifyText(session.email ?? ''),
      actions: [
        ListenableBuilder(
          listenable: _clock,
          builder: (context, _) => AuthButton(
            kind: AuthButtonKind.white,
            label: _clock.ready
                ? l10n.authSendAgain
                : l10n.authSendAgainIn(_clock.label),
            busy: _sending,
            onPressed: _clock.ready ? _sendAgain : null,
          ),
        ),
        const SizedBox(height: 4),
        AuthButton(
          kind: AuthButtonKind.quiet,
          label: l10n.authVerifyLater,
          onPressed: () {
            _done = true;
            widget.onDone();
          },
        ),
      ],
    );
  }
}
