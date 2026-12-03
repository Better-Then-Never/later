import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../widgets/settings_scaffold.dart';

/// What the phone lets Later use (camera, location, notifications), each
/// with a switch: asking for it here, giving it back in the phone's
/// settings.
class PermissionsSettingsPage extends StatefulWidget {
  const PermissionsSettingsPage({super.key});

  @override
  State<PermissionsSettingsPage> createState() =>
      _PermissionsSettingsPageState();
}

class _PermissionsSettingsPageState extends State<PermissionsSettingsPage>
    with WidgetsBindingObserver {
  final Map<Permission, PermissionStatus> _permissionStatuses = {};
  bool _isLoading = true;

  final List<AppPermissionSetting> _permissions = [
    AppPermissionSetting(
      name: (l10n) => l10n.settingsPermissionCamera,
      description: (l10n) => l10n.settingsPermissionCameraDescription,
      permission: Permission.camera,
      iconAsset: AppIcons.cameraFull,
    ),
    AppPermissionSetting(
      name: (l10n) => l10n.settingsPermissionLocation,
      description: (l10n) => l10n.settingsPermissionLocationDescription,
      permission: Platform.isIOS
          ? Permission.locationWhenInUse
          : Permission.location,
      iconAsset: AppIcons.capsuleLocation,
    ),
    AppPermissionSetting(
      name: (l10n) => l10n.settingsNotifications,
      description: (l10n) => l10n.settingsPermissionNotificationsDescription,
      permission: Permission.notification,
      iconAsset: AppIcons.notificationsBlackFull,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadPermissionStatuses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the system settings: show what the user changed there
  /// (BUG-091).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadPermissionStatuses();
  }

  Future<void> _loadPermissionStatuses() async {
    for (var permission in _permissions) {
      final status = await permission.permission.status;
      _permissionStatuses[permission.permission] = status;
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _togglePermission(Permission permission) async {
    final currentStatus = _permissionStatuses[permission];

    if (currentStatus?.isGranted ?? false) {
      // Permission is granted, show dialog to revoke
      _showSettingsDialog(revoke: true);
    } else {
      // Permission is not granted, request it
      await _requestPermission(permission);
    }
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    if (!mounted) return; // BUG-090

    if (status.isPermanentlyDenied) {
      _showSettingsDialog(revoke: false);
    } else {
      _permissionStatuses[permission] = status;
      if (mounted) setState(() {});
    }
  }

  /// Revoking, or asking again after "Do not ask again", happens in the
  /// system settings.
  void _showSettingsDialog({required bool revoke}) {
    final l10n = context.l10n;
    ConfirmDialog.show(
      context: context,
      title: revoke
          ? l10n.settingsPermissionRevokeTitle
          : l10n.settingsPermissionRequiredTitle,
      message: revoke
          ? l10n.settingsPermissionRevokeBody
          : l10n.settingsPermissionRequiredBody,
      confirmText: l10n.settingsPermissionOpenSettings,
      confirmButtonColor: AppColors.brandGreen,
      onConfirm: openAppSettings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsAppPermissions,
      description: l10n.settingsPermissionsDescription,
      children: [
        if (_isLoading)
          // Rows of a known shape: skeleton rows (Figma "Loading states").
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SkeletonRowsCard(rows: 4),
          )
        else
          OptionsSection(
            children: [
              for (final (i, permission) in _permissions.indexed)
                _PermissionRow(
                  permission: permission,
                  status:
                      _permissionStatuses[permission.permission] ??
                      PermissionStatus.denied,
                  last: i == _permissions.length - 1,
                  onToggle: () => _togglePermission(permission.permission),
                ),
            ],
          ),
      ],
    );
  }
}

/// One permission: its icon, name, what it is for, a chip with its state
/// and the switch.
class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.permission,
    required this.status,
    required this.last,
    required this.onToggle,
  });

  final AppPermissionSetting permission;
  final PermissionStatus status;
  final bool last;
  final VoidCallback onToggle;

  static String _statusText(AppLocalizations l10n, PermissionStatus status) =>
      switch (status) {
        PermissionStatus.granted => l10n.settingsPermissionGranted,
        PermissionStatus.denied => l10n.settingsPermissionDenied,
        PermissionStatus.restricted => l10n.settingsPermissionRestricted,
        PermissionStatus.limited => l10n.settingsPermissionLimited,
        PermissionStatus.permanentlyDenied =>
          l10n.settingsPermissionPermanentlyDenied,
        PermissionStatus.provisional => l10n.settingsPermissionProvisional,
      };

  /// The chip's fill (at 10 %) and its words.
  static (Color, Color) _statusColors(
    AppPalette palette,
    PermissionStatus status,
  ) => switch (status) {
    PermissionStatus.granted => (AppColors.brandGreen, palette.accentText),
    PermissionStatus.denied ||
    PermissionStatus.permanentlyDenied => (AppColors.danger, AppColors.danger),
    PermissionStatus.restricted ||
    PermissionStatus.limited ||
    PermissionStatus.provisional => (
      AppColors.warningOrange,
      AppColors.warningOrange,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final (fill, ink) = _statusColors(palette, status);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: Center(
                  child: Image.asset(
                    permission.iconAsset,
                    width: 26,
                    height: 26,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      permission.name(l10n),
                      style: AppTextStyles.body.copyWith(
                        fontSize: 16,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      permission.description(l10n),
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        height: 1.3,
                        color: palette.textSecondary,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: fill.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _statusText(l10n, status),
                          style: AppTextStyles.body.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppSwitch(
                value: status.isGranted,
                onChanged: (_) => onToggle(),
                compact: true,
              ),
            ],
          ),
        ),
        if (!last) const OptionsDivider(indent: 58),
      ],
    );
  }
}

class AppPermissionSetting {
  /// The name and what it is for, in the app's language.
  final String Function(AppLocalizations l10n) name;
  final String Function(AppLocalizations l10n) description;
  final String iconAsset;
  final Permission permission;

  AppPermissionSetting({
    required this.name,
    required this.description,
    required this.iconAsset,
    required this.permission,
  });
}
