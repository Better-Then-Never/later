// The snow over the whole app: when it is there, and that the app under it
// does not notice.
import 'dart:async';
import 'dart:ui' show FrameTiming;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/painting/particle_painters.dart';
import 'package:later/features/snow/snow.dart';
import 'package:later/features/snow/widgets/snow_layer.dart';
import 'package:later/features/snow/widgets/snow_scope.dart';

import '../snow_test_kit.dart';

/// A page that remembers taps and counts how often it is built and painted.
class _Page extends StatefulWidget {
  const _Page({super.key});

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final paints = PaintProbe();
  int builds = 0;
  int taps = 0;

  @override
  Widget build(BuildContext context) {
    builds++;
    return GestureDetector(
      onTap: () => taps++,
      child: CustomPaint(painter: paints, child: const SizedBox.expand()),
    );
  }
}

void main() {
  late DateTime now;
  late SnowSettings settings;
  late GlobalKey<_PageState> page;

  setUp(() async {
    now = DateTime(2026, 12, 24);
    settings = await snowSettings(now: () => now);
    page = GlobalKey();
  });

  Widget app() => snowyApp(
    settings: settings,
    home: _Page(key: page),
  );

  FlakePainter? flakes(WidgetTester tester) => tester
      .widgetList<SnowLayer>(find.byType(SnowLayer))
      .map((layer) => layer.painter)
      .whereType<FlakePainter>()
      .singleOrNull;

  /// Whether the flakes move, or at least fade.
  Future<bool> snows(WidgetTester tester) async {
    var steps = 0;
    void count() => steps++;
    final field = weatherIn(tester).flakes..addListener(count);
    await letSnow(tester, 0.5);
    field.removeListener(count);
    return steps > 0;
  }

  Future<void> goTo(WidgetTester tester, AppLifecycleState state) async {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }

  testWidgets('it snows in winter, and touches fall through', (tester) async {
    await tester.pumpWidget(app());
    expect(await snows(tester), isTrue);
    expect(flakes(tester)!.flakes.sprites.count, greaterThan(20));
    await tester.tapAt(const Offset(300, 300));
    expect(page.currentState!.taps, 1);
  });

  testWidgets('in summer nothing runs and nothing was ever drawn', (
    tester,
  ) async {
    now = DateTime(2026, 7);
    await tester.pumpWidget(app());
    expect(await snows(tester), isFalse);
    expect(flakes(tester), isNull);
    expect(
      tester.widget<SnowScope>(find.byType(SnowScope)).barPictures,
      isNull,
    );
  });

  testWidgets('the season is asked when the app comes back', (tester) async {
    now = DateTime(2026, 11, 30, 23);
    await tester.pumpWidget(app());
    expect(await snows(tester), isFalse);
    Future<void> comeBackAt(DateTime then) async {
      await goTo(tester, AppLifecycleState.hidden);
      now = then;
      await goTo(tester, AppLifecycleState.resumed);
    }

    await comeBackAt(DateTime(2026, 12));
    expect(await snows(tester), isTrue);
    await comeBackAt(DateTime(2027, 3));
    await letSnow(tester, 0.6);
    expect(await snows(tester), isFalse);
  });

  for (final (state, visible) in [
    // The notification shade, or a phone call coming in: still on screen.
    (AppLifecycleState.inactive, true),
    (AppLifecycleState.hidden, false),
    (AppLifecycleState.paused, false),
  ]) {
    testWidgets('${visible ? 'goes on' : 'stops'} while the app is '
        '${state.name}', (tester) async {
      await tester.pumpWidget(app());
      expect(await snows(tester), isTrue);
      await goTo(tester, state);
      expect(await snows(tester), visible);
      await goTo(tester, AppLifecycleState.resumed);
      expect(await snows(tester), isTrue);
    });
  }

  testWidgets('out of sight no finger is followed', (tester) async {
    int routes() => GestureBinding.instance.pointerRouter.debugGlobalRouteCount;
    final others = routes();
    await tester.pumpWidget(
      snowyApp(
        settings: settings,
        home: const SnowLedge(radius: 20, child: SizedBox.expand()),
      ),
    );
    expect(routes(), others + 1);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.detached,
    ]) {
      await goTo(tester, state);
      expect(routes(), others, reason: state.name);
      await goTo(tester, AppLifecycleState.resumed);
      expect(routes(), others + 1);
    }
  });

  for (final (who, features) in [
    ('Android', const FakeAccessibilityFeatures(disableAnimations: true)),
    ('an iPhone', const FakeAccessibilityFeatures(reduceMotion: true)),
  ]) {
    testWidgets('no snow with motion reduced on $who', (tester) async {
      final dispatcher = tester.platformDispatcher;
      addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(app());
      expect(await snows(tester), isTrue);
      dispatcher.accessibilityFeaturesTestValue = features;
      await letSnow(tester, 0.7);
      expect(await snows(tester), isFalse);
      dispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      expect(await snows(tester), isTrue);
    });
  }

  testWidgets('switched off, the flakes fade out', (tester) async {
    await tester.pumpWidget(app());
    await letSnow(tester, 1);
    unawaited(settings.setEnabled(false));
    await letSnow(tester, 0.2);
    expect(weatherIn(tester).flakes.isGone, isFalse);
    await letSnow(tester, 0.5);
    expect(weatherIn(tester).flakes.isGone, isTrue);
    expect(await snows(tester), isFalse);
  });

  testWidgets('the app is neither built nor painted for it', (tester) async {
    await tester.pumpWidget(app());
    final state = page.currentState!;
    final (builds, paints) = (state.builds, state.paints.count);
    await letSnow(tester, 3);
    // Nor by a change of the weather.
    unawaited(settings.setAmount(SnowAmount.heavy));
    await letSnow(tester, 1);
    unawaited(settings.setEnabled(false));
    await letSnow(tester, 1);
    expect((state.builds, state.paints.count), (builds, paints));
  });

  testWidgets('the app keeps its state whatever the weather does', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    final state = page.currentState!..taps = 7;
    for (final change in <void Function()>[
      () => unawaited(settings.setEnabled(false)),
      () => unawaited(settings.setEnabled(true)),
      () => unawaited(settings.setDrifts(false)),
      () => tester.view.devicePixelRatio = 2,
      () => now = DateTime(2027, 5),
      () => unawaited(settings.setSpeed(SnowSpeed.calm)),
    ]) {
      change();
      await letSnow(tester, 0.7);
      expect(page.currentState, same(state));
    }
    expect(page.currentState!.taps, 7);
    addTearDown(tester.view.reset);
  });

  testWidgets('another screen gets pictures of its own', (tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    final before = flakes(tester)!.pictures;
    tester.view.devicePixelRatio = 2;
    await tester.pump();
    final after = flakes(tester)!.pictures;
    expect(after.pixelRatio, 2);
    expect(before.flakes.debugDisposed, isTrue);
    expect(await snows(tester), isTrue);

    // A change of the size alone needs no new ones.
    tester.view.physicalSize = const Size(1000, 1000);
    await tester.pump();
    expect(flakes(tester)!.pictures, same(after));
  });

  testWidgets('goes by the settings it is given last', (tester) async {
    await tester.pumpWidget(app());
    final before = settings;
    settings = await snowSettings(now: () => now);
    unawaited(settings.setEnabled(false));
    await tester.pumpWidget(app());
    await letSnow(tester, 0.7);
    expect(await snows(tester), isFalse);
    unawaited(settings.setEnabled(true));
    unawaited(before.setEnabled(false));
    await letSnow(tester, 0.7);
    expect(await snows(tester), isTrue);

    await tester.pumpWidget(const SizedBox());
    unawaited(before.setEnabled(true));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a debug build is not judged by its slow frames', (tester) async {
    await tester.pumpWidget(app());
    // Ten seconds of frames that take a tenth of a second each.
    tester.platformDispatcher.onReportTimings!([
      for (var i = 0; i < 1000; i++)
        FrameTiming(
          vsyncStart: i * 100000,
          buildStart: i * 100000,
          buildFinish: i * 100000 + 90000,
          rasterStart: i * 100000,
          rasterFinish: i * 100000 + 90000,
          rasterFinishWallTime: i * 100000 + 90000,
        ),
    ]);
    await letSnow(tester, 1);
    expect(weatherIn(tester).clock.stepsPerSecond, 60);
    expect(await snows(tester), isTrue);
  });

  testWidgets('leaves nothing behind', (tester) async {
    final router = GestureBinding.instance.pointerRouter;
    final routes = router.debugGlobalRouteCount;
    await tester.pumpWidget(
      snowyApp(
        settings: settings,
        home: const Center(
          child: SnowLedge(radius: 20, child: SizedBox(width: 300, height: 60)),
        ),
      ),
    );
    await letSnow(tester, 1);
    expect(router.debugGlobalRouteCount, routes + 1);
    final pictures = flakes(tester)!.pictures;
    // The framework itself fails a test that leaves a timer behind.
    await tester.pumpWidget(const SizedBox());
    expect(router.debugGlobalRouteCount, routes);
    expect(pictures.flakes.debugDisposed, isTrue);
    expect(tester.binding.transientCallbackCount, 0);
    // And hears of nothing any more.
    await goTo(tester, AppLifecycleState.inactive);
    await goTo(tester, AppLifecycleState.resumed);
    unawaited(settings.setEnabled(false));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
