import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/options/options_input_field.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../../shared/widgets/options/options_settings_row.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../account_settings.dart';
import '../widgets/settings_scaffold.dart';

/// Shown instead of the app when the signed-in account has no profile
/// (POL-002): pick a name and username, or log out.
class CompleteProfilePage extends StatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final session = context.read<SessionController>();
    final uid = session.uid;
    if (uid == null) return;
    setState(() => _saving = true);
    final failure = await AccountSettings.completeProfile(
      context.read<UserRepository>(),
      context.read<AuthRepository>(),
      uid,
      name: _name.text,
      username: _username.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    // On success the profile arrives and the gate shows the app.
    if (failure != null) {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select<SessionController, String?>((s) => s.email);
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsCompleteProfileTitle,
      description: l10n.settingsCompleteProfileDescription,
      canGoBack: false,
      buttonText: l10n.commonContinue,
      onButton: _save,
      busy: _saving,
      children: [
        if (email != null)
          SettingsNote(l10n.settingsCompleteProfileNoProfile(email)),
        OptionsFieldCard(
          footer: l10n.commonUsernameRules,
          children: [
            OptionsInputField(
              controller: _name,
              hintText: l10n.settingsName,
              maxLength: UserProfile.maxName,
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            OptionsInputField(
              controller: _username,
              hintText: l10n.settingsUsername,
              prefix: '@',
              maxLength: Usernames.maxLength,
              autofillHints: const [AutofillHints.newUsername],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
        OptionsSection(
          children: [
            OptionsSettingsRow(
              title: l10n.settingsLogOut,
              danger: true,
              withDivider: false,
              onTap: () => context.read<SessionController>().signOut(),
            ),
          ],
        ),
      ],
    );
  }
}
