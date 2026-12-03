import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/options/options_input_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../account_settings.dart';
import '../widgets/settings_scaffold.dart';

/// "About me": a few words under the name on the user's profile, for
/// everyone who opens it (F-59, F-85). Save sits in the header.
class AboutSettingsPage extends StatefulWidget {
  const AboutSettingsPage({super.key});

  @override
  State<AboutSettingsPage> createState() => _AboutSettingsPageState();
}

class _AboutSettingsPageState extends State<AboutSettingsPage> {
  late final TextEditingController _text = TextEditingController(
    text: context.read<SessionController>().profile?.about ?? '',
  );
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final users = context.read<UserRepository>();
    final uid = context.read<SessionController>().uid!;
    setState(() => _saving = true);
    final failure = await AccountSettings.saveAbout(users, uid, _text.text);
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      PopupNotificationService.showSuccess(
        context: context,
        message: context.l10n.settingsAboutUpdated,
      );
    } else {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsAbout,
      description: l10n.settingsAboutDescription,
      trailing: PageHeaderTextButton(
        label: l10n.commonSave,
        enabled: !_saving,
        onTap: _save,
      ),
      children: [
        OptionsFieldCard(
          children: [
            OptionsInputField(
              controller: _text,
              label: l10n.settingsAbout,
              hintText: l10n.settingsAboutHint,
              autofocus: true,
              minLines: 2,
              maxLines: 4,
              maxLength: UserProfile.maxAbout,
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
      ],
    );
  }
}
