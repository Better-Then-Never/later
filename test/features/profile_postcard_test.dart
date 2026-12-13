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
import 'package:later/core/assets/app_assets.dart';
import 'package:later/shared/widgets/drawn_icon.dart';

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

  testWidgets('the countries are a button (they open the Passport)', (
    tester,
  ) async {
    const alice = UserProfile(
      uid: 'alice',
      name: 'Alice',
      username: 'alice',
      stats: UserStats(countries: 16),
    );
    await tester.pumpWidget(
      testApp(
        home: const Scaffold(body: PostcardCounts(profile: alice)),
      ),
    );
    final tap = tester.widget<GestureDetector>(
      find
          .ancestor(
            of: find.text('16 countries'),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    expect(tap.onTap, isNotNull);
  });

  testWidgets('no About me: a green bubble with a pencil that opens it', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      testApp(
        home: Scaffold(body: AboutPrompt(onTap: () => taps++)),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is DrawnIcon && w.asset == AppIcons.drawnEdit,
      ),
      findsOneWidget,
    );
    expect(find.byType(StampSpeechBubble), findsOneWidget);
    await tester.tap(find.text('Add a few words about you'));
    expect(taps, 1);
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
    Future<void> pumpPage(
      WidgetTester tester, {
      int rows = 12,
      bool opens = false,
    }) async {
      tester.view
        ..physicalSize = const Size(1080, 2400)
        ..devicePixelRatio = 1080 / 411;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          home: PostcardScaffold(
            postcard: (context, open, morph) => ProfilePostcard(
              morph: morph,
              photoHeight: opens && open
                  ? ProfilePostcard.photoOpen
                  : ProfilePostcard.photoDefault,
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
            buttons: const SizedBox(
              key: ValueKey('buttons'),
              width: 40,
              height: 40,
            ),
            body: [for (var i = 0; i < rows; i++) const SizedBox(height: 120)],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Rect cover(WidgetTester tester) =>
        tester.getRect(find.byKey(const ValueKey('cover')));

    double wordsTop(WidgetTester tester) =>
        tester.getTopLeft(find.text('Collecting small moments')).dy;

    double scrolled(WidgetTester tester) => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;

    Offset buttons(WidgetTester tester) =>
        tester.getTopRight(find.byKey(const ValueKey('buttons')));

    testWidgets('at rest: the whole postcard', (tester) async {
      await pumpPage(tester);
      expect(cover(tester), const Rect.fromLTWH(16, 16, 411 - 32, 200));
      expect(find.text('@alice'), findsNothing);
      expect(wordsTop(tester), greaterThan(cover(tester).bottom));
      // Room around the buttons inside the photo's corner (owner, 3 Dec).
      expect(buttons(tester), const Offset(411 - 24, 24));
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
      expect(stamp.dy, closeTo(14 + 29, 1));
      expect(find.text('@alice'), findsOneWidget);
      // The words went up under the strip with the page.
      expect(wordsTop(tester), lessThan(PostcardMorph.stripHeight));
      expect(buttons(tester), const Offset(411 - 14, 20));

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
      final rest = wordsTop(tester);
      final gesture = await tester.startGesture(const Offset(200, 600));
      await gesture.moveBy(const Offset(0, -20));
      await gesture.moveBy(const Offset(0, -60));
      await tester.pump();
      // The words move with the page: nothing waits behind (owner, 3 Dec).
      expect(rest - wordsTop(tester), closeTo(scrolled(tester), 0.5));
      final c = cover(tester);
      expect(c.left, inExclusiveRange(0, 16));
      expect(c.height, inExclusiveRange(80, 200));
      final stamp = tester.getCenter(find.byKey(const ValueKey('stamp')));
      expect(stamp.dx, inExclusiveRange(44, 411 - 24 - 58));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('closing the big photo while scrolling still settles', (
      tester,
    ) async {
      // The photo shrinks after the page has stopped: the card's height
      // changes under it (owner, 3 Dec: left half folded).
      await pumpPage(tester, opens: true);
      final list = find.byType(CustomScrollView);
      await tester.timedDrag(
        list,
        const Offset(0, 200),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(cover(tester).height, ProfilePostcard.photoOpen, reason: 'open');
      for (final dy in [-60.0, -110.0, -160.0, -220.0]) {
        await tester.timedDrag(
          list,
          Offset(0, dy),
          const Duration(milliseconds: 400),
        );
        await tester.pumpAndSettle();
        final range =
            tester.getSize(find.byType(MorphingPostcard)).height -
            PostcardMorph.stripHeight;
        final at = scrolled(tester);
        expect(
          at <= 0.5 || (at - range).abs() <= 0.5 || at > range,
          isTrue,
          reason: 'after $dy: rests at $at of $range',
        );
        await tester.timedDrag(
          list,
          const Offset(0, 600),
          const Duration(milliseconds: 400),
        );
        await tester.pumpAndSettle();
        await tester.timedDrag(
          list,
          const Offset(0, 200),
          const Duration(seconds: 1),
        );
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a fling stopped by a finger still settles when it lifts', (
      tester,
    ) async {
      // A touch that stops the page and lifts without dragging ends no
      // scroll: it was left half folded (owner, 3 Dec).
      await pumpPage(tester);
      final range =
          tester.getSize(find.byType(MorphingPostcard)).height -
          PostcardMorph.stripHeight;
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -60),
        900,
      );
      await tester.pump(const Duration(milliseconds: 40));
      final stop = await tester.startGesture(const Offset(200, 700));
      await tester.pump(const Duration(milliseconds: 100));
      final held = scrolled(tester);
      expect(held, inExclusiveRange(0.5, range - 0.5), reason: 'stopped');
      await stop.up();
      await tester.pumpAndSettle();
      expect(scrolled(tester), anyOf(0, closeTo(range, 0.5)));
    });

    testWidgets('never settles under a finger, settles when it lets go', (
      tester,
    ) async {
      await pumpPage(tester);
      final gesture = await tester.startGesture(const Offset(200, 600));
      await gesture.moveBy(const Offset(0, -20));
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      final held = scrolled(tester);
      // A pause with the finger down: the page stays where it is.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(scrolled(tester), held);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(scrolled(tester), 0, reason: 'nearer the postcard');
    });
  });
}
