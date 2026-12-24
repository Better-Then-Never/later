// A sweep belongs to the snow: a sideways drag that starts where it lies, or
// grows back, does not also swipe what is behind the bar. Everything else still
// reaches the page, and the snow leaves an open reply readable.
import 'dart:async';
import 'dart:math';
import 'dart:ui' show GestureSettings;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/appearance/appearance_controller.dart';
import 'package:later/app/router/app_page_route.dart';
import 'package:later/app/shell/navbar_widget.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/data/services/push_messaging_service.dart';
import 'package:later/data/services/voice_service.dart';
import 'package:later/features/friends/friends_store.dart';
import 'package:later/features/messages/chat_page.dart';
import 'package:later/features/messages/chats_store.dart';
import 'package:later/features/messages/messages_page.dart';
import 'package:later/features/messages/widgets/message_bubble.dart';
import 'package:later/features/messages/widgets/reply_bar.dart';
import 'package:later/features/settings/settings_store.dart';
import 'package:later/features/snow/engine/snow_drift.dart';
import 'package:later/features/snow/snow.dart';
import 'package:later/features/snow/widgets/snow_grip.dart';
import 'package:later/shared/motion/app_tab_pager.dart';
import 'package:later/shared/widgets/buttons/default_icon_button.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_repositories.dart';
import '../../helpers/capsule_host.dart';
import 'snow_test_kit.dart';

class _NoPush implements PushMessagingService {
  @override
  String? activeChatId;

  @override
  Future<void> clearChat(String chatId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// What a native view is told of the touches, such as the map.
class _Map extends PlatformViewController {
  /// The fingers it knows of, by where they came down.
  final fingers = <Offset>[];

  @override
  int get viewId => 0;

  @override
  Future<void> dispatchPointerEvent(PointerEvent event) async {
    if (event is PointerDownEvent) fingers.add(event.position);
  }

  @override
  Future<void> clearFocus() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  late SnowSettings settings;

  setUp(() async => settings = await snowSettings());

  void onPhone(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 2.75
      ..physicalSize = const Size(411 * 2.75, 890 * 2.75)
      // An Android phone takes 8 dp for a drag, not the 18 of Flutter.
      ..gestureSettings = const GestureSettings(physicalTouchSlop: 8 * 2.75);
    addTearDown(tester.view.reset);
  }

  Widget withNavbar(Widget page) => Scaffold(
    body: Stack(
      children: [
        page,
        Align(
          alignment: Alignment.bottomCenter,
          child: NavbarWidget(selectedIndex: 0, onItemTapped: (_) {}),
        ),
      ],
    ),
  );

  /// An app of one simple [page] and the navbar.
  Widget simpleApp(Widget page, {bool pause = false}) {
    final home = withNavbar(page);
    return ChangeNotifierProvider(
      create: (_) => ChatsStore(FakeChatRepository()),
      child: snowyApp(
        settings: settings,
        home: pause ? SnowPause(child: home) : home,
      ),
    );
  }

  /// A place in the middle of the snow on the bar, over its middle.
  Offset onSnow(WidgetTester tester) =>
      tester.getRect(barIn(tester)).topCenter - const Offset(0, 6);

  /// Right above it, where no finger touches the snow.
  Offset aboveSnow(WidgetTester tester) =>
      onSnow(tester) - const Offset(0, SnowDrift.highest + 24);

  /// Scrolls the page until a [type] is at [place]. Without it a test would
  /// pass for the wrong reason: with nothing there to swipe.
  Future<void> bringTo(WidgetTester tester, Offset place, String type) async {
    bool isThere() => find
        .byElementPredicate((element) {
          if ('${element.widget.runtimeType}' != type) return false;
          final box = element.renderObject! as RenderBox;
          return MatrixUtils.transformRect(
            box.getTransformTo(null),
            Offset.zero & box.size,
          ).deflate(3).contains(place);
        })
        .evaluate()
        .isNotEmpty;

    final list = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    for (var tries = 0; !isThere(); tries++) {
      expect(tries, lessThan(20), reason: 'no $type can be brought there');
      list.position.jumpTo(list.position.pixels + 10);
      await tester.pump();
    }
  }

  /// Swipes [by] so far: in small steps, or in a few large ones as a flick
  /// does. There the first is a drag already, for everybody at once. Then
  /// [rest] seconds pass.
  Future<void> swipe(
    WidgetTester tester,
    Offset from,
    Offset by, {
    bool flick = false,
    double rest = 1,
  }) async {
    final finger = await tester.startGesture(from);
    final steps = flick ? 4 : 60;
    for (var i = 1; i <= steps; i++) {
      await finger.moveBy(
        by / steps.toDouble(),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up(timeStamp: Duration(milliseconds: 16 * steps + 1));
    await letSnow(tester, rest);
  }

  const right = Offset(200, 0);
  const left = Offset(-200, 0);
  const ways = [
    ('to the right', right, false),
    ('to the left', left, false),
    ('in a flick to the right', right, true),
    ('in a flick to the left', left, true),
    ('in a slanted flick', Offset(200, -60), true),
  ];

  /// Flutter 3.50 reports that the chat rows hide their ripple. That is not
  /// about the snow, and CI's Flutter does not.
  void testPage(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        final report = FlutterError.onError;
        FlutterError.onError = (details) {
          if (!'${details.exception}'.contains('ListTile background color')) {
            report?.call(details);
          }
        };
        try {
          await body(tester);
        } finally {
          FlutterError.onError = report;
        }
      });

  group('the real pages:', () {
    late FakeSettingsRepository saved;
    late FakeChatRepository chats;
    late SettingsStore store;

    Future<Widget> app(Widget home, {double scale = 1}) async {
      final users = FakeUserRepository();
      final people = [
        for (var i = 0; i < 12; i++)
          UserProfile(uid: 'u$i', name: 'Friend $i', username: 'friend$i'),
      ];
      people.forEach(users.put);
      saved = FakeSettingsRepository();
      chats = FakeChatRepository();
      for (var i = 0; i < 12; i++) {
        await chats.sendText(
          from: 'u$i',
          to: 'me',
          text: 'Coffee tomorrow?',
          messageId: 'c$i',
        );
        await chats.sendText(
          from: 'u0',
          to: 'me',
          text: 'Look at this one, number $i',
          messageId: 'm$i',
        );
      }
      store = SettingsStore(saved)..attach('me');
      final prefs = PreferencesStore();
      await prefs.init();
      return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider(
            create: (_) => ChatsStore(chats)..attach('me'),
          ),
          ChangeNotifierProvider(
            create: (_) => FriendsStore(
              friends: FakeFriendsRepository(),
              users: users,
              notifications: FakeNotificationRepository(),
            )..attach('me'),
          ),
          Provider<SocialRepository>.value(value: FakeSocialRepository()),
          Provider<PushMessagingService>.value(value: _NoPush()),
          Provider(create: (_) => VoiceService()),
          Provider.value(value: prefs),
        ],
        child: capsuleHost(
          people: people,
          child: snowyApp(settings: settings, home: home, scale: scale),
        ),
      );
    }

    /// Whether any chat was pinned or muted.
    bool rowSwiped() {
      final mine = saved.docs['me'];
      return mine != null &&
          (mine.pinnedChats.isNotEmpty || mine.mutedChats.isNotEmpty);
    }

    for (final (name, by, flick) in ways) {
      testPage('a sweep $name neither pins nor mutes the chat behind', (
        tester,
      ) async {
        onPhone(tester);
        await tester.pumpWidget(await app(withNavbar(const MessagesPage())));
        await letSnow(tester, 35);
        final before = snowIn(driftIn(tester)!);
        final place = onSnow(tester);
        await bringTo(tester, place, 'Dismissible');
        await swipe(tester, place, by, flick: flick, rest: 0);
        expect(snowIn(driftIn(tester)!), lessThan(before - 300));

        // Nor do more of them where the first left it bare: at once, and after
        // a second.
        await swipe(tester, place, by, flick: flick);
        await swipe(tester, place, by, flick: flick);
        expect(rowSwiped(), isFalse);

        final above = aboveSnow(tester);
        await bringTo(tester, above, 'Dismissible');
        await swipe(tester, above, by, flick: flick);
        expect(rowSwiped(), isTrue);
      });
    }

    testPage('beside the snow a row is swiped as ever', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(await app(withNavbar(const MessagesPage())));
      await letSnow(tester, 35);
      final before = snowIn(driftIn(tester)!);
      final place = aboveSnow(tester);
      await bringTo(tester, place, 'Dismissible');
      await swipe(tester, place, right);
      expect(rowSwiped(), isTrue);
      expect(snowIn(driftIn(tester)!), greaterThan(before - 1));
    });

    testPage('it holds with a larger interface', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(
        await app(withNavbar(const MessagesPage()), scale: UiSize.large.scale),
      );
      await letSnow(tester, 35);
      final place = onSnow(tester);
      await bringTo(tester, place, 'Dismissible');
      await swipe(tester, place, right);
      await swipe(tester, place, right);
      expect(rowSwiped(), isFalse);
      final above = aboveSnow(tester);
      await bringTo(tester, above, 'Dismissible');
      await swipe(tester, above, right);
      expect(rowSwiped(), isTrue);
    });

    for (final flick in [false, true]) {
      testPage('a sweep over the text field starts no reply'
          '${flick ? ', nor does a flick' : ''}', (tester) async {
        onPhone(tester);
        await tester.pumpWidget(await app(const ChatPage(friendUid: 'u0')));
        await letSnow(tester, 35);
        // The page ends a little above the field, so only the top of the snow
        // lies over it.
        final place = onSnow(tester) - const Offset(80, 4);
        await bringTo(tester, place, '_SwipeToReply');
        await swipe(tester, place, right, flick: flick);
        await swipe(tester, place, right, flick: flick);
        expect(find.byType(ReplyBar), findsNothing);
        final above = aboveSnow(tester);
        await bringTo(tester, above, '_SwipeToReply');
        await swipe(tester, above, right, flick: flick);
        expect(find.byType(ReplyBar), findsOneWidget);
      });
    }

    for (final size in [UiSize.standard, UiSize.large]) {
      testPage('a back swipe starts in the snow at the edge, a sweep beside '
          'it, at size ${size.name}', (tester) async {
        onPhone(tester);
        await tester.pumpWidget(await app(const Scaffold(), scale: size.scale));
        final pages = tester.state<NavigatorState>(find.byType(Navigator));
        unawaited(pages.push(appRoute(const ChatPage(friendUid: 'u0'))));
        await letSnow(tester, 35);

        // On the snow of the button beside the field, in the strip where a
        // back swipe starts and right after it.
        final button = tester.getRect(find.byType(SnowLedge).first);
        final edge = AppPageRoute.backSwipeEdge * size.scale;
        final snow = snowIn(
          driftsIn(tester, find.byType(SnowLedge).first).single,
        );
        for (final (x, leaves) in [(edge + 6, false), (edge - 2, true)]) {
          // Low in the snow, right over the round edge.
          final radius = button.width / 2;
          final across = x - button.center.dx;
          final up = sqrt(radius * radius - across * across);
          final place = Offset(x, button.center.dy - up - 3);
          expect(weatherIn(tester).claims(place), isTrue, reason: 'snow at $x');
          await swipe(tester, place, const Offset(330, 0));
          expect(find.byType(ReplyBar), findsNothing);
          expect(
            find.byType(ChatPage),
            leaves ? findsNothing : findsOneWidget,
            reason: 'from $x',
          );
          if (leaves) break;
          expect(
            snowIn(driftsIn(tester, find.byType(SnowLedge).first).single),
            lessThan(snow * 0.6),
          );
          await letSnow(tester, 35);
        }
      });
    }

    testPage('an open reply is not snowed in, and the field stays as it is', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(await app(const ChatPage(friendUid: 'u0')));
      await letSnow(tester, 35);
      await tester.enterText(find.byType(TextField), 'On my way');
      await tester.pump();

      final drift = driftIn(tester)!;
      final field = tester.state<EditableTextState>(find.byType(EditableText));
      final place = tester.getRect(barIn(tester));
      double top() => drift.heights.reduce(max);
      // The bar stands over the buttons beside the field too.
      Iterable<double> tops() => [
        for (final bar in find.byType(SnowLedge).evaluate())
          for (final drift in driftsIn(tester, find.byWidget(bar.widget)))
            drift.heights.reduce(max),
      ];
      void expectSameField() {
        expect(driftIn(tester), same(drift));
        expect(tester.state(find.byType(EditableText)), same(field));
        expect(field.textEditingValue.text, 'On my way');
        expect(field.widget.focusNode.hasFocus, isTrue);
        expect(tester.getRect(barIn(tester)), place);
      }

      final usual = top();
      expect(usual, greaterThan(SnowDrift.highest * 0.9));
      await tester.drag(find.byType(MessageBubble).first, right);
      await letSnow(tester, 0.4);
      expect(find.byType(ReplyBar), findsOneWidget);
      expectSameField();
      for (var i = 0; i < 40; i++) {
        // Where its text ends if that is enlarged.
        expect(top(), inInclusiveRange(10, 13));
        expect(tops(), hasLength(3));
        expect(tops(), everyElement(inInclusiveRange(7, 13)));
        await letSnow(tester, 1);
      }

      await tester.tap(
        find.descendant(
          of: find.byType(ReplyBar),
          matching: find.byType(DefaultIconButton),
        ),
      );
      await letSnow(tester, 35);
      expect(find.byType(ReplyBar), findsNothing);
      expectSameField();
      expect(top(), closeTo(usual, 0.2));
    });
  });

  for (final (name, by, flick) in ways) {
    testWidgets('a sweep $name leaves the tab as it is', (tester) async {
      onPhone(tester);
      final told = <int>[];
      await tester.pumpWidget(
        simpleApp(
          AppTabPager(
            index: 1,
            count: 3,
            onChanged: told.add,
            builder: (_, i) => const SizedBox.expand(),
          ),
        ),
      );
      await letSnow(tester, 35);
      // More than half the page, or it would swing back.
      final place = onSnow(tester) - Offset(by.dx / 2, 0);
      await swipe(tester, place, by * 1.2, flick: flick);
      await swipe(tester, place, by * 1.2, flick: flick);
      expect(told, isEmpty);
      final above = aboveSnow(tester) - Offset(by.dx / 2, 0);
      await swipe(tester, above, by * 1.2, flick: flick);
      expect(told, [by.dx < 0 ? 2 : 0]);
    });
  }

  group('what is no sweep reaches the page:', () {
    late List<String> got;
    late ScrollController list;

    setUp(() {
      got = [];
      list = ScrollController();
    });
    tearDown(() => list.dispose());

    Widget app({bool pause = false}) => simpleApp(
      ListView.builder(
        controller: list,
        itemExtent: 50,
        itemBuilder: (_, i) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => got.add('tap'),
          onLongPress: () => got.add('long press'),
          onHorizontalDragStart: (_) => got.add('swipe'),
        ),
      ),
      pause: pause,
    );

    bool isHit(WidgetTester tester) => tester
        .hitTestOnBinding(onSnow(tester))
        .path
        .any((entry) => entry.target is RenderSnowGrip);

    testWidgets('a tap, a long press, a drag up and one down', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      await letSnow(tester, 35);
      // Each at a place of its own: a touch takes the snow away.
      final middle = onSnow(tester);
      await tester.tapAt(middle);
      expect(got, ['tap']);
      await tester.longPressAt(middle - const Offset(60, 0));
      expect(got, ['tap', 'long press']);
      await swipe(tester, middle + const Offset(60, 0), const Offset(10, -200));
      final up = list.offset;
      expect(up, greaterThan(150));
      await swipe(
        tester,
        middle + const Offset(120, 0),
        const Offset(10, 60),
        flick: true,
      );
      expect(list.offset, lessThan(up - 20));
      expect(got, ['tap', 'long press']);
    });

    group('on a map', () {
      late _Map map;

      /// The place on the snow, once enough of it lies there.
      Future<Offset> pump(WidgetTester tester) async {
        onPhone(tester);
        map = _Map();
        await tester.pumpWidget(
          simpleApp(
            PlatformViewSurface(
              controller: map,
              hitTestBehavior: PlatformViewHitTestBehavior.opaque,
              gestureRecognizers: const {},
            ),
          ),
        );
        await letSnow(tester, 35);
        return onSnow(tester);
      }

      testWidgets('a drag up at once, a tap in the end, a sweep never', (
        tester,
      ) async {
        final place = await pump(tester);
        final up = await tester.startGesture(place - const Offset(60, 0));
        await up.moveBy(const Offset(3, -7));
        expect(map.fingers, isEmpty);
        await up.moveBy(const Offset(1, -5));
        expect(map.fingers, hasLength(1));
        await up.up();

        await tester.tapAt(place + const Offset(60, 0));
        expect(map.fingers, hasLength(2));

        await swipe(tester, place, right);
        expect(map.fingers, hasLength(2));
      });

      for (final snowFirst in [true, false]) {
        testWidgets('a pinch, the finger on the snow '
            '${snowFirst ? 'first' : 'last'}', (tester) async {
          final onSnow = await pump(tester);
          final beside = onSnow - const Offset(40, 200);
          final places = [onSnow, beside];
          final fingers = [
            for (final place in snowFirst ? places : places.reversed)
              await tester.startGesture(place),
          ];
          await tester.pump();
          // Even while both rest.
          expect(map.fingers, unorderedEquals(places));
          for (final finger in fingers) {
            await finger.up();
          }

          // And the next finger alone sweeps again.
          await swipe(tester, onSnow + const Offset(60, 0), right);
          expect(map.fingers, hasLength(2));
        });
      }

      testWidgets('two fingers on the snow once one goes up', (tester) async {
        final place = await pump(tester);
        final one = await tester.startGesture(place - const Offset(60, 0));
        final other = await tester.startGesture(place + const Offset(60, 0));
        await tester.pump();
        expect(map.fingers, isEmpty);
        await one.moveBy(const Offset(0, -12));
        expect(map.fingers, hasLength(2));
        await one.up();
        await other.up();
      });
    });

    testWidgets('but not a sweep with two fingers', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      await letSnow(tester, 35);
      final place = onSnow(tester);
      final one = await tester.startGesture(place - const Offset(60, 0));
      final other = await tester.startGesture(place + const Offset(60, 0));
      for (var i = 0; i < 10; i++) {
        await one.moveBy(const Offset(-6, 0));
        await other.moveBy(const Offset(9, 0));
        await tester.pump();
      }
      await one.up();
      await other.up();
      expect(got, isEmpty);
    });

    testWidgets('a swipe that only passes through the snow', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      await letSnow(tester, 35);
      final before = snowIn(driftIn(tester)!);
      // Where the last message of a chat ends.
      final edge = tester.getRect(barIn(tester)).topCenter;
      await swipe(tester, edge - const Offset(80, 24), const Offset(160, 20));
      expect(got, ['swipe']);
      expect(snowIn(driftIn(tester)!), lessThan(before - 300));
    });

    testWidgets('a tap where the snow was swept away', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      await letSnow(tester, 35);
      final place = onSnow(tester);
      await swipe(tester, place, right, rest: 0);
      await tester.tapAt(place);
      expect(got, ['tap']);
    });

    testWidgets('on a sheet over the page', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      await letSnow(tester, 35);
      final place = onSnow(tester);
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(ListView)),
          builder: (_) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => got.add('sheet'),
          ),
        ),
      );
      await letSnow(tester, 1);
      await swipe(tester, place, right);
      expect(got, ['sheet']);
    });

    testWidgets('and without snow on the bars nothing is in the way', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      expect(isHit(tester), isTrue);

      Future<void> without(String what, Future<void> Function(bool) set) async {
        await set(true);
        await letSnow(tester, 1);
        expect(isHit(tester), isFalse, reason: what);
        await set(false);
        await letSnow(tester, 1);
        expect(isHit(tester), isTrue, reason: 'no longer: $what');
      }

      await without('switched off', (isOff) async {
        unawaited(settings.setEnabled(!isOff));
      });
      await without('no snow on the bars', (isOff) async {
        unawaited(settings.setDrifts(!isOff));
      });
      await without('paused', (isOff) => tester.pumpWidget(app(pause: isOff)));
      await without('in the background', (isOff) async {
        tester.binding.handleAppLifecycleStateChanged(
          isOff ? AppLifecycleState.hidden : AppLifecycleState.resumed,
        );
      });
    });

    testWidgets('and in summer nothing is either', (tester) async {
      settings = await snowSettings(now: () => DateTime(2026, 7));
      await tester.pumpWidget(app());
      await letSnow(tester, 1);
      expect(isHit(tester), isFalse);
    });

    testWidgets('a screen reader finds nothing to swipe', (tester) async {
      onPhone(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(simpleApp(const SizedBox()));
      await letSnow(tester, 35);
      expect(isHit(tester), isTrue);
      expect(find.semantics.byLabel('Messages'), findsOne);
      expect(find.semantics.byAction(SemanticsAction.scrollLeft), findsNothing);
      expect(
        find.semantics.byAction(SemanticsAction.scrollRight),
        findsNothing,
      );
      semantics.dispose();
    });

    testWidgets('a touch when the snow makes a mistake', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      weatherIn(tester).addBank((_) => throw StateError('no such bar'));
      final reported = <Object>[];
      final report = FlutterError.onError;
      FlutterError.onError = (details) => reported.add(details.exception);
      await tester.tapAt(const Offset(200, 200));
      FlutterError.onError = report;
      expect(got, ['tap']);
      expect(reported, isNotEmpty);
      expect(reported, everyElement(isStateError));
    });

    testWidgets('the app may go in the middle of a sweep', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app());
      await letSnow(tester, 35);
      final finger = await tester.startGesture(onSnow(tester));
      await finger.moveBy(const Offset(30, 0));
      await tester.pumpWidget(const SizedBox());
      await finger.moveBy(const Offset(30, 0));
      await finger.up();
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
