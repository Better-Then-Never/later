// The navbar and the chat's text field under real snow: they look, sit, tap,
// scroll and type exactly as without it.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/shell/navbar_widget.dart';
import 'package:later/features/messages/chats_store.dart';
import 'package:later/features/messages/widgets/message_input.dart';
import 'package:later/features/snow/engine/snow_tilt.dart';
import 'package:later/features/snow/engine/snow_weather.dart';
import 'package:later/features/snow/painting/snow_pictures.dart';
import 'package:later/features/snow/snow.dart';
import 'package:later/features/snow/widgets/snow_grip.dart';
import 'package:later/features/snow/widgets/snow_layer.dart';
import 'package:later/features/snow/widgets/snow_scope.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../fakes/fake_repositories.dart';
import 'snow_test_kit.dart';

void main() {
  late SnowSettings settings;
  late List<int> tabs;
  late ScrollController list;

  setUp(() async {
    settings = await snowSettings();
    tabs = [];
    list = ScrollController();
  });

  tearDown(() => list.dispose());

  void onPhone(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 2.75
      ..physicalSize = const Size(411 * 2.75, 890 * 2.75);
    addTearDown(tester.view.reset);
  }

  /// [bar] at the bottom of a page, over a list.
  Widget app(Widget bar, {bool snow = true, double scale = 1}) =>
      ChangeNotifierProvider(
        create: (_) => ChatsStore(FakeChatRepository()),
        child: snowyApp(
          settings: snow ? settings : null,
          scale: scale,
          home: Scaffold(
            body: Stack(
              children: [
                ListView.builder(
                  controller: list,
                  itemCount: 100,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 50, child: Text('row $i')),
                ),
                Align(alignment: Alignment.bottomCenter, child: bar),
              ],
            ),
          ),
        ),
      );

  Widget navbar() => NavbarWidget(selectedIndex: 0, onItemTapped: tabs.add);

  final bars = <(String, Type, Widget Function())>[
    ('the navbar', NavbarWidget, navbar),
    (
      'the text field',
      MessageInput,
      () => MessageInput(
        onSend: (_) {},
        onCapsuleTap: () {},
        onPhotoTap: () {},
        onStickerTap: () {},
        onVoiceTap: () {},
      ),
    ),
  ];

  /// Whether [widget] is there for the snow alone.
  bool isOfTheSnow(Widget widget) =>
      widget is SnowLayer ||
      (widget is Stack && widget.children.any((child) => child is SnowLayer));

  /// Every box in [bar] and where it is on the screen, except for the snow's.
  List<String> places(WidgetTester tester, Type bar) {
    final places = <String>[];
    void visit(Element element) {
      if (element.widget is SnowLayer) return;
      final box = element is RenderObjectElement ? element.renderObject : null;
      if (box is RenderBox && !isOfTheSnow(element.widget)) {
        final place = box.localToGlobal(Offset.zero) & box.size;
        places.add('${element.widget.runtimeType} $place');
      }
      element.visitChildren(visit);
    }

    visit(tester.element(find.byType(bar)));
    return places;
  }

  /// What a screen reader is told of the page.
  Future<String> semantics(WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    await tester.pump();
    final tree = tester
        .getSemantics(find.byType(Scaffold))
        .toStringDeep()
        // Nodes made later have other numbers, and tags stay inside Flutter.
        .replaceAll(RegExp(r'#\d+|.*tags: .*\n'), '');
    handle.dispose();
    return tree;
  }

  /// What a touch at each of many places on and round the bar would reach.
  List<List<String>> touches(WidgetTester tester) => [
    for (var y = 760.0; y < 890; y += 6)
      for (var x = 2.0; x < 411; x += 9)
        [
          for (final hit in tester.hitTestOnBinding(Offset(x, y)).path)
            // A stack only passes the touches on, and the snow adds some. Its
            // grip lets them through: see snow_sweep_test.dart.
            if (hit.target is RenderBox &&
                hit.target is! RenderStack &&
                hit.target is! RenderSnowGrip)
              '${hit.target.runtimeType} ${(hit.target as RenderBox).size}',
        ],
  ];

  for (final (name, type, bar) in bars) {
    testWidgets('$name keeps its place and its touches to the pixel', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(app(bar(), snow: false));
      final (placesWithout, touchesWithout, semanticsWithout) = (
        places(tester, type),
        touches(tester),
        await semantics(tester),
      );
      expect(placesWithout, hasLength(greaterThan(20)));
      await tester.pumpWidget(const SizedBox());

      await tester.pumpWidget(app(bar()));
      await letSnow(tester, 35);
      expect(snowIn(driftIn(tester)!), greaterThan(2000));
      expect(places(tester, type), placesWithout);
      expect(touches(tester), touchesWithout);
      expect(await semantics(tester), semanticsWithout);

      unawaited(settings.setEnabled(false));
      await letSnow(tester, 1);
      expect(driftIn(tester), isNull);
      expect(places(tester, type), placesWithout);
      expect(touches(tester), touchesWithout);
      expect(await semantics(tester), semanticsWithout);
    });
  }

  testWidgets('the navbar is where it always was', (tester) async {
    onPhone(tester);
    await tester.pumpWidget(app(navbar()));
    // 16 dp from both sides, a hundredth of the screen from the bottom.
    expect(
      tester.getRect(barIn(tester)),
      const Rect.fromLTWH(16, 890 - 8.9 - 68, 411 - 32, 68),
    );
  });

  testWidgets('every tab is tapped through the snow', (tester) async {
    onPhone(tester);
    await tester.pumpWidget(app(navbar()));
    await letSnow(tester, 35);
    final semantics = tester.ensureSemantics();
    for (final label in ['Map', 'My capsules', 'Messages', 'Profile']) {
      await tester.tap(find.bySemanticsLabel(label));
    }
    semantics.dispose();
    expect(tabs, [0, 1, 2, 3]);
    // And tapping them leaves the snow alone.
    expect(snowIn(driftIn(tester)!), greaterThan(3500));
  });

  testWidgets('a swipe through the drift scrolls the page behind as well', (
    tester,
  ) async {
    onPhone(tester);
    await tester.pumpWidget(app(navbar()));
    await letSnow(tester, 35);
    final before = snowIn(driftIn(tester)!);
    final ledge = tester.getRect(barIn(tester));
    await tester.dragFrom(
      ledge.topCenter + const Offset(0, -8),
      const Offset(0, -120),
    );
    await tester.pump();
    expect(list.offset, closeTo(120, 20));
    expect(snowIn(driftIn(tester)!), lessThan(before - 200));
  });

  group('the buttons beside the text field', () {
    late List<String> done;

    setUp(() => done = []);

    /// The whole row of a chat: a button, the text field, a button.
    Widget row({bool isReplying = false}) => MessageInput(
      isReplying: isReplying,
      onSend: (text) => done.add('send $text'),
      onCapsuleTap: () => done.add('capsule'),
      onVoiceTap: () => done.add('voice'),
    );

    /// Left, middle and right.
    List<Finder> bars() => [
      for (var i = 0; i < 3; i++) find.byType(SnowLedge).at(i),
    ];

    List<double> snow(WidgetTester tester) => [
      for (final bar in bars()) snowIn(driftsIn(tester, bar).single),
    ];

    testWidgets('have their snow at once when it has been snowing', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(app(const SizedBox()));
      await letSnow(tester, 35);
      await tester.pumpWidget(app(row()));
      final [left, field, right] = snow(tester);
      expect(field, greaterThan(3000));
      for (final cap in [left, right]) {
        expect(cap, inInclusiveRange(250, 600));
      }
    });

    testWidgets('are swept with it in one go, each with its own crumbs', (
      tester,
    ) async {
      onPhone(tester);
      // The hint fits on one line, as in the app's own font: the field is as
      // high as the buttons.
      tester.platformDispatcher.textScaleFactorTestValue = 0.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(row()));
      await letSnow(tester, 35);
      final before = snow(tester);
      final from = tester.getRect(bars().first).topLeft;
      final to = tester.getRect(bars().last).topRight;
      final finger = await tester.startGesture(from);
      for (var i = 1; i <= 24; i++) {
        await finger.moveTo(Offset.lerp(from, to, i / 24)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (final (i, left) in snow(tester).indexed) {
        expect(left, lessThan(before[i] * 0.25), reason: 'bar $i');
      }
      for (final bar in bars()) {
        expect(crumbsIn(tester, bar).areFlying, isTrue);
      }
      await finger.up();
    });

    testWidgets('lose it with the field when the phone leans, and all of it '
        'grows back', (tester) async {
      onPhone(tester);
      final sensor = StreamController<AccelerometerEvent>.broadcast();
      final weather = SnowWeather(tilt: SnowTilt(events: sensor.stream));
      final pictures = SnowPictures(2.75);
      unawaited(settings.setReactsToMovement(true));
      weather.update(
        settings,
        motionReduced: false,
        isHidden: false,
        screen: const Size(411, 890),
        pixelRatio: 2.75,
      );
      Future<void> lean(double share, {required double seconds}) async {
        for (var i = 0; i < seconds * 20; i++) {
          sensor.add(
            AccelerometerEvent(-9.81 * share, 0, 0, DateTime(2026, 12, 24)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await tester.pumpWidget(
        SnowScope(
          weather: weather,
          barPictures: pictures,
          child: app(row(), snow: false),
        ),
      );
      await lean(0, seconds: 35);
      final before = snow(tester);
      expect(before, everyElement(greaterThan(250)));

      await lean(0.8, seconds: 1);
      for (final bar in bars()) {
        expect(crumbsIn(tester, bar).areFlying, isTrue);
      }
      await lean(0.8, seconds: 4);
      for (final (i, left) in snow(tester).indexed) {
        expect(left, lessThan(before[i] * 0.1), reason: 'bar $i');
      }

      await lean(0, seconds: 35);
      for (final (i, again) in snow(tester).indexed) {
        expect(again, greaterThan(before[i] * 0.8), reason: 'bar $i');
      }

      await tester.pumpWidget(const SizedBox());
      weather.dispose();
      pictures.dispose();
      unawaited(sensor.close());
    });

    testWidgets('have less of it under an open reply on a tablet, where they '
        'are large', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(1000 * 2, 1600 * 2);
      addTearDown(tester.view.reset);
      List<double> tops() => [
        for (final bar in bars())
          driftsIn(tester, bar).single.heights.reduce(max),
      ];
      await tester.pumpWidget(app(row()));
      await letSnow(tester, 35);
      expect(tops(), everyElement(greaterThan(12)));
      await tester.pumpWidget(app(row(isReplying: true)));
      await letSnow(tester, 1);
      expect(tops(), everyElement(inInclusiveRange(7, 12)));
    });

    testWidgets('keep it when the microphone turns into the send button', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(app(row()));
      await letSnow(tester, 60);
      final drift = driftsIn(tester, bars().last).single;
      final lying = [...drift.heights];
      await tester.enterText(find.byType(TextField), 'let it snow');
      await letSnow(tester, 1);
      expect(find.bySemanticsLabel('Send'), findsOneWidget);
      expect(driftsIn(tester, bars().last).single, same(drift));
      expect(drift.heights, lying);
    });

    testWidgets('do for every touch what they do without it', (tester) async {
      onPhone(tester);

      Future<List<String>> doneBy({required bool snow}) async {
        done = [];
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(row(), snow: snow));
        await letSnow(tester, 35);
        for (final text in ['', 'hi']) {
          for (final button in [bars().first, bars().last]) {
            // In its middle, and right under its edge, where the cap hangs.
            for (final place in [25.0, 2.0]) {
              for (final (how, by, milliseconds) in [
                ('tap', Offset.zero, 60),
                ('unsteady tap', const Offset(14, 0), 60),
                ('long press', Offset.zero, 900),
                ('drag', const Offset(-60, 0), 200),
                ('drag up', const Offset(0, -60), 200),
              ]) {
                await tester.enterText(find.byType(TextField), text);
                await letSnow(tester, 0.5);
                done.add('$how at $place:');
                final finger = await tester.startGesture(
                  tester.getRect(button).topCenter + Offset(0, place),
                );
                await finger.moveBy(by / 2);
                await finger.moveBy(by / 2);
                await tester.pump(Duration(milliseconds: milliseconds));
                await finger.up();
                await letSnow(tester, 0.5);
              }
            }
          }
        }
        return done;
      }

      final without = await doneBy(snow: false);
      for (final (what, times) in [
        ('capsule', 12),
        ('voice', 6),
        ('send hi', 6),
      ]) {
        expect(without.where((it) => it == what), hasLength(times));
      }
      expect(await doneBy(snow: true), without);
    });
  });

  group('typing', () {
    Widget field() => bars.last.$3();

    EditableTextState editor(WidgetTester tester) =>
        tester.state<EditableTextState>(find.byType(EditableText));

    testWidgets('text is typed and selected through the snow', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app(field()));
      await letSnow(tester, 35);
      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'let it snow');
      await tester.pump();
      expect(editor(tester).widget.focusNode.hasFocus, isTrue);
      // A long press on the first word selects it.
      await tester.longPressAt(
        tester.getTopLeft(find.byType(EditableText)) + const Offset(8, 10),
      );
      await letSnow(tester, 0.5);
      expect(
        editor(tester).textEditingValue.selection,
        const TextSelection(baseOffset: 0, extentOffset: 3),
      );
    });

    testWidgets('text, focus and selection outlive every change of the snow '
        'and of the interface size', (tester) async {
      onPhone(tester);
      await tester.pumpWidget(app(field()));
      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'let it snow');
      final before = editor(tester);
      const selection = TextSelection(baseOffset: 4, extentOffset: 6);
      before.userUpdateTextEditingValue(
        before.textEditingValue.copyWith(selection: selection),
        SelectionChangedCause.keyboard,
      );
      final weather = weatherIn(tester);

      Future<void> check(String after) async {
        await letSnow(tester, 0.7);
        final now = editor(tester);
        expect(now, same(before), reason: after);
        expect(now.textEditingValue.text, 'let it snow', reason: after);
        expect(now.textEditingValue.selection, selection, reason: after);
        expect(now.widget.focusNode.hasFocus, isTrue, reason: after);
      }

      unawaited(settings.setEnabled(false));
      await check('switched off');
      unawaited(settings.setEnabled(true));
      await check('switched on');
      unawaited(settings.setDrifts(false));
      await check('no drifts');
      unawaited(settings.setDrifts(true));
      await check('drifts again');
      weather.pause('a page');
      await check('paused');
      weather.resume('a page');
      await check('resumed');
      for (final scale in [1.12, 0.9, 1.0]) {
        await tester.pumpWidget(app(field(), scale: scale));
        await check('interface size $scale');
        expect(weatherIn(tester), same(weather));
      }
    });

    testWidgets('the drift rides on a field that grows with its text', (
      tester,
    ) async {
      onPhone(tester);
      await tester.pumpWidget(app(field()));
      await letSnow(tester, 35);
      final drift = driftIn(tester)!;
      final lying = [...drift.heights];
      final ledge = barIn(tester);
      final low = tester.getRect(ledge);

      await tester.enterText(find.byType(TextField), 'a\nb\nc\nd\ne\nf\ng');
      await tester.pump();
      final high = tester.getRect(ledge);
      expect(high.height, greaterThan(low.height + 40));
      expect(high.bottom, low.bottom);
      expect(driftIn(tester), same(drift));
      expect(drift.heights, lying);
      // The snow's layers are as big as the field now.
      final layers = find.descendant(
        of: ledge,
        matching: find.byType(SnowLayer),
      );
      expect(layers, findsNWidgets(2));
      expect(tester.getRect(layers.first), high);
      expect(tester.getRect(layers.last), high);
      // And it is swept where it is now.
      await tester.tapAt(high.topCenter + const Offset(0, -6));
      expect(drift.heights[drift.heights.length ~/ 2], lessThan(2));
    });
  });
}
