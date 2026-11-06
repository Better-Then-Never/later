import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../../shared/widgets/options/options_settings_row.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../map/map_credits.dart';
import '../app_info.dart';
import '../widgets/settings_scaffold.dart';

/// Where the map's data comes from (docs/map/ATTRIBUTION.md), each source
/// with its link, and the licenses of the code Later uses (owner, 2 Nov: a
/// page, not a sheet).
class MapDataPage extends StatelessWidget {
  const MapDataPage({super.key});

  Future<void> _open(BuildContext context, String url) async {
    if (await AppInfo.openUrl(url) || !context.mounted) return;
    PopupNotificationService.showError(
      context: context,
      message: context.l10n.settingsAboutOpenFailed,
    );
  }

  Future<void> _showLicenses(BuildContext context) async {
    final info = await AppInfo.load();
    if (!context.mounted) return;
    showLicensePage(
      context: context,
      applicationName: context.l10n.appName,
      applicationVersion: info.label,
      applicationIcon: Padding(
        padding: const EdgeInsets.all(8),
        child: Image.asset(AppImages.laterLogo, width: 64, height: 64),
      ),
    );
  }

  Widget _credit(BuildContext context, MapCredit credit, {required bool last}) {
    final url = credit.url;
    return OptionsSettingsRow(
      title: credit.text,
      withDivider: !last,
      onTap: url == null ? null : () => _open(context, url),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsMapData,
      description: l10n.mapCreditsDescription,
      children: [
        FutureBuilder<List<MapCredit>>(
          future: MapCredits.load(),
          builder: (context, snapshot) {
            final credits = snapshot.data ?? const <MapCredit>[];
            if (credits.isEmpty) return const SizedBox.shrink();
            return OptionsSection(
              title: l10n.mapCreditsTitle,
              children: [
                for (final (i, credit) in credits.indexed)
                  _credit(context, credit, last: i == credits.length - 1),
              ],
            );
          },
        ),
        OptionsSection(
          children: [
            OptionsSettingsRow(
              title: l10n.mapCreditsImprove,
              onTap: () => _open(context, MapCredits.improveUrl),
            ),
            OptionsSettingsRow(
              title: l10n.mapCreditsRenderer,
              withDivider: false,
              onTap: () => _open(context, MapCredits.rendererUrl),
            ),
          ],
        ),
        OptionsSection(
          children: [
            OptionsSettingsRow(
              title: l10n.settingsAboutLicenses,
              withDivider: false,
              onTap: () => _showLicenses(context),
            ),
          ],
        ),
      ],
    );
  }
}
