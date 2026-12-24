import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/appearance/appearance_controller.dart';
import '../../app/router/app_page_route.dart';
import '../../app/session/session_controller.dart';
import '../../core/config/feature_flags.dart';
import '../../core/l10n/l10n.dart';
import '../../data/models/capsule.dart';
import '../../data/repositories/repositories.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/options/options_section.dart';
import '../../shared/widgets/options/options_settings_row.dart';
import '../friends/friends_store.dart';
import '../profile/edit_profile_page.dart';
import '../profile/postcard/own_postcard.dart';
import '../snow/snow.dart';
import 'app_info.dart';
import 'device_settings_store.dart';
import 'pages/about_page.dart';
import 'pages/appearance_settings_page.dart';
import 'pages/blocked_users_page.dart';
import 'pages/delete_account_page.dart';
import 'pages/device_settings_page.dart';
import 'pages/email_settings_page.dart';
import 'pages/help_page.dart';
import 'pages/map_data_page.dart';
import 'pages/name_settings_page.dart';
import 'pages/notification_settings_page.dart';
import 'pages/password_settings_page.dart';
import 'pages/permissions_settings_page.dart';
import 'pages/privacy_settings_page.dart';
import 'pages/snow_settings_page.dart';
import 'pages/storage_settings_page.dart';
import 'pages/username_settings_page.dart';
import 'settings_store.dart';
import 'widgets/settings_scaffold.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  /// What the Password row shows for an account that has one.
  static const _dots = '••••••••';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<SessionController>();
    final profile = session.profile;
    final auth = context.read<AuthRepository>();
    final hasPassword = auth.hasPassword;
    final notificationsOn = context.select<SettingsStore, bool>(
      (s) => s.notifications.enabled,
    );
    final blockedCount = context.select<FriendsStore, int>(
      (s) => s.blocked.length,
    );
    final mapLook = context.select<DeviceSettingsStore, MapLook>(
      (s) => s.mapLook,
    );
    final themeMode = context.select<AppearanceController, ThemeMode>(
      (a) => a.themeMode,
    );
    final isWinter = context.select<SnowSettings, bool>((s) => s.inSeason);
    final snowOn = context.select<SnowSettings, bool>((s) => s.enabled);
    // Rebuilds when the language changes (the row shows its name).
    context.select<AppearanceController, String?>((a) => a.language);
    final defaultVisibility = context.select<SettingsStore, CapsulePrivacy>(
      (s) => s.privacy.defaultVisibility,
    );

    return SettingsScaffold(
      title: l10n.settingsTitle,
      children: [
        // Your postcard first: how people see you (Profile v4).
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: MiniOwnPostcard(
            onTap: () => Navigator.of(
              context,
            ).push(appRoute<void>(const EditProfilePage())),
          ),
        ),
        OptionsSection(
          title: l10n.settingsSectionAccount,
          children: [
            OptionsSettingsRow(
              title: l10n.settingsName,
              value: profile?.name ?? l10n.commonLoading,
              navigateTo: const NameSettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsUsername,
              value: '@${profile?.username ?? l10n.commonLoading}',
              navigateTo: const UsernameSettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsEmail,
              // From Auth: the copy in users/{uid} is to be removed
              // (MIGRATIONS_NEEDED.md).
              value: session.email ?? l10n.commonLoading,
              navigateTo: const EmailSettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsPassword,
              // "Google" fits the value's room; the page says the rest.
              value: hasPassword ? _dots : 'Google',
              navigateTo: const PasswordSettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsSignInMethods,
              value: [
                if (hasPassword) l10n.settingsSignInEmail,
                if (auth.hasGoogle) 'Google',
              ].join(' · '),
              withDivider: false,
            ),
          ],
        ),
        OptionsSection(
          title: l10n.settingsSectionNotificationsPrivacy,
          children: [
            OptionsSettingsRow(
              title: l10n.settingsNotifications,
              value: notificationsOn
                  ? l10n.settingsNotificationsOn
                  : l10n.settingsNotificationsOff,
              navigateTo: const NotificationSettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsPrivacy,
              value: PrivacySettingsPage.visibilityName(
                l10n,
                defaultVisibility,
              ),
              navigateTo: const PrivacySettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsBlockedUsers,
              value: blockedCount == 0
                  ? l10n.settingsBlockedNobody
                  : l10n.settingsBlockedCount(blockedCount),
              navigateTo: const BlockedUsersPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsAppPermissions,
              withDivider: false,
              navigateTo: const PermissionsSettingsPage(),
            ),
          ],
        ),
        OptionsSection(
          title: l10n.settingsSectionThisPhone,
          children: [
            OptionsSettingsRow(
              title: l10n.settingsAppearance,
              value: AppearanceSettingsPage.themeName(l10n, themeMode),
              navigateTo: const AppearanceSettingsPage(),
            ),
            if (isWinter)
              OptionsSettingsRow(
                title: l10n.settingsSnow,
                value: snowOn ? l10n.settingsSnowOn : l10n.settingsSnowOff,
                navigateTo: const SnowSettingsPage(),
              ),
            OptionsSettingsRow(
              title: l10n.settingsLanguage,
              value: LanguageSettingsPage.currentName(context),
              navigateTo: const LanguageSettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsMapAndCamera,
              // The MapLibre tiles have no satellite look: no map look to show.
              value: FeatureFlags.mapLibre ? null : mapLook.label,
              navigateTo: const DeviceSettingsPage(),
            ),
            OptionsSettingsRow(
              title: l10n.settingsDataAndStorage,
              withDivider: false,
              navigateTo: const StorageSettingsPage(),
            ),
          ],
        ),
        OptionsSection(
          title: l10n.settingsSectionSupport,
          children: [
            OptionsSettingsRow(
              title: l10n.settingsHelp,
              navigateTo: const HelpPage(),
            ),
            FutureBuilder<AppInfo>(
              future: AppInfo.load(),
              builder: (context, snapshot) => OptionsSettingsRow(
                title: l10n.settingsAboutLater,
                value: switch (snapshot.data?.version) {
                  final v? when v.isNotEmpty => v,
                  _ => null,
                },
                navigateTo: const AboutPage(),
              ),
            ),
            OptionsSettingsRow(
              title: l10n.settingsMapData,
              withDivider: false,
              navigateTo: const MapDataPage(),
            ),
          ],
        ),
        OptionsSection(
          children: [
            OptionsSettingsRow(
              title: l10n.settingsLogOut,
              danger: true,
              withDivider: false,
              onTap: () {
                ConfirmDialog.show(
                  context: context,
                  title: l10n.settingsLogOutConfirm,
                  // The session resets every per-user store and the auth
                  // gate shows the login page.
                  onConfirm: () => context.read<SessionController>().signOut(),
                );
              },
            ),
          ],
        ),
        // Apart from Log out: one can't be tapped for the other (owner,
        // 3 Dec).
        OptionsSection(
          children: [
            OptionsSettingsRow(
              title: l10n.settingsDeleteAccount,
              danger: true,
              withDivider: false,
              navigateTo: const DeleteAccountPage(),
            ),
          ],
        ),
      ],
    );
  }
}
