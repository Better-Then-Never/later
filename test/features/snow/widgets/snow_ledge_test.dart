// Snow on a bar: swept by the fingers that pass, left alone under a sheet or
// another page, and never in the way of the bar itself.
import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_drift.dart';
import 'package:later/features/snow/engine/snow_quality.dart';
import 'package:later/features/snow/engine/snow_weather.dart';
import 'package:later/features/snow/painting/drift_painter.dart';
import 'package:later/features/snow/painting/particle_painters.dart';
import 'package:later/features/snow/painting/snow_pictures.dart';
import 'package:later/features/snow/snow.dart';
import 'package:later/features/snow/widgets/snow_layer.dart';
import 'package:later/features/snow/widgets/snow_scope.dart';

import '../snow_test_kit.dart';

/// A phone too slow for flakes.
class _DriftsOnly extends SnowQuality {
  @override
  SnowLevel get level => SnowLevel.driftsOnly;
}

void main() {
  late SnowSettings settings;

  setUp(() async => settings = await snowSettings());

  /// A bar 300 dp wide at the bottom of a page.
  Widget bar({
    double width = 300,
    double height = 60,
    double? limit,
    Widget child = const Text('bar'),
  }) => Align(
    alignment: Alignment.bottomCenter,
    child: SnowLedge(
      radius: 20,
      limit: limit,
      child: SizedBox(width: width, height: height, child: child),
    ),
  );

  Widget app(Widget home, {double scale = 1}) => snowyApp(
    settings: settings,
    home: Scaffold(body: home),
    scale: scale,
  );

  /// Just above the bar, [x] dp from its left end.
  Offset over(WidgetTester tester, double x) =>
      tester.getTopLeft(find.byType(SnowLedge)) + Offset(x, -6);

  Future<void> swipe(WidgetTester tester) async {
    final finger = await tester.startGesture(over(tester, 60));
    for (var x = 80.0; x <= 240; x += 20) {
      await finger.moveTo(over(tester, x));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
  }

  testWidgets('without a host it is only its child', (tester) async {
    await tester.pumpWidget(
      snowyApp(settings: null, home: Scaffold(body: bar())),
    );
    expect(find.text('bar'), findsOneWidget);
    expect(find.byType(SnowLayer), findsNothing);
    expect(driftIn(tester), isNull);
  });

  testWidgets('snow piles up, a finger sweeps it, and more falls', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar()));
    expect(snowIn(driftIn(tester)!), 0);
    await letSnow(tester, 35);
    final full = snowIn(driftIn(tester)!);
    expect(full, greaterThan(2500));

    await swipe(tester);
    final swept = snowIn(driftIn(tester)!);
    expect(swept, lessThan(full * 0.4));
    await letSnow(tester, 35);
    expect(snowIn(driftIn(tester)!), greaterThan(full * 0.95));
  });

  testWidgets('a bar that has to fill its place still does', (tester) async {
    await tester.pumpWidget(
      app(
        const Center(
          child: SizedBox(
            width: 300,
            height: 60,
            child: SnowLedge(
              radius: 20,
              child: Align(widthFactor: 1, heightFactor: 1, child: Text('bar')),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(
        find.ancestor(of: find.text('bar'), matching: find.byType(Align)),
      ),
      const Size(300, 60),
    );
  });

  testWidgets('once the bar is gone nobody watches the fingers', (
    tester,
  ) async {
    final router = GestureBinding.instance.pointerRouter;
    await tester.pumpWidget(app(const Text('no bar')));
    final routes = router.debugGlobalRouteCount;
    await tester.pumpWidget(app(bar()));
    expect(router.debugGlobalRouteCount, routes + 1);
    await tester.pumpWidget(app(const Text('no bar')));
    expect(router.debugGlobalRouteCount, routes);
  });

  testWidgets('it is swept where it is seen, at any interface size', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar(), scale: 1.12));
    await letSnow(tester, 35);
    final drift = driftIn(tester)!;
    final ledge = tester.getRect(find.byType(SnowLedge));
    expect(ledge.width, closeTo(300 * 1.12, 0.01));
    await tester.tapAt(ledge.topRight + const Offset(-60, -6));
    double heightAt(double x) => drift.heights[(x / drift.spacing).round()];
    expect(heightAt(300 - 60 / 1.12), lessThan(2));
    expect(heightAt(300 - 60 / 1.12 - 60), greaterThan(SnowDrift.highest / 2));
  });

  testWidgets('dragging a sheet over it sweeps nothing', (tester) async {
    late BuildContext page;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) {
            page = context;
            return bar();
          },
        ),
      ),
    );
    await letSnow(tester, 35);
    final drift = driftIn(tester)!;
    final before = snowIn(drift);

    unawaited(
      showModalBottomSheet<void>(
        context: page,
        builder: (_) => const SizedBox(height: 300, width: 800),
      ),
    );
    await tester.pumpAndSettle();
    await swipe(tester);
    expect(snowIn(drift), before);

    Navigator.of(page).pop();
    await tester.pumpAndSettle();
    await swipe(tester);
    expect(snowIn(drift), lessThan(before * 0.4));
  });

  testWidgets('on a page that is not shown the snow stays as it is', (
    tester,
  ) async {
    Widget tabs({required bool shown}) => app(
      TickerMode(
        enabled: shown,
        child: Offstage(offstage: !shown, child: bar()),
      ),
    );
    await tester.pumpWidget(tabs(shown: true));
    await letSnow(tester, 5);
    final drift = driftIn(tester)!;
    final before = snowIn(drift);
    await tester.pumpWidget(tabs(shown: false));
    await letSnow(tester, 5);
    expect(snowIn(drift), before);

    await tester.pumpWidget(tabs(shown: true));
    await letSnow(tester, 5);
    expect(driftIn(tester), same(drift));
    expect(snowIn(drift), greaterThan(before));
  });

  testWidgets('a higher bar keeps its snow, a wider one gets more', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar()));
    await letSnow(tester, 35);
    final drift = driftIn(tester)!;
    await swipe(tester);
    final before = snowIn(drift);
    await tester.pumpWidget(app(bar(height: 150)));
    expect(driftIn(tester), same(drift));
    expect(snowIn(drift), before);

    await letSnow(tester, 35);
    final full = snowIn(drift);
    await tester.pumpWidget(app(bar(width: 500, height: 150)));
    await letSnow(tester, 35);
    expect(snowIn(drift), greaterThan(full * 1.5));
  });

  testWidgets('under a limit the snow sinks, and without it grows back', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar()));
    await letSnow(tester, 35);
    final drift = driftIn(tester)!;
    double top() => drift.heights.reduce(max);
    final usual = top();
    final (page, inBar) = (tester.element(find.text('bar')), find.text('bar'));

    await tester.pumpWidget(app(bar(limit: 10)));
    await tester.pump(const Duration(milliseconds: 60));
    expect(top(), inExclusiveRange(10, usual), reason: 'on its way');
    await tester.pump(const Duration(milliseconds: 150));
    expect(top(), inInclusiveRange(9, 10));
    await letSnow(tester, 10);
    expect(top(), inInclusiveRange(9, 10));

    await tester.pumpWidget(app(bar()));
    await letSnow(tester, 1);
    expect(top(), lessThan(usual * 0.8), reason: 'it does not jump up');
    await letSnow(tester, 35);
    expect(top(), closeTo(usual, 0.2));
    expect(driftIn(tester), same(drift));
    expect(tester.element(inBar), same(page));
  });

  testWidgets('without drifts the bar is bare at once, then snowed in again', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar()));
    await letSnow(tester, 35);
    unawaited(settings.setDrifts(false));
    await tester.pump();
    expect(driftIn(tester), isNull);
    expect(weatherIn(tester).flakes.visible, isTrue);
    unawaited(settings.setDrifts(true));
    await tester.pump();
    expect(snowIn(driftIn(tester)!), greaterThan(2500));
  });

  testWidgets('neither the bar nor the page is painted for its snow', (
    tester,
  ) async {
    final (page, inBar) = (PaintProbe(), PaintProbe());
    await tester.pumpWidget(
      app(
        CustomPaint(
          painter: page,
          child: bar(child: CustomPaint(painter: inBar)),
        ),
      ),
    );
    final before = (page.count, inBar.count);
    // While it grows, breaks, and its crumbs fall behind the bar.
    await letSnow(tester, 10);
    await swipe(tester);
    await letSnow(tester, 2);
    expect((page.count, inBar.count), before);
  });

  testWidgets('once the drift is full, only the flakes are painted', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar()));
    await letSnow(tester, 60);
    final layers = tester.renderObjectList<RenderRepaintBoundary>(
      find.descendant(
        of: find.byType(SnowLayer),
        matching: find.byType(RepaintBoundary),
      ),
    );
    for (final layer in layers) {
      layer.debugResetMetrics();
    }
    await letSnow(tester, 1);
    expect(
      [
        for (final layer in layers)
          layer.debugAsymmetricPaintCount + layer.debugSymmetricPaintCount,
      ],
      // The crumbs, the drift and, over the whole app, the flakes.
      [0, 0, 20],
    );
  });

  group('with no flakes in the air the clock sleeps, but', () {
    late SnowWeather weather;
    late SnowPictures pictures;

    setUp(() {
      weather = SnowWeather(quality: _DriftsOnly())
        ..update(
          settings,
          motionReduced: false,
          isHidden: false,
          screen: const Size(800, 600),
          pixelRatio: 1,
        );
      pictures = SnowPictures(1);
    });

    tearDown(() {
      weather.dispose();
      pictures.dispose();
    });

    Widget quiet(Widget home) => MaterialApp(
      builder: (_, child) =>
          SnowScope(weather: weather, barPictures: pictures, child: child!),
      home: Scaffold(body: home),
    );

    testWidgets('a bar that appears gets its snow', (tester) async {
      await tester.pumpWidget(quiet(const Text('no bar yet')));
      await letSnow(tester, 1);
      await tester.pumpWidget(quiet(bar()));
      await letSnow(tester, 10);
      expect(snowIn(driftIn(tester)!), greaterThan(1500));
    });

    testWidgets('a wider bar gets more', (tester) async {
      await tester.pumpWidget(quiet(bar()));
      await letSnow(tester, 60);
      final full = snowIn(driftIn(tester)!);
      await tester.pumpWidget(quiet(bar(width: 500)));
      await letSnow(tester, 30);
      expect(snowIn(driftIn(tester)!), greaterThan(full * 1.5));
    });

    testWidgets('a bar without its limit gets more', (tester) async {
      await tester.pumpWidget(quiet(bar(limit: 10)));
      await letSnow(tester, 60);
      final low = snowIn(driftIn(tester)!);
      await tester.pumpWidget(quiet(bar()));
      await letSnow(tester, 35);
      expect(
        snowIn(driftIn(tester)!),
        closeTo(low * SnowDrift.highest / 10, low * 0.05),
      );
    });

    testWidgets('snow grows on when a dialog over it closes', (tester) async {
      await tester.pumpWidget(quiet(bar()));
      await letSnow(tester, 2);
      final page = tester.element(find.byType(SnowLedge));
      unawaited(
        showDialog<void>(context: page, builder: (_) => const Dialog()),
      );
      await letSnow(tester, 10);
      final before = snowIn(driftIn(tester)!);
      Navigator.of(page).pop();
      await letSnow(tester, 10);
      expect(snowIn(driftIn(tester)!), greaterThan(before * 1.5));
    });
  });

  testWidgets('the crumbs fall behind the bar, the drift lies before it', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar()));
    final order = tester
        .widget<Stack>(
          find
              .descendant(
                of: find.byType(SnowLedge),
                matching: find.byType(Stack),
              )
              .first,
        )
        .children;
    expect(order, hasLength(3));
    expect(order[1], isA<SizedBox>());
    final [crumbs, drift] = tester
        .widgetList<SnowLayer>(
          find.descendant(
            of: find.byType(SnowLedge),
            matching: find.byType(SnowLayer),
          ),
        )
        .toList();
    expect(order.first, same(crumbs));
    expect(crumbs.painter, isA<CrumbPainter>());
    expect(drift.painter, isA<DriftPainter>());
  });
}
