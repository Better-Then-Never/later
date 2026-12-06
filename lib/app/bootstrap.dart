import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/logging/app_logger.dart';
import '../core/theme/themed_asset_bundle.dart';
import '../data/services/preferences_store.dart';
import '../core/theme/font_warmup.dart';
import '../features/achievements/achievement_icon.dart';
import '../features/map/map_licenses.dart';
import '../firebase_options.dart';
import 'app_scope.dart';
// The background jobs' entry points (UploadWorker.kt, PlacesWorker.kt) must
// be part of the compiled app; nothing here calls them.
// ignore: unused_import
import 'background_places_main.dart' show backgroundPlacesMain;
// ignore: unused_import
import 'background_uploads_main.dart' show backgroundUploadsMain;
import 'firebase_setup.dart';
import 'font_licenses.dart';
import 'appearance/appearance_controller.dart';
import 'later_app.dart';
import 'shell/startup_report.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  StartupReport.begin();
  MapLicenses.register();
  FontLicenses.register();

  // Crash reports (Firebase Crashlytics), from released builds only and
  // never from one pointed at the local emulators: what failed and where
  // in the code, no account data.
  var reportCrashes = false;
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    // Logged as a warning here: the report below is the one that counts.
    AppLogger.warning(
      // In debug builds the full report names the widget that failed (e.g.
      // the creator of an overflowing Flex); release builds stay terse.
      kDebugMode ? 'Flutter error\n$details' : 'Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
    if (reportCrashes) {
      unawaited(FirebaseCrashlytics.instance.recordFlutterError(details));
    }
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.warning('Uncaught error', error: error, stackTrace: stack);
    if (reportCrashes) {
      // Not "fatal": the app goes on after it, and a fatal report hides
      // behind the build's symbols until they are uploaded.
      unawaited(
        FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          reason: 'Uncaught error',
        ),
      );
    }
    return true;
  };

  // Everything the first frame needs, in parallel: Firebase, the device
  // settings (theme, language, interface size: no flash of the wrong ones)
  // and the list of dark icon variants.
  final preferences = PreferencesStore();
  await Future.wait([
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    preferences.init(),
    ThemedAssetBundle.preload(),
    AchievementIcon.preloadArt(),
  ]);
  reportCrashes = kReleaseMode && !useFirebaseEmulator;
  if (reportCrashes) {
    // What the app logs as an error goes along, under its own words.
    AppLogger.onError = (message, error, stack) => unawaited(
      FirebaseCrashlytics.instance.recordError(
        error ?? message,
        stack ?? StackTrace.current,
        reason: message,
      ),
    );
  }
  unawaited(
    FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(reportCrashes)
        .catchError((Object e) {
          AppLogger.warning('Crash reports not set up', error: e);
        }),
  );
  // Fonts loaded and shaped now, not on the first frame of a page.
  FontWarmup.run();
  final appearance = AppearanceController(preferences);
  await appearance.load();
  // Draw under transparent status and navigation bars (styles.xml); screens
  // pad themselves with the real insets.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await configureFirestoreCache(preferences);
  await connectEmulatorsIfAsked();
  indexFirestoreCache();

  // No FirebaseMessaging.onBackgroundMessage handler on purpose: every push
  // carries a `notification` payload, which the OS displays by itself while
  // the app is in the background or terminated, and taps arrive through
  // getInitialMessage/onMessageOpenedApp. Registering a handler starts a
  // second Flutter engine on Android's main thread at every launch; with an
  // empty handler that cost bought nothing and froze startup (POL-001).

  StartupReport.mark('run');
  runApp(
    AppScope(
      preferences: preferences,
      appearance: appearance,
      child: const LaterApp(),
    ),
  );
}
