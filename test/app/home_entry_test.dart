// The way into the app after a sign-in (owner, 4 Dec): a loading curtain
// over the home screen until the map has drawn, never for long, and none
// on an ordinary start.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/app/shell/home_entry.dart';

import '../helpers/test_app.dart';

const _home = Scaffold(body: Text('home'));

bool _curtain(WidgetTester tester) =>
    find.text('Getting your map ready…').evaluate().isNotEmpty;

void main() {
  setUp(() => HomeReady.mapDrawn.value = false);

  testWidgets('an ordinary start has no curtain', (tester) async {
    await tester.pumpWidget(
      testApp(home: const HomeEntry(curtain: false, child: _home)),
    );
    expect(find.text('home'), findsOneWidget);
    expect(_curtain(tester), isFalse);
  });

  testWidgets('after a sign-in the home screen loads under the curtain and '
      'shows once the map has drawn', (tester) async {
    await tester.pumpWidget(
      testApp(home: const HomeEntry(curtain: true, child: _home)),
    );
    expect(find.text('home'), findsOneWidget, reason: 'built underneath');
    expect(_curtain(tester), isTrue);

    await tester.pump(const Duration(milliseconds: 1500));
    expect(_curtain(tester), isTrue, reason: 'the map is not drawn yet');

    HomeReady.mapDrawn.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_curtain(tester), isTrue, reason: 'opening');
    await tester.pumpAndSettle();
    expect(_curtain(tester), isFalse);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a map drawn at once still shows the curtain for a moment', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(home: const HomeEntry(curtain: true, child: _home)),
    );
    HomeReady.mapDrawn.value = true;
    await tester.pump(const Duration(milliseconds: 300));
    expect(_curtain(tester), isTrue, reason: 'never a flash');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(_curtain(tester), isFalse);
  });

  testWidgets('a slow network never keeps anyone out: eight seconds at most', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(home: const HomeEntry(curtain: true, child: _home)),
    );
    await tester.pump(const Duration(milliseconds: 7900));
    expect(_curtain(tester), isTrue);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(_curtain(tester), isFalse);
  });

  testWidgets('the home screen is made once: it is not rebuilt from nothing '
      'when the curtain goes', (tester) async {
    var made = 0;
    await tester.pumpWidget(
      testApp(home: HomeEntry(curtain: true, child: _Counted(() => made++))),
    );
    HomeReady.mapDrawn.value = true;
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_curtain(tester), isFalse);
    expect(made, 1);
  });

  testWidgets('nothing under the curtain can be tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      testApp(
        home: HomeEntry(
          curtain: true,
          child: Scaffold(
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(100, 100));
    expect(taps, 0);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(100, 100));
    expect(taps, 1);
  });
}

class _Counted extends StatefulWidget {
  const _Counted(this.onMade);

  final VoidCallback onMade;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    widget.onMade();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
