import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/logging/app_logger.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/options/options_input_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../widgets/settings_scaffold.dart';

/// "Home town": shown on the postcard and in the Passport. A page like
/// Name and About me (owner, 3 Dec: it was a sheet); empty removes it.
/// Save sits in the header.
class HomeTownSettingsPage extends StatefulWidget {
  const HomeTownSettingsPage({super.key});

  @override
  State<HomeTownSettingsPage> createState() => _HomeTownSettingsPageState();
}

class _HomeTownSettingsPageState extends State<HomeTownSettingsPage> {
  late final TextEditingController _text = TextEditingController(
    text: context.read<SessionController>().profile?.homeTown ?? '',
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
    final uid = context.read<SessionController>().uid;
    if (uid == null) return;
    setState(() => _saving = true);
    try {
      await users.setHomeTown(uid, _text.text.trim());
      if (!mounted) return;
      PopupNotificationService.showSuccess(
        context: context,
        message: context.l10n.editProfileHomeTownUpdated,
      );
    } catch (e) {
      AppLogger.warning('Home town not saved', error: e);
      if (!mounted) return;
      PopupNotificationService.showError(
        context: context,
        message: context.l10n.editProfileHomeTownFailed,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.editProfileHomeTown,
      description: l10n.editProfileHomeTownNote,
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
              label: l10n.editProfileHomeTown,
              hintText: l10n.editProfileHomeTownHint,
              autofocus: true,
              maxLength: UserProfile.maxHomeTown,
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
