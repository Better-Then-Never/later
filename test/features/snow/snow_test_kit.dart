import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/appearance/ui_scale_view.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/snow/engine/snow_drift.dart';
import 'package:later/features/snow/engine/snow_weather.dart';
import 'package:later/features/snow/painting/drift_painter.dart';
import 'package:later/features/snow/snow.dart';
import 'package:later/features/snow/widgets/snow_scope.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The settings of a new install, on a winter's day unless [now] says
/// otherwise.
Future<SnowSettings> snowSettings({DateTime Function()? now}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = PreferencesStore();
  await prefs.init();
  return SnowSettings(prefs, now: now ?? () => DateTime(2026, 12, 24));
}

final _navigator = GlobalKey<NavigatorState>();

/// An app put together as `LaterApp` is: the host round the scale view, and
/// the pages inside. Without [settings] there is no host.
Widget snowyApp({
  required SnowSettings? settings,
  required Widget home,
  double scale = 1,
}) => MaterialApp(
  navigatorKey: _navigator,
  locale: const Locale('en'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  builder: (context, child) {
    final app = UiScaleView(scale: scale, child: child!);
    return settings == null ? app : SnowHost(settings: settings, child: app);
  },
  home: home,
);

/// Counts how often it is painted.
class PaintProbe extends CustomPainter {
  int count = 0;

  @override
  void paint(Canvas canvas, Size size) => count++;

  @override
  bool shouldRepaint(PaintProbe old) => false;
}

/// The weather of the host in the tree.
SnowWeather weatherIn(WidgetTester tester) =>
    tester.widget<SnowScope>(find.byType(SnowScope)).weather;

/// The snow on the only bar in the tree; null while that is bare.
SnowDrift? driftIn(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((layer) => layer.painter)
    .whereType<DriftPainter>()
    .singleOrNull
    ?.drift;

/// How much snow lies there (dp²).
double snowIn(SnowDrift drift) =>
    drift.heights.fold(0.0, (sum, height) => sum + height) * drift.spacing;

/// Lets [seconds] pass in frames as long as the snow takes in one step.
Future<void> letSnow(WidgetTester tester, double seconds) async {
  for (var i = 0; i < (seconds * 20).round(); i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
