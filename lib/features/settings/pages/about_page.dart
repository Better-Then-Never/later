import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/config/app_links.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../../shared/widgets/options/options_settings_row.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../app_info.dart';
import '../widgets/settings_scaffold.dart';

/// The app's version and legal documents (the map's sources and the
/// licenses have a page of their own, Settings > Map data and licenses).
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _open(BuildContext context, String url) async {
    if (await AppInfo.openUrl(url) || !context.mounted) return;
    PopupNotificationService.showError(
      context: context,
      message: context.l10n.settingsAboutOpenFailed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return FutureBuilder<AppInfo>(
      future: AppInfo.load(),
      builder: (context, snapshot) {
        final info = snapshot.data;
        final version = info?.label ?? '...';
        // "Later 0.0.38" under the logo; the row has the build too.
        final short = info == null || info.version.isEmpty
            ? version
            : info.version;
        return SettingsScaffold(
          title: l10n.settingsAboutLater,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                children: [
                  Image.asset(AppImages.laterLogo, width: 72),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.appName} $short',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            OptionsSection(
              children: [
                OptionsSettingsRow(
                  title: l10n.settingsAboutVersion,
                  value: version,
                ),
                OptionsSettingsRow(
                  title: l10n.settingsAboutPrivacy,
                  onTap: () => _open(context, AppLinks.privacyPolicy),
                ),
                OptionsSettingsRow(
                  title: l10n.settingsAboutTerms,
                  withDivider: false,
                  onTap: () => _open(context, AppLinks.termsOfService),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
