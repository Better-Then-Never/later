import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../snow/snow.dart';
import '../widgets/settings_scaffold.dart';

/// The winter snow on this phone: whether it falls, how much and how fast,
/// and what it does on the bars. Changes apply at once: the snow over this
/// very page shows them.
class SnowSettingsPage extends StatelessWidget {
  const SnowSettingsPage({super.key});

  static String amountName(AppLocalizations l10n, SnowAmount amount) =>
      switch (amount) {
        SnowAmount.auto => l10n.settingsSnowAmountAuto,
        SnowAmount.light => l10n.settingsSnowAmountLight,
        SnowAmount.normal => l10n.settingsSnowAmountNormal,
        SnowAmount.heavy => l10n.settingsSnowAmountHeavy,
      };

  static String speedName(AppLocalizations l10n, SnowSpeed speed) =>
      switch (speed) {
        SnowSpeed.calm => l10n.settingsSnowSpeedCalm,
        SnowSpeed.normal => l10n.settingsSnowSpeedNormal,
        SnowSpeed.brisk => l10n.settingsSnowSpeedBrisk,
      };

  @override
  Widget build(BuildContext context) {
    final snow = context.watch<SnowSettings>();
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsSnow,
      description: l10n.settingsSnowDescription,
      children: [
        OptionsSection(
          footer: snow.enabled && SnowHost.isMotionReduced(context)
              ? l10n.settingsSnowMotionReduced
              : null,
          children: [
            OptionsSwitchRow(
              title: l10n.settingsSnow,
              value: snow.enabled,
              withDivider: false,
              onChanged: snow.setEnabled,
            ),
          ],
        ),
        if (snow.enabled) ...[
          OptionsSection(
            title: l10n.settingsSectionSnowAmount,
            children: [
              for (final amount in SnowAmount.values)
                SettingsChoiceRow(
                  title: amountName(l10n, amount),
                  subtitle: amount == SnowAmount.auto
                      ? l10n.settingsSnowAmountAutoHint
                      : null,
                  selected: snow.amount == amount,
                  withDivider: amount != SnowAmount.values.last,
                  onTap: () => snow.setAmount(amount),
                ),
            ],
          ),
          OptionsSection(
            title: l10n.settingsSectionSnowSpeed,
            children: [
              for (final speed in SnowSpeed.values)
                SettingsChoiceRow(
                  title: speedName(l10n, speed),
                  selected: snow.speed == speed,
                  withDivider: speed != SnowSpeed.values.last,
                  onTap: () => snow.setSpeed(speed),
                ),
            ],
          ),
          OptionsSection(
            children: [
              OptionsSwitchRow(
                title: l10n.settingsSnowPilesUp,
                subtitle: l10n.settingsSnowPilesUpHint,
                value: snow.drifts,
                onChanged: snow.setDrifts,
              ),
              OptionsSwitchRow(
                title: l10n.settingsSnowMovement,
                subtitle: l10n.settingsSnowMovementHint,
                value: snow.reactsToMovement,
                withDivider: false,
                onChanged: snow.setReactsToMovement,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
