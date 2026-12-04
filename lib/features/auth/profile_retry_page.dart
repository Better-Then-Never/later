import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/session/session_controller.dart';
import '../../core/l10n/l10n.dart';
import 'widgets/auth_ui.dart';

/// Signed in, but the profile could not be read (the server refused, or
/// the account is gone). The app never opens without a profile: it says
/// so here and offers to try again or to log out.
class ProfileRetryPage extends StatelessWidget {
  const ProfileRetryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.read<SessionController>();
    return AuthPage(
      title: l10n.authProfileErrorTitle,
      subtitle: l10n.authProfileErrorText,
      leading: l10n.settingsLogOut,
      onLeading: session.signOut,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AuthStyle.textSide),
          child: AuthButton(
            label: l10n.commonRetry,
            onPressed: session.retryProfile,
          ),
        ),
      ],
    );
  }
}
