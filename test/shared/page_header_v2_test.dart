import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/shared/widgets/app_segmented_tabs.dart';
import 'package:later/shared/widgets/page_header.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the slots sit inside the white card, under the title', (
    tester,
  ) async {
    var tab = 0;
    var saved = false;
    await tester.pumpWidget(
      testApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                PageHeaderV2(
                  title: 'Friend requests',
                  backLabel: 'Back',
                  onBack: () {},
                  trailing: PageHeaderTextButton(
                    label: 'Save',
                    onTap: () => saved = true,
                  ),
                  bottom: AppSegmentedTabs(
                    labels: const ['Received', 'Sent'],
                    selected: tab,
                    onChanged: (i) => setState(() => tab = i),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final header = find.byType(PageHeaderV2);
    expect(
      find.descendant(of: header, matching: find.byType(AppSegmentedTabs)),
      findsOneWidget,
    );
    final title = tester.getRect(find.text('Friend requests'));
    final tabs = tester.getRect(find.byType(AppSegmentedTabs));
    final card = tester.getRect(header);
    expect(tabs.top, greaterThan(title.bottom));
    // Compact (owner, 3 Dec): the card ends 6 dp under the tabs, which
    // start right under the 44 dp title row.
    expect(card.bottom - tabs.bottom, 6);
    expect(tabs.top - title.center.dy, lessThan(30));
    // Save on the right, the whole row tall.
    final save = tester.getRect(find.text('Save'));
    expect(save.center.dy, closeTo(title.center.dy, 1));
    expect(save.right, lessThan(card.right));
    await tester.tap(find.text('Save'));
    expect(saved, isTrue);

    await tester.tap(find.text('Sent'));
    await tester.pumpAndSettle();
    expect(tab, 1);
  });

  testWidgets('the arrow and the action sit at the screen edges (Figma)', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 1080 / 411;
    addTearDown(tester.view.reset);
    for (final title in ['Help', 'Map data and licenses']) {
      await tester.pumpWidget(
        testApp(
          home: Scaffold(
            body: Column(
              children: [
                PageHeaderV2(
                  title: title,
                  backLabel: 'Back',
                  onBack: () {},
                  trailing: PageHeaderTextButton(label: 'Save', onTap: () {}),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final arrow = tester.getRect(find.byType(Image));
      // Figma 7202:48: the 30 dp arrow 16 dp from the left, whatever the
      // title; the action's words end 16 dp from the right.
      expect(arrow.left, closeTo(16, 0.5), reason: title);
      expect(arrow.width, 30);
      expect(tester.getRect(find.text('Save')).right, closeTo(411 - 16, 0.5));
      expect(tester.getSize(find.byType(PageHeaderV2)).height, 56 + 10);
    }
  });

  testWidgets('a long title shrinks instead of being cut', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: Column(
            children: [
              PageHeaderV2(
                title: 'Zaproszenia do znajomych i obserwujących',
                backLabel: 'Back',
                onBack: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final title = tester.getRect(
      find.text('Zaproszenia do znajomych i obserwujących'),
    );
    final card = tester.getRect(find.byType(PageHeaderV2));
    expect(title.left, greaterThanOrEqualTo(card.left + 72));
    expect(title.right, lessThanOrEqualTo(card.right - 72));
  });
}
