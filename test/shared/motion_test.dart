import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/theme/app_motion.dart';
import 'package:later/shared/motion/app_motion_widgets.dart';
import 'package:later/shared/widgets/app_segmented_tabs.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: Center(child: child)),
  ),
);

double _scale(WidgetTester tester) =>
    tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

void main() {
  testWidgets('AppPressable scales down while pressed and still taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        AppPressable(
          child: TextButton(onPressed: () => taps++, child: const Text('Go')),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Go')),
    );
    await tester.pump();
    expect(_scale(tester), AppMotion.pressedScale);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_scale(tester), 1);
    expect(taps, 1);
  });

  testWidgets('AppPressable adds no motion when animations are disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const AppPressable(child: Text('Go')), reduceMotion: true),
    );
    expect(find.byType(AnimatedScale), findsNothing);
  });

  testWidgets('AppEnter fades in, or shows at once when motion is reduced', (
    tester,
  ) async {
    // How far in it is: the fade (a thinning cover) and the lift share one
    // curve, read from the lift. 1 = fully in.
    double opacity() =>
        1 -
        tester
                .widget<SlideTransition>(
                  find.descendant(
                    of: find.byType(AppEnter),
                    matching: find.byType(SlideTransition),
                  ),
                )
                .position
                .value
                .dy /
            0.15;

    await tester.pumpWidget(_app(const AppEnter(child: Text('Hi'))));
    expect(opacity(), lessThan(1));
    // No opacity layer: on Impeller it draws the widget offscreen per frame.
    expect(
      find.descendant(
        of: find.byType(AppEnter),
        matching: find.byWidgetPredicate(
          (w) => w is FadeTransition || w is Opacity,
        ),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
    expect(opacity(), 1);

    await tester.pumpWidget(
      _app(const AppEnter(child: Text('Hi')), reduceMotion: true),
    );
    // A new state: the previous one was replaced by a reduced-motion tree.
    await tester.pump();
    expect(opacity(), 1);

    await tester.pumpWidget(
      _app(const AppEnter(animate: false, child: Text('Old'))),
    );
    expect(opacity(), 1);
  });

  test('AppMotion values come from the existing design', () {
    expect(AppMotion.fast, const Duration(milliseconds: 150));
    expect(AppMotion.emphasized, const Duration(milliseconds: 250));
  });

  testWidgets('the first rows of a list come in one after another, later ones '
      'simply appear', (tester) async {
    double opacity(String key) =>
        1 -
        tester
                .widget<SlideTransition>(
                  find
                      .descendant(
                        of: find.byKey(ValueKey(key)),
                        matching: find.byType(SlideTransition),
                      )
                      .first,
                )
                .position
                .value
                .dy /
            0.15;

    Widget list(int rows) => _app(
      AppStaggerScope(
        child: Column(
          children: [
            for (var i = 0; i < rows; i++)
              AppStaggerItem(
                key: ValueKey('row$i'),
                index: i,
                child: Text('row $i'),
              ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(list(3));
    await tester.pump(const Duration(milliseconds: 60));
    expect(opacity('row0'), greaterThan(0));
    expect(opacity('row2'), 0, reason: 'its turn comes 70 ms in');
    await tester.pumpAndSettle();
    expect(opacity('row2'), 1);

    // Well after the list appeared: a new row does not animate.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 700)),
    );
    await tester.pumpWidget(list(4));
    expect(opacity('row3'), 1);
  });

  group('Tabs (the same on every page with them, owner 3 Dec)', () {
    Widget tabs(int selected) => _app(
      SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSegmentedTabs(
              labels: const ['Requests', 'Suggested'],
              selected: selected,
              onChanged: (_) {},
            ),
            SizedBox(
              width: 400,
              height: 100,
              child: AppTabSwitcher(
                index: selected,
                child: Text('page $selected'),
              ),
            ),
          ],
        ),
      ),
    );

    Rect pill(WidgetTester tester) => tester.getRect(
      find.descendant(
        of: find.byType(AnimatedPositioned),
        matching: find.byType(DecoratedBox),
      ),
    );

    testWidgets('the green pill slides to the chosen tab', (tester) async {
      await tester.pumpWidget(tabs(0));
      await tester.pumpAndSettle();
      final first = pill(tester);
      final requests = tester.getCenter(find.text('Requests'));
      expect(first.contains(requests), isTrue);

      await tester.pumpWidget(tabs(1));
      await tester.pump(AppMotion.emphasized ~/ 5);
      final between = pill(tester);

      await tester.pumpAndSettle();
      final last = pill(tester);
      expect(last.contains(tester.getCenter(find.text('Suggested'))), isTrue);
      expect(between.left, inExclusiveRange(first.left, last.left));
    });

    testWidgets('the page comes from the side of the chosen tab', (
      tester,
    ) async {
      await tester.pumpWidget(tabs(0));
      await tester.pumpAndSettle();
      final rest = tester.getTopLeft(find.text('page 0')).dx;

      await tester.pumpWidget(tabs(1));
      // The change starts a frame later: the new tab is built first.
      await tester.pump();
      await tester.pump(AppMotion.emphasized ~/ 4);
      expect(tester.getTopLeft(find.text('page 1')).dx, greaterThan(rest));
      expect(tester.getTopLeft(find.text('page 0')).dx, lessThan(rest));
      await tester.pumpAndSettle();
      expect(find.text('page 0'), findsNothing);

      // Back to the left one: it comes from the left.
      await tester.pumpWidget(tabs(0));
      // The change starts a frame later: the new tab is built first.
      await tester.pump();
      await tester.pump(AppMotion.emphasized ~/ 4);
      expect(tester.getTopLeft(find.text('page 0')).dx, lessThan(rest));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('a sideways swipe switches tabs, not past the ends', (
    tester,
  ) async {
    var index = 0;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 400,
            height: 400,
            child: TabSwipe(
              index: index,
              count: 2,
              onChanged: (i) => setState(() => index = i),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.fling(find.byType(TabSwipe), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(index, 1);
    await tester.fling(find.byType(TabSwipe), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(index, 1, reason: 'no tab after the last');
    await tester.fling(find.byType(TabSwipe), const Offset(200, 0), 800);
    await tester.pumpAndSettle();
    expect(index, 0);
    // A short, slow drag is not a swipe.
    await tester.drag(find.byType(TabSwipe), const Offset(-30, 0));
    await tester.pumpAndSettle();
    expect(index, 0);
  });

  testWidgets('the pill stretches towards the next tab with the swipe', (
    tester,
  ) async {
    final swipe = ValueNotifier<double>(0);
    addTearDown(swipe.dispose);
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 400,
          child: AppSegmentedTabs(
            labels: const ['Requests', 'Suggested'],
            selected: 0,
            onChanged: (_) {},
            swipe: swipe,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Rect pill() => tester.getRect(
      find.descendant(
        of: find.byType(AnimatedPositioned),
        matching: find.byType(DecoratedBox),
      ),
    );
    final rest = pill();
    swipe.value = -0.12;
    await tester.pump();
    final pulled = pill();
    // Its front edge goes ahead, its back edge lags: it stretches.
    expect(pulled.right, greaterThan(rest.right));
    expect(pulled.width, greaterThan(rest.width));
    // Even a long swipe only reaches for the next tab, never covers it.
    swipe.value = -0.9;
    await tester.pump();
    final next = tester.getRect(find.text('Suggested'));
    expect(pill().right, lessThan(next.center.dx));
    expect(pill().left, lessThan(rest.left + 10));
    swipe.value = 0;
    await tester.pumpAndSettle();
    expect(pill(), rest);
  });

  testWidgets('a swipe that switches leaves the old tab where it was', (
    tester,
  ) async {
    final swipe = ValueNotifier<double>(0);
    addTearDown(swipe.dispose);
    Widget page(int index) => _app(
      SizedBox(
        width: 400,
        height: 300,
        child: AppTabSwitcher(
          index: index,
          lean: swipe,
          count: 2,
          child: Text('tab $index'),
        ),
      ),
    );
    await tester.pumpWidget(page(0));
    swipe.value = -0.2; // 80 dp to the left
    await tester.pump();
    final leaned = tester.getTopLeft(find.text('tab 0')).dx;
    // Let go: the tab switches; the lean is not animated back.
    swipe.value = 0;
    await tester.pumpWidget(page(1));
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      tester.getTopLeft(find.text('tab 0')).dx,
      lessThanOrEqualTo(leaned + 1),
      reason: 'the old tab goes on from where the finger left it',
    );
    await tester.pumpAndSettle();
    expect(find.text('tab 0'), findsNothing);
  });
}
