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

/// The name shown on the profile and in lists; Save sits in the header.
class NameSettingsPage extends StatefulWidget {
  const NameSettingsPage({super.key});

  @override
  State<NameSettingsPage> createState() => _NameSettingsPageState();
}

class _NameSettingsPageState extends State<NameSettingsPage> {
  late final _name = TextEditingController(
    text: context.read<SessionController>().profile?.name ?? '',
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final users = context.read<UserRepository>();
    final uid = context.read<SessionController>().uid!;

    setState(() => _saving = true);
    final failure = await AccountSettings.saveName(users, uid, _name.text);
    // The page may have been closed while saving (BUG-090).
    if (!mounted) return;
    setState(() => _saving = false);

    if (failure == null) {
      PopupNotificationService.showSuccess(
        context: context,
        message: context.l10n.settingsNameUpdated,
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
      title: l10n.settingsName,
      description: l10n.settingsNameDescription,
      trailing: PageHeaderTextButton(
        label: l10n.commonSave,
        enabled: !_saving,
        onTap: _save,
      ),
      children: [
        OptionsFieldCard(
          children: [
            OptionsInputField(
              controller: _name,
              label: l10n.settingsName,
              hintText: l10n.settingsNameHint,
              maxLength: UserProfile.maxName,
              autofocus: true,
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
      ],
    );
  }
}
