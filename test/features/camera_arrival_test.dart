import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/capsules/camera/camera_arrival.dart';

void main() {
  const origin = Rect.fromLTWH(170, 520, 60, 54);

  Future<void> open(WidgetTester tester, {bool reduced = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              CameraOpenRoute<void>(
                origin: origin,
                builder: (_) => const ColoredBox(
                  color: Color(0xFF000000),
                  child: Align(
                    alignment: Alignment(0, 0.8),
                    child: ShutterFlight(
                      child: SizedBox(
                        width: 100,
                        height: 100,
                        child: CameraArrive(order: 1, child: Text('shutter')),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
  }

  Rect clip(WidgetTester tester) {
    final box = tester.renderObject<RenderClipPath>(
      find.ancestor(
        of: find.byType(ShutterFlight),
        matching: find.byType(ClipPath),
      ),
    );
    return box.clipper!.getClip(box.size).getBounds();
  }

  testWidgets('the page grows out of the button and shrinks back into it', (
    tester,
  ) async {
    await open(tester);
    await tester.pump(const Duration(milliseconds: 1));
    // At the start: a circle no larger than the button's surroundings.
    final first = clip(tester);
    expect(first.center.dx, closeTo(origin.center.dx, 0.5));
    expect(first.center.dy, closeTo(origin.center.dy, 0.5));
    expect(first.width, lessThan(80));

    await tester.pump(const Duration(milliseconds: 190));
    expect(clip(tester).width, greaterThan(first.width));

    await tester.pumpAndSettle();
    expect(clip(tester), Offset.zero & tester.getSize(find.byType(ClipPath)));
    expect(find.text('shutter'), findsOneWidget);

    // Back: smaller again on the way out, then gone.
    Navigator.of(tester.element(find.text('shutter'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 280));
    expect(clip(tester).width, lessThan(400));
    await tester.pumpAndSettle();
    expect(find.text('shutter'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion: the page is simply there', (tester) async {
    await open(tester, reduced: true);
    await tester.pump(const Duration(milliseconds: 1));
    expect(
      find.ancestor(
        of: find.byType(ShutterFlight),
        matching: find.byType(ClipPath),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
