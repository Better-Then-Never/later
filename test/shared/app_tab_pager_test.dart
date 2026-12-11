import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/theme/app_motion.dart';
import 'package:later/shared/motion/app_tab_pager.dart';

void main() {
  Widget pager(
    int index, {
    ValueChanged<int>? onChanged,
    ValueNotifier<double>? position,
  }) => MaterialApp(
    home: Scaffold(
      body: AppTabPager(
        index: index,
        count: 3,
        position: position,
        onChanged: onChanged ?? (_) {},
        builder: (context, i) => Center(child: Text('page $i')),
      ),
    ),
  );

  double x(WidgetTester tester, int i) =>
      tester.getCenter(find.text('page $i')).dx;

  testWidgets('the next tab comes beside the shown one, with the finger', (
    tester,
  ) async {
    final position = ValueNotifier<double>(0);
    int? told;
    await tester.pumpWidget(
      pager(0, position: position, onChanged: (i) => told = i),
    );
    final width = tester.getSize(find.byType(AppTabPager)).width;
    final rest = x(tester, 0);
    expect(find.text('page 1'), findsNothing);

    final finger = await tester.startGesture(
      tester.getCenter(find.text('page 0')),
    );
    await finger.moveBy(const Offset(-40, 0));
    await tester.pump();
    await finger.moveBy(const Offset(-200, 0));
    await tester.pump();
    final moved = rest - x(tester, 0);
    // Point for point (less the slop before the swipe is known).
    expect(moved, inInclusiveRange(200.0, 240.0));
    // Side by side: exactly a width apart.
    expect(x(tester, 1) - x(tester, 0), moreOrLessEquals(width));
    expect(position.value, moreOrLessEquals(moved / width, epsilon: 0.01));
    // The page above builds again in mid-swipe: nothing jumps.
    await tester.pumpWidget(
      pager(0, position: position, onChanged: (i) => told = i),
    );
    expect(rest - x(tester, 0), moreOrLessEquals(moved));
    expect(told, isNull);

    await finger.moveBy(const Offset(-200, 0));
    await finger.up();
    await tester.pump();
    await tester.pumpWidget(
      pager(0, position: position, onChanged: (i) => told = i),
    );
    await tester.pump(AppMotion.quick);
    // Still going on to the second tab.
    expect(x(tester, 1) - x(tester, 0), moreOrLessEquals(width));
    expect(x(tester, 1), lessThan(rest + width - 440));
    await tester.pumpAndSettle();
    expect(told, 1);
    expect(x(tester, 1), moreOrLessEquals(rest));
    expect(find.text('page 0'), findsNothing);
    expect(position.value, 1);
  });

  testWidgets('a short slow swipe goes back; a flick goes on', (tester) async {
    int? told;
    await tester.pumpWidget(pager(1, onChanged: (i) => told = i));
    final rest = x(tester, 1);
    await tester.drag(find.text('page 1'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(told, isNull);
    expect(x(tester, 1), moreOrLessEquals(rest));

    await tester.fling(find.text('page 1'), const Offset(120, 0), 1500);
    await tester.pumpAndSettle();
    expect(told, 0);
    expect(x(tester, 0), moreOrLessEquals(rest));
  });

  testWidgets('a second swipe before the first has landed goes one tab '
      'further', (tester) async {
    var index = 0;
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return AppTabPager(
                index: index,
                count: 3,
                onChanged: (i) => set(() => index = i),
                builder: (context, i) => Center(child: Text('page $i')),
              );
            },
          ),
        ),
      ),
    );
    final rest = x(tester, 0);
    final at = tester.getCenter(find.byType(AppTabPager));
    await tester.flingFrom(at, const Offset(-120, 0), 1500);
    // Still sliding to the second tab.
    await tester.pump(AppMotion.quick);
    expect(index, 0);
    await tester.flingFrom(at, const Offset(-120, 0), 1500);
    await tester.pumpAndSettle();
    expect(index, 2);
    expect(x(tester, 2), moreOrLessEquals(rest));
    expect(find.text('page 1'), findsNothing);
  });

  testWidgets('past the last tab the page gives a little and comes back', (
    tester,
  ) async {
    int? told;
    await tester.pumpWidget(pager(2, onChanged: (i) => told = i));
    final rest = x(tester, 2);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('page 2')),
    );
    await finger.moveBy(const Offset(-40, 0));
    await finger.moveBy(const Offset(-300, 0));
    await tester.pump();
    expect(rest - x(tester, 2), inInclusiveRange(60.0, 110.0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(told, isNull);
    expect(x(tester, 2), moreOrLessEquals(rest));
  });

  testWidgets('a tab chosen from outside slides in from its side; the others '
      'are built while the page rests and keep their state', (tester) async {
    await tester.pumpWidget(pager(0));
    final rest = x(tester, 0);
    // Built ahead, out of sight.
    await tester.pump(AppTabPager.rest);
    await tester.pump();
    expect(find.text('page 1', skipOffstage: false), findsOneWidget);
    expect(find.text('page 1'), findsNothing);

    await tester.pumpWidget(pager(2));
    await tester.pump(AppMotion.quick);
    expect(x(tester, 2), greaterThan(rest));
    expect(x(tester, 0), lessThan(rest));
    await tester.pumpAndSettle();
    expect(x(tester, 2), moreOrLessEquals(rest));
    expect(find.text('page 0'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
