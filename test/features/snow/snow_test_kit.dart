import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/appearance/ui_scale_view.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/snow/engine/snow_crumbs.dart';
import 'package:later/features/snow/engine/snow_drift.dart';
import 'package:later/features/snow/engine/snow_weather.dart';
import 'package:later/features/snow/painting/drift_painter.dart';
import 'package:later/features/snow/painting/particle_painters.dart';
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

/// The bar in the tree: the longest, as a chat has snow on the buttons beside
/// its text field too.
Finder barIn(WidgetTester tester) {
  final bars = find.byType(SnowLedge).evaluate().toList();
  double width(Element bar) => bar.size!.width;
  bars.sort((a, b) => width(b).compareTo(width(a)));
  return find.byElementPredicate((element) => element == bars.first);
}

/// All the snow in [bar]; none while that is bare.
List<SnowDrift> driftsIn(WidgetTester tester, Finder bar) => [
  for (final layer in tester.widgetList<CustomPaint>(
    find.descendant(of: bar, matching: find.byType(CustomPaint)),
  ))
    if (layer.painter case final DriftPainter painter) painter.drift,
];

/// The crumbs from the snow on [bar].
SnowCrumbs crumbsIn(WidgetTester tester, Finder bar) => tester
    .widgetList<CustomPaint>(
      find.descendant(of: bar, matching: find.byType(CustomPaint)),
    )
    .map((layer) => layer.painter)
    .whereType<CrumbPainter>()
    .single
    .crumbs;

/// The snow on [barIn]; null while that is bare.
SnowDrift? driftIn(WidgetTester tester) =>
    find.byType(SnowLedge).evaluate().isNotEmpty
    ? driftsIn(tester, barIn(tester)).singleOrNull
    : null;

/// How much snow lies there (dp²).
double snowIn(SnowDrift drift) =>
    drift.heights.fold(0.0, (sum, height) => sum + height) * drift.spacing;

/// Lets [seconds] pass in frames as long as the snow takes in one step.
Future<void> letSnow(WidgetTester tester, double seconds) async {
  for (var i = 0; i < (seconds * 20).round(); i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
