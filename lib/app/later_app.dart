import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/l10n/l10n.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/themed_asset_bundle.dart';
import '../features/settings/settings_store.dart';
import '../features/snow/snow.dart';
import 'appearance/appearance_controller.dart';
import 'appearance/appearance_crossfade.dart';
import 'appearance/ui_scale_view.dart';
import 'router/app_routes.dart';
import 'session/auth_gate.dart';

/// System bars over the app: transparent, icons dark on light pages and light
/// on dark ones. Screens over photos set their own region.
SystemUiOverlayStyle systemBarsFor(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemStatusBarContrastEnforced: false,
    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    statusBarBrightness: brightness,
    systemNavigationBarIconBrightness: dark
        ? Brightness.light
        : Brightness.dark,
  );
}

class LaterApp extends StatelessWidget {
  const LaterApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appearance = context.watch<AppearanceController>();
    return MaterialApp(
      navigatorKey: AppRoutes.navigatorKey,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: appearance.themeMode,
      // No colour lerp: AppearanceCrossfade fades a picture of the old look
      // instead (one rebuild, not one per frame).
      themeAnimationDuration: Duration.zero,
      locale: appearance.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final locale = Localizations.localeOf(context);
        AppL10n.update(locale);
        // Pushes are written by the server in the language the app shows.
        context.read<SettingsStore>().syncLanguage(locale.languageCode);
        final brightness = Theme.of(context).brightness;
        return AppearanceCrossfade(
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: systemBarsFor(brightness),
            child: ThemedAssets(
              dark: brightness == Brightness.dark,
              // Seasonal snowfall drawn over every screen (part of the design).
              // Around the scale view: that rebuilds what is in it when the
              // interface size changes.
              child: SnowHost(
                settings: context.read<SnowSettings>(),
                child: UiScaleView(
                  scale: appearance.uiSize.scale,
                  child: child ?? const SizedBox(),
                ),
              ),
            ),
          ),
        );
      },
      home: const AuthGate(),
    );
  }
}
