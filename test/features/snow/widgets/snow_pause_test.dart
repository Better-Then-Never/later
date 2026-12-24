// Pages without snow: none falls while one is in front, and it goes on as
// soon as it is not.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/snow.dart';

import '../snow_test_kit.dart';

void main() {
  bool snows(WidgetTester tester) => weatherIn(tester).flakes.visible;

  /// Opens a page over the others.
  Future<void> open(WidgetTester tester, Widget page) async {
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => page)));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
  }

  testWidgets('no snow on the page and none left over behind it', (
    tester,
  ) async {
    await tester.pumpWidget(
      snowyApp(settings: await snowSettings(), home: const Text('home')),
    );
    await letSnow(tester, 1);
    expect(snows(tester), isTrue);

    await open(tester, const SnowPause(child: Text('camera')));
    expect(snows(tester), isFalse);
    await letSnow(tester, 0.6);
    expect(weatherIn(tester).flakes.isGone, isTrue);

    await close(tester);
    expect(snows(tester), isTrue);
    await letSnow(tester, 0.6);
    expect(weatherIn(tester).flakes.isGone, isFalse);
  });

  testWidgets('it snows on a page over that page', (tester) async {
    await tester.pumpWidget(
      snowyApp(settings: await snowSettings(), home: const Text('home')),
    );
    await open(tester, const SnowPause(child: Text('camera')));
    await open(tester, const Text('the photo is taken'));
    expect(snows(tester), isTrue);
    await close(tester);
    expect(snows(tester), isFalse);
    await close(tester);
    expect(snows(tester), isTrue);
  });

  testWidgets('without a host it is only its child', (tester) async {
    await tester.pumpWidget(
      snowyApp(settings: null, home: const SnowPause(child: Text('camera'))),
    );
    expect(find.text('camera'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
