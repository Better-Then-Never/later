import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/features/profile/postcard/own_postcard.dart';
import 'package:later/features/profile/postcard/postcard_morph.dart';
import 'package:later/features/profile/postcard/postcard_scaffold.dart';
import 'package:later/features/profile/postcard/postcard_scroll.dart';
import 'package:later/features/profile/postcard/profile_postcard.dart';
import 'package:later/shared/widgets/user/profile_stamp.dart';

import '../helpers/test_app.dart';

ScrollMetrics _metrics(double pixels) => FixedScrollMetrics(
  minScrollExtent: 0,
  maxScrollExtent: 2000,
  pixels: pixels,
  viewportDimension: 800,
  axisDirection: AxisDirection.down,
  devicePixelRatio: 1,
);

void main() {
  late BuildContext ctx;
  setUp(() {});

  testWidgets('a pull at the top opens the postcard; scrolling closes it', (
    tester,
  ) async {
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
    );
    final s = PostcardScroll();
    final drag = DragUpdateDetails(globalPosition: Offset.zero);
    for (var i = 0; i < 3; i++) {
      s.onScroll(
        OverscrollNotification(
          metrics: _metrics(0),
          context: ctx,
          overscroll: -20,
          dragDetails: drag,
        ),
      );
    }
    expect(s.open, isFalse, reason: '60 of 64 pulled');
    s.onScroll(
      OverscrollNotification(
        metrics: _metrics(0),
        context: ctx,
        overscroll: -10,
        dragDetails: drag,
      ),
    );
    expect(s.open, isTrue);
    // Stays open while resting at the top.
    s.onScroll(ScrollEndNotification(metrics: _metrics(0), context: ctx));
    expect(s.open, isTrue);
    s.onScroll(ScrollUpdateNotification(metrics: _metrics(40), context: ctx));
    expect(s.open, isFalse);
  });

  testWidgets('iOS bounce: pulled past the top opens it too', (tester) async {
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
    );
    final s = PostcardScroll();
    s.onScroll(
      ScrollUpdateNotification(
        metrics: _metrics(-80),
        context: ctx,
        dragDetails: DragUpdateDetails(globalPosition: Offset.zero),
      ),
    );
    expect(s.open, isTrue);
  });

  testWidgets('the postcard: photo height, stamp, words and numbers', (
    tester,
  ) async {
    Widget card(double photo) => testApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProfilePostcard(
            photoHeight: photo,
            cover: const ColoredBox(
              key: ValueKey('cover'),
              color: Color(0xFF336699),
            ),
            stamp: const ProfileStamp(
              style: ProfileStampStyle(shape: StampShape.round),
              size: ProfilePostcard.stampSize,
              initial: 'A',
            ),
            name: const Text('Alice Walker'),
            subtitle: const Text('@alice  ·  Warszawa'),
            about: const StampSpeechBubble(child: Text('Collecting moments')),
            counts: const Text('30 followers'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(card(ProfilePostcard.photoDefault));
    expect(find.text('Alice Walker'), findsOneWidget);
    expect(find.text('Collecting moments'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('cover'))).height,
      ProfilePostcard.photoDefault,
    );
    await tester.pumpWidget(card(ProfilePostcard.photoOpen));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(const ValueKey('cover'))).height,
      ProfilePostcard.photoOpen,
    );
  });

  testWidgets('the counts wrap in Russian instead of ending in an ellipsis', (
    tester,
  ) async {
    const alice = UserProfile(
      uid: 'alice',
      name: 'Alice',
      username: 'alice',
      followerCount: 30,
      followingCount: 20,
      stats: UserStats(countries: 16),
    );
    await tester.pumpWidget(
      testApp(
        locale: const Locale('ru'),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 300, child: PostcardCounts(profile: alice)),
          ),
        ),
      ),
    );
    expect(find.text('30 подписчиков'), findsOneWidget);
    expect(find.text('20 подписок'), findsOneWidget);
    expect(find.text('16 стран'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('30 подписчиков')).dy,
      lessThan(tester.getTopLeft(find.text('16 стран')).dy),
    );
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.overflow, isNot(TextOverflow.ellipsis));
    }
  });

  group('The postcard turns into the strip (version 1, shared morph)', () {
    Future<void> pumpPage(WidgetTester tester, {int rows = 12}) async {
      tester.view
        ..physicalSize = const Size(1080, 2400)
        ..devicePixelRatio = 1080 / 411;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          home: PostcardScaffold(
            postcard: (context, open, morph) => ProfilePostcard(
              morph: morph,
              photoHeight: ProfilePostcard.photoDefault,
              stampTilt: 4,
              stripName: 'Alice Walker',
              stripUsername: 'alice',
              cover: const ColoredBox(
                key: ValueKey('cover'),
                color: Color(0xFF336699),
              ),
              stamp: const ProfileStamp(
                key: ValueKey('stamp'),
                style: ProfileStampStyle(),
                size: ProfilePostcard.stampSize,
                initial: 'A',
              ),
              name: const Text('Alice Walker'),
              subtitle: const Text('@alice  ·  Warszawa'),
              about: const Text('Collecting small moments'),
              counts: const Text('30 followers'),
            ),
            buttons: const SizedBox(),
            body: [for (var i = 0; i < rows; i++) const SizedBox(height: 120)],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Rect cover(WidgetTester tester) =>
        tester.getRect(find.byKey(const ValueKey('cover')));

    double wordsOpacity(WidgetTester tester) => tester
        .widgetList<Opacity>(
          find.ancestor(
            of: find.text('Collecting small moments'),
            matching: find.byType(Opacity),
          ),
        )
        .first
        .opacity;

    testWidgets('at rest: the whole postcard', (tester) async {
      await pumpPage(tester);
      expect(cover(tester), const Rect.fromLTWH(16, 16, 411 - 32, 200));
      expect(find.text('@alice'), findsNothing);
      expect(wordsOpacity(tester), 1);
      final header = tester.getSize(find.byType(MorphingPostcard)).height;
      expect(header, greaterThan(300), reason: 'the measured card');
    });

    testWidgets('scrolled: the strip, the stamp in its corner', (tester) async {
      await pumpPage(tester);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(cover(tester), const Rect.fromLTWH(0, 0, 411, 80));
      expect(
        tester.getSize(find.byType(MorphingPostcard)).height,
        PostcardMorph.stripHeight,
      );
      final stamp = tester.getCenter(find.byKey(const ValueKey('stamp')));
      expect(stamp.dx, closeTo(16 + PostcardMorph.stripStamp / 2, 1));
      expect(stamp.dy, closeTo(10 + 29, 1));
      expect(find.text('@alice'), findsOneWidget);
      expect(wordsOpacity(tester), 0);

      // A tap on the strip goes back to the top.
      await tester.tapAt(const Offset(200, 70));
      await tester.pumpAndSettle();
      expect(cover(tester).top, 16);
    });

    testWidgets('let go half way, it settles on the nearer end', (
      tester,
    ) async {
      await pumpPage(tester);
      final range =
          tester.getSize(find.byType(MorphingPostcard)).height -
          PostcardMorph.stripHeight;
      final list = find.byType(CustomScrollView);

      await tester.timedDrag(
        list,
        Offset(0, -range * 0.3),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(cover(tester).top, 16, reason: 'back to the postcard');

      await tester.timedDrag(
        list,
        Offset(0, -range * 0.7),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(cover(tester).height, PostcardMorph.stripHeight, reason: 'on');
    });

    testWidgets('a short page still folds all the way, and comes to rest', (
      tester,
    ) async {
      // A friend with little on their page: the page alone is too short to
      // scroll the postcard away. Settling towards an end it could not
      // reach used to run again every frame (the friend page "crash").
      await pumpPage(tester, rows: 1);
      final range =
          tester.getSize(find.byType(MorphingPostcard)).height -
          PostcardMorph.stripHeight;
      await tester.timedDrag(
        find.byType(CustomScrollView),
        Offset(0, -range * 0.8),
        const Duration(seconds: 1),
      );
      // Times out if it never rests.
      await tester.pumpAndSettle();
      expect(cover(tester).height, PostcardMorph.stripHeight);
      expect(find.text('@alice'), findsOneWidget);
    });

    testWidgets('half way: the parts are between their places', (tester) async {
      await pumpPage(tester);
      final gesture = await tester.startGesture(const Offset(200, 600));
      await gesture.moveBy(const Offset(0, -20));
      await gesture.moveBy(const Offset(0, -120));
      await tester.pump();
      final c = cover(tester);
      expect(c.left, inExclusiveRange(0, 16));
      expect(c.height, inExclusiveRange(80, 200));
      final stamp = tester.getCenter(find.byKey(const ValueKey('stamp')));
      expect(stamp.dx, inExclusiveRange(44, 411 - 24 - 58));
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
