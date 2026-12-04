import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../data/services/location_service.dart';
import '../../data/services/preferences_store.dart';
import '../../shared/widgets/splash_logo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import 'package:later/core/theme/app_motion.dart';
import 'widgets/auth_art.dart';
import 'widgets/auth_ui.dart';

class AppPermission {
  /// Title and text in the app's language.
  final String Function(AppLocalizations l10n) name;
  final String Function(AppLocalizations l10n) description;

  /// The green button: "Allow camera".
  final String Function(AppLocalizations l10n) allow;
  final String iconAsset;
  final Permission permission;

  /// The picture panel's colour, how strong, and its two pins.
  final Color tint;
  final double strength;
  final (String, String) pins;

  AppPermission({
    required this.name,
    required this.description,
    required this.allow,
    required this.permission,
    required this.iconAsset,
    required this.tint,
    required this.strength,
    required this.pins,
  });
}

class PermissionGatePage extends StatefulWidget {
  final VoidCallback onAllGranted;

  const PermissionGatePage({
    super.key,
    required this.uid,
    required this.onAllGranted,
  });

  /// The signed-in user: the onboarding is shown once per account.
  final String uid;

  @override
  State<PermissionGatePage> createState() => _PermissionGatePageState();
}

class _PermissionGatePageState extends State<PermissionGatePage>
    with WidgetsBindingObserver {
  final Map<Permission, PermissionStatus> _statuses = {};
  bool _loaded = false;
  bool _navigated = false;
  late final PageController _pageController;
  int _currentPage = 0;

  final List<AppPermission> _permissionsList = [
    AppPermission(
      name: (l10n) => l10n.authPermissionCameraTitle,
      description: (l10n) => l10n.authPermissionCameraText,
      allow: (l10n) => l10n.authPermissionCameraAllow,
      permission: Permission.camera,
      iconAsset: AppIcons.cameraFull,
      tint: AppColors.placeYellow,
      strength: 0.22,
      pins: (AuthArt.pinRed, AuthArt.pinBlue),
    ),
    AppPermission(
      name: (l10n) => l10n.authPermissionLocationTitle,
      description: (l10n) => l10n.authPermissionLocationText,
      permission: Platform.isIOS
          ? Permission.locationWhenInUse
          : Permission.location,
      allow: (l10n) => l10n.authPermissionLocationAllow,
      iconAsset: AppIcons.capsuleLocation,
      tint: AppColors.brandGreen,
      strength: 0.2,
      pins: (AuthArt.pinYellow, AuthArt.pinPurple),
    ),
    AppPermission(
      name: (l10n) => l10n.authPermissionNotificationsTitle,
      description: (l10n) => l10n.authPermissionNotificationsText,
      permission: Permission.notification,
      allow: (l10n) => l10n.authPermissionNotificationsAllow,
      iconAsset: AppIcons.notificationsBlackFull,
      tint: AppColors.infoBlue,
      strength: 0.14,
      pins: (AuthArt.pinGreen, AuthArt.pinOrange),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_loaded) _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may have granted a permission in the system settings.
    if (state == AppLifecycleState.resumed && _loaded) _refreshStatuses();
  }

  Future<void> _readStatuses() async {
    for (final item in _permissionsList) {
      _statuses[item.permission] = await item.permission.status;
    }
  }

  bool _isGranted(AppPermission p) =>
      _statuses[p.permission]?.isGranted ?? false;

  /// First page whose permission is still missing (0 when none).
  int _firstPendingIndex({int from = 0}) {
    for (var i = from; i < _permissionsList.length; i++) {
      if (!_isGranted(_permissionsList[i])) return i;
    }
    for (var i = 0; i < from && i < _permissionsList.length; i++) {
      if (!_isGranted(_permissionsList[i])) return i;
    }
    return 0;
  }

  static const _seenKey = 'permission_onboarding';

  Future<void> _checkPermissions() async {
    final prefs = context.read<PreferencesStore>();
    final seen = await prefs.string(widget.uid, _seenKey) == 'done';
    await _readStatuses();
    if (!mounted) return;

    // Shown once per account on this phone: afterwards each feature asks
    // for its permission when it needs it (F-42).
    if (seen || _permissionsList.every(_isGranted)) {
      _navigated = true;
      widget.onAllGranted();
    } else {
      _currentPage = _firstPendingIndex();
      _pageController = PageController(initialPage: _currentPage);
      setState(() => _loaded = true);
    }
  }

  Future<void> _refreshStatuses() async {
    await _readStatuses();
    if (!mounted) return;
    setState(() {});
    _checkIfAllGranted();
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    _statuses[permission] = status;
    if (!mounted) return;
    setState(() {});
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }

    if (status.isGranted) {
      // Location just allowed: the phone starts finding where it is now,
      // while the next page is read, so the map does not wait for it.
      if (permission == Permission.location ||
          permission == Permission.locationWhenInUse) {
        unawaited(context.read<LocationService>().currentPosition());
      }
      await _next();
    }
  }

  /// The next page still asking for something, or into the app after the
  /// last one: every permission is optional here.
  Future<void> _next() async {
    for (var i = _currentPage + 1; i < _permissionsList.length; i++) {
      if (!_isGranted(_permissionsList[i])) {
        await _pageController.animateToPage(
          i,
          duration: AppMotion.reveal,
          curve: AppMotion.enter,
        );
        return;
      }
    }
    await _finish();
  }

  Future<void> _finish() async {
    if (_navigated) return;
    _navigated = true;
    await context.read<PreferencesStore>().setString(
      widget.uid,
      _seenKey,
      'done',
    );
    if (mounted) widget.onAllGranted();
  }

  void _checkIfAllGranted() {
    if (_navigated || !_loaded) return;

    if (_statuses.length != _permissionsList.length) return;

    final allRequiredGranted = _permissionsList.every(
      (p) => _statuses[p.permission]?.isGranted ?? false,
    );

    if (allRequiredGranted && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finish();
      });
    }
  }

  /// How far page [index] is from the middle of the screen, in pages.
  double _drift(int index) {
    if (!_pageController.hasClients ||
        !_pageController.position.haveDimensions) {
      return (index - _currentPage).toDouble();
    }
    return index - (_pageController.page ?? _currentPage.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    // At every start, for a few frames: the splash's picture, not a
    // loader on another colour (docs/map/COLD_START.md).
    if (!_loaded) return const SplashLogo();

    final l10n = context.l10n;
    final current = _permissionsList[_currentPage];
    final granted = _isGranted(current);

    // Figma "Sign in / Permissions": the welcome pages' shape. What the
    // permission is for, in a picture and two lines; one green button
    // that asks, and "Not now" under it: nothing here is required.
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AuthStyle.maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _permissionsList.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      final item = _permissionsList[index];
                      return AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 12),
                            const Spacer(),
                            AuthHero(
                              tint: item.tint,
                              strength: item.strength,
                              child: PermissionArt(
                                icon: item.iconAsset,
                                pins: item.pins,
                                drift: _drift(index),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AuthStyle.textSide,
                                20,
                                AuthStyle.textSide,
                                0,
                              ),
                              child: Semantics(
                                header: true,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    item.name(l10n),
                                    textAlign: TextAlign.center,
                                    style: AuthStyle.title(context),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AuthStyle.textSide,
                                10,
                                AuthStyle.textSide,
                                0,
                              ),
                              // Three lines are kept for it, so the pages
                              // are the same height.
                              child: SizedBox(
                                height: 60,
                                child: Text(
                                  item.description(l10n),
                                  textAlign: TextAlign.center,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: AuthStyle.subtitle(context),
                                ),
                              ),
                            ),
                            const Spacer(flex: 2),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AuthStyle.textSide,
                    20,
                    AuthStyle.textSide,
                    12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, _) => AuthDots(
                            count: _permissionsList.length,
                            page: -_drift(0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      AuthButton(
                        label: granted
                            ? l10n.commonContinue
                            : current.allow(l10n),
                        onPressed: granted
                            ? _next
                            : () => _requestPermission(current.permission),
                      ),
                      const SizedBox(height: 4),
                      // Kept in place when the permission is already
                      // given, so the button does not jump.
                      Visibility(
                        visible: !granted,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: AuthButton(
                          kind: AuthButtonKind.quiet,
                          label: l10n.authPermissionNotNow,
                          onPressed: _next,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
