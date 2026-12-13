import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/session/session_controller.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/options/options_input_field.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../account_settings.dart';
import '../widgets/settings_scaffold.dart';
import '../../../shared/widgets/drawn_icon.dart';
import '../../../core/assets/app_assets.dart';

/// Deletes the account for good, after a last confirmation and the
/// password (or Google) check.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _password = TextEditingController();
  bool _deleting = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_deleting) return;
    ConfirmDialog.show(
      context: context,
      title: context.l10n.settingsDeleteConfirm,
      confirmText: context.l10n.commonDelete,
      onConfirm: _delete,
    );
  }

  Future<void> _delete() async {
    setState(() => _deleting = true);
    final session = context.read<SessionController>();
    final failure = await AccountSecurity.deleteAccount(
      context.read<AuthRepository>(),
      session.deleteAccount,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _deleting = false);
    if (failure == null) {
      // Signed out: the auth gate shows the welcome page.
      AppRoutes.backToRoot();
      return;
    }
    if (failure is CancelledFailure) return;
    PopupNotificationService.showError(
      context: context,
      message: failure.message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPassword = context.read<AuthRepository>().hasPassword;
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsDeleteAccount,
      description: l10n.settingsDeleteDescription,
      buttonText: l10n.settingsDeleteButton,
      onButton: _confirm,
      busy: _deleting,
      destructive: true,
      children: [
        _WarningCard(l10n.settingsDeleteNote),
        if (hasPassword)
          OptionsFieldCard(
            children: [
              OptionsInputField(
                controller: _password,
                hintText: l10n.settingsYourPassword,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _confirm(),
              ),
            ],
          )
        else
          SettingsTextCard(l10n.settingsGoogleConfirmsNote),
      ],
    );
  }
}

/// What deleting removes, next to a warning sign on a red disc (the glyph
/// is a placeholder until the owner draws one).
class _WarningCard extends StatelessWidget {
  const _WarningCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: CardV2(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: DrawnIcon(
                AppIcons.drawnInfo,
                size: 24,
                color: palette.icon,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.body.copyWith(
                  fontSize: 15,
                  height: 1.4,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
