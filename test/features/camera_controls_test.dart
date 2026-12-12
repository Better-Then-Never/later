import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/capsules/camera/camera_controls.dart';
import 'package:later/features/capsules/camera/camera_lenses.dart';
import 'package:later/features/capsules/creation/creation_draft.dart';

import '../helpers/test_app.dart';

void main() {
  group('which camera is the wide one', () {
    // A Galaxy S20 FE as it reports itself: main, front, wide, front.
    const lenses = [
      CameraLens(
        id: '0',
        facing: 'back',
        focal: 5.4,
        sensorWidth: 7.2576,
        sensorHeight: 5.4432,
      ),
      CameraLens(
        id: '1',
        facing: 'front',
        focal: 3.72,
        sensorWidth: 5.2224,
        sensorHeight: 3.9168,
      ),
      CameraLens(
        id: '2',
        facing: 'back',
        focal: 1.74,
        sensorWidth: 4.48,
        sensorHeight: 3.36,
      ),
      CameraLens(
        id: '3',
        facing: 'front',
        focal: 3.72,
        sensorWidth: 5.2224,
        sensorHeight: 3.9168,
      ),
    ];

    test('the back camera has a wide one at .5', () {
      expect(CameraLenses.pickWide('0', lenses), ('2', 0.5));
    });

    test('the front camera has none: its twin sees the same', () {
      expect(CameraLenses.pickWide('1', lenses), isNull);
    });

    test('an unknown camera, or a phone with one lens: none', () {
      expect(CameraLenses.pickWide('9', lenses), isNull);
      expect(CameraLenses.pickWide('0', [lenses.first]), isNull);
    });
  });

  group('zoom in numbers', () {
    test('the steps: the wide lens when there is one, then 1, 2 and 5', () {
      expect(CameraZoom.stops(1, 8), [1.0, 2.0, 5.0]);
      expect(CameraZoom.stops(0.6, 10), [0.6, 1.0, 2.0, 5.0]);
      expect(CameraZoom.stops(1, 4), [1.0, 2.0]);
    });

    test('a drag to the left zooms in, evenly per doubling, within limits', () {
      expect(CameraZoom.dragged(1, -CameraZoom.doubling, 1, 8), 2);
      expect(CameraZoom.dragged(2, -CameraZoom.doubling, 1, 8), 4);
      expect(CameraZoom.dragged(2, CameraZoom.doubling, 1, 8), 1);
      expect(CameraZoom.dragged(1, 500, 1, 8), 1);
      expect(CameraZoom.dragged(1, -5000, 1, 8), 8);
    });

    test('how a zoom is written', () {
      expect(CameraZoom.label(0.5), '.5');
      expect(CameraZoom.label(1), '1');
      expect(CameraZoom.label(2.44), '2.4');
      expect(CameraZoom.label(5), '5');
    });
  });

  testWidgets('the zoom: a tap jumps, a drag opens the ruler and folds back', (
    tester,
  ) async {
    final zoom = ValueNotifier<double>(1);
    final pinching = ValueNotifier<bool>(false);
    addTearDown(zoom.dispose);
    addTearDown(pinching.dispose);
    double? jumped;
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: Center(
            child: CameraZoomControl(
              zoom: zoom,
              pinching: pinching,
              min: 1,
              max: 8,
              semanticLabel: (z) => 'Zoom $z',
              onZoom: (z) => zoom.value = z,
              onJump: (z) => jumped = z,
            ),
          ),
        ),
      ),
    );
    expect(find.text('1×'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.text('2'));
    expect(jumped, 2);

    // Dragged to the left by one doubling: 2×, shown large on the ruler.
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CameraZoomControl)),
    );
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.moveBy(const Offset(-CameraZoom.doubling, 0));
    await tester.pumpAndSettle();
    expect(zoom.value, greaterThan(1.9));
    expect(find.text('${CameraZoom.label(zoom.value)}×'), findsOneWidget);
    expect(find.text('5'), findsNothing, reason: 'the ruler, not the steps');
    await gesture.up();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget, reason: 'folded back');

    // A pinch on the picture opens it too.
    pinching.value = true;
    await tester.pumpAndSettle();
    expect(find.text('5'), findsNothing);
  });

  testWidgets('the unfinished capsule: its photo by the shutter, its card', (
    tester,
  ) async {
    final draft = CreationDraft(
      imagePath: '${Directory.systemTemp.path}/none.jpg',
      title: 'Night swim',
      openAt: DateTime(2027, 10, 20),
      savedAt: DateTime(2026, 12, 12, 10),
    );
    var opened = 0, continued = 0, deleted = 0;
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: Column(
            children: [
              CameraDraftThumb(draft: draft, onTap: () => opened++),
              CameraDraftCard(
                draft: draft,
                now: DateTime(2026, 12, 12, 12),
                onContinue: () => continued++,
                onDelete: () => deleted++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(CameraDraftThumb));
    expect(opened, 1);
    expect(find.text('Unfinished'), findsOneWidget);
    expect(find.text('Night swim'), findsOneWidget);
    expect(find.textContaining('2h ago'), findsOneWidget);
    expect(find.textContaining('opens 20 Oct 2027'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.tap(find.text('Delete'));
    expect((continued, deleted), (1, 1));
  });

  testWidgets('a draft without a title is the unfinished capsule', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: CameraDraftCard(
            draft: CreationDraft(
              imagePath: '${Directory.systemTemp.path}/none.jpg',
            ),
            now: DateTime(2026, 12, 12),
            onContinue: () {},
            onDelete: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Unfinished capsule'), findsOneWidget);
  });
}
