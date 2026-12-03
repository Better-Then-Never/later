// The loading states (Figma "7 · Loading states").
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/shared/loading/later_loading.dart';
import 'package:later/shared/widgets/pill_v2.dart';

import '../helpers/test_app.dart';

double _opacity(WidgetTester tester, Finder of) => tester
    .widget<AnimatedOpacity>(
      find.ancestor(of: of, matching: find.byType(AnimatedOpacity)).first,
    )
    .opacity;

/// An image that never loads, or fails at once.
class _Never extends ImageProvider<_Never> {
  const _Never({this.fail = false});

  final bool fail;

  @override
  Future<_Never> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Never key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(
        fail
            ? Future.error(StateError('no photo'))
            : Completer<ImageInfo>().future,
      );
}

void main() {
  testWidgets('under 300 ms nothing shows, then the loader', (tester) async {
    await tester.pumpWidget(testApp(home: const LaterLoader()));
    final gif = find.byType(Image);
    expect(_opacity(tester, gif), 0);
    await tester.pump(const Duration(milliseconds: 320));
    expect(_opacity(tester, gif), 1);
  });

  testWidgets('after 8 s the page loader says it is slow, with Try again', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      testApp(home: LaterPageLoader(onRetry: () => retries++)),
    );
    final line = find.text('Still loading. The connection looks slow.');
    expect(_opacity(tester, line), 0);
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 400));
    expect(_opacity(tester, line), 1);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  testWidgets('a busy pill keeps its width and shows the dots', (tester) async {
    Widget pill(bool busy) => testApp(
      home: Center(
        child: PillV2(label: 'Save changes', busy: busy, onTap: () {}),
      ),
    );
    await tester.pumpWidget(pill(false));
    final width = tester.getSize(find.byType(PillV2)).width;
    await tester.pumpWidget(pill(true));
    expect(find.byType(LoaderDots), findsOneWidget);
    expect(tester.getSize(find.byType(PillV2)).width, width);
  });

  testWidgets('a photo that fails offers Tap to retry', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: const SizedBox(
          width: 200,
          height: 200,
          child: LaterPhoto(image: _Never(fail: true)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Tap to retry'), findsOneWidget);
  });

  testWidgets('a photo loading shows its place, not a spinner', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: const SizedBox(
          width: 200,
          height: 200,
          child: LaterPhoto(image: _Never()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PhotoWaiting), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('pull to refresh: the list comes down, a check, then back up', (
    tester,
  ) async {
    final done = Completer<void>();
    var refreshes = 0;
    await tester.pumpWidget(
      testApp(
        home: LaterRefresh(
          onRefresh: () {
            refreshes++;
            return done.future;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [SizedBox(height: 80, child: Text('first'))],
          ),
        ),
      ),
    );
    final rest = tester.getTopLeft(find.text('first')).dy;
    final gesture = await tester.startGesture(const Offset(200, 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
    }
    // The list itself came down with the pull.
    expect(tester.getTopLeft(find.text('first')).dy, greaterThan(rest + 40));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(refreshes, 1);
    expect(
      tester.getTopLeft(find.text('first')).dy,
      closeTo(rest + LaterRefresh.rest, 1),
      reason: 'resting below the loader while it loads',
    );

    // The load is done at once: the list stays at its gap (no jump), the
    // check comes once the clock has shown for a moment.
    done.complete();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      tester.getTopLeft(find.text('first')).dy,
      closeTo(rest + LaterRefresh.rest, 1),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.getTopLeft(find.text('first')).dy, rest);
  });
}
