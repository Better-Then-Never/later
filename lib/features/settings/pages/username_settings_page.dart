import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/options/options_input_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../account_settings.dart';
import '../widgets/settings_scaffold.dart';

/// The username friends find the user by. While typing, the page looks the
/// name up and says under the field whether it is free; Save sits in the
/// header.
class UsernameSettingsPage extends StatefulWidget {
  const UsernameSettingsPage({super.key});

  @override
  State<UsernameSettingsPage> createState() => _UsernameSettingsPageState();
}

class _UsernameSettingsPageState extends State<UsernameSettingsPage> {
  late final _username = TextEditingController(
    text: context.read<SessionController>().profile?.username ?? '',
  );
  bool _saving = false;
  Timer? _lookUp;

  /// The username last looked up and whether someone has it; null while
  /// typing, when it breaks the rules or when it is the user's own.
  String? _checked;
  bool _taken = false;

  @override
  void dispose() {
    _lookUp?.cancel();
    PopupNotificationService.hide();
    _username.dispose();
    super.dispose();
  }

  /// Looks the typed username up half a second after the last keystroke.
  void _onChanged(String input) {
    _lookUp?.cancel();
    setState(() => _checked = null);
    final username = Usernames.normalize(input);
    final own = context.read<SessionController>().profile?.username;
    if (Usernames.validate(username) != null || username == own) return;
    _lookUp = Timer(const Duration(milliseconds: 500), () => _check(username));
  }

  Future<void> _check(String username) async {
    final bool taken;
    try {
      taken = await context.read<UserRepository>().isUsernameTaken(username);
    } catch (e) {
      AppLogger.warning('Could not check the username', error: e);
      return;
    }
    // Typed on meanwhile: the answer is about an older name.
    if (!mounted || Usernames.normalize(_username.text) != username) return;
    setState(() {
      _checked = username;
      _taken = taken;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final users = context.read<UserRepository>();
    final uid = context.read<SessionController>().uid!;

    setState(() => _saving = true);
    final failure = await AccountSettings.saveUsername(
      users,
      uid,
      _username.text,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (failure == null) _checked = null;
    });

    if (failure == null) {
      PopupNotificationService.showSuccess(
        context: context,
        message: context.l10n.settingsUsernameUpdated,
      );
    } else {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    }
  }

  /// "@alice is free" with a green check, or "@alice is taken" in red.
  Widget? _availability(AppLocalizations l10n) {
    final checked = _checked;
    if (checked == null) return null;
    return Row(
      children: [
        if (!_taken) ...[
          Image.asset(
            AppIcons.profileDone,
            width: 16,
            color: AppColors.brandGreen,
          ),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            _taken
                ? l10n.settingsUsernameTaken('@$checked')
                : l10n.settingsUsernameAvailable('@$checked'),
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: _taken ? AppColors.danger : context.palette.accentText,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsUsername,
      description: l10n.settingsUsernameDescription,
      trailing: PageHeaderTextButton(
        label: l10n.commonSave,
        enabled: !_saving && !(_checked != null && _taken),
        onTap: _save,
      ),
      children: [
        OptionsFieldCard(
          footer: l10n.commonUsernameRules,
          children: [
            OptionsInputField(
              controller: _username,
              label: l10n.settingsUsername,
              hintText: l10n.settingsUsernameHint,
              prefix: '@',
              status: _availability(l10n),
              maxLength: Usernames.maxLength,
              autofocus: true,
              autofillHints: const [AutofillHints.newUsername],
              textInputAction: TextInputAction.done,
              onChanged: _onChanged,
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
      ],
    );
  }
}
