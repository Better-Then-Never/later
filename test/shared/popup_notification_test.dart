import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/shared/widgets/popup/popup_notification.dart';
import 'package:later/shared/widgets/popup/popup_notification_service.dart';

void main() {
  Future<GlobalKey<NavigatorState>> pumpApp(WidgetTester tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(),
      ),
    );
    return navigatorKey;
  }

  testWidgets('a toast shows from the root navigator\'s own context', (
    tester,
  ) async {
    // What a card does after it closed itself: only the navigator is left.
    final navigatorKey = await pumpApp(tester);
    PopupNotificationService.showSuccess(
      context: navigatorKey.currentContext!,
      message: 'Sent to Anna',
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Sent to Anna'), findsOneWidget);
    PopupNotificationService.hide();
    await tester.pump();
  });

  testWidgets('the toast sits at the top, under the status bar', (
    tester,
  ) async {
    final navigatorKey = await pumpApp(tester);
    PopupNotificationService.showInfo(
      context: navigatorKey.currentContext!,
      message: 'Link copied',
    );
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(find.byType(PopupNotification));
    expect(top.dy, PopupNotification.topGap);
    PopupNotificationService.hide();
    await tester.pump();
  });

  testWidgets('a tap closes the toast before its time', (tester) async {
    final navigatorKey = await pumpApp(tester);
    PopupNotificationService.showInfo(
      context: navigatorKey.currentContext!,
      message: 'Link copied',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Link copied'));
    await tester.pumpAndSettle();
    expect(find.text('Link copied'), findsNothing);
  });

  testWidgets('an Undo toast: a tap anywhere on it undoes, a swipe does not', (
    tester,
  ) async {
    final navigatorKey = await pumpApp(tester);
    var undone = 0;
    void show() => PopupNotificationService.showUndo(
      context: navigatorKey.currentContext!,
      message: 'Removed from favourites',
      actionLabel: 'Undo',
      onAction: () => undone++,
    );
    show();
    await tester.pumpAndSettle();
    // The word has a full-size target.
    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.text('Undo'),
                  matching: find.byType(Container),
                )
                .first,
          )
          .height,
      greaterThanOrEqualTo(44),
    );
    // Beside the word, on the message: still an undo.
    await tester.tap(find.text('Removed from favourites'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.byType(PopupNotification), findsNothing);

    show();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PopupNotification), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(undone, 1, reason: 'swiped away, not undone');
    expect(find.byType(PopupNotification), findsNothing);
  });

  testWidgets('a swipe up closes the toast; a short pull springs back', (
    tester,
  ) async {
    final navigatorKey = await pumpApp(tester);
    PopupNotificationService.showInfo(
      context: navigatorKey.currentContext!,
      message: 'Link copied',
    );
    await tester.pumpAndSettle();
    final toast = find.text('Link copied');
    // Past the touch slop, short of the dismiss distance: springs back.
    await tester.drag(toast, const Offset(0, -30));
    await tester.pumpAndSettle();
    expect(toast, findsOneWidget);
    await tester.drag(toast, const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(toast, findsNothing);
  });

  testWidgets('a new toast replaces the one showing', (tester) async {
    final navigatorKey = await pumpApp(tester);
    final context = navigatorKey.currentContext!;
    PopupNotificationService.showInfo(context: context, message: 'First');
    await tester.pump();
    PopupNotificationService.showInfo(context: context, message: 'Second');
    await tester.pump();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    PopupNotificationService.hide();
    await tester.pump();
  });

  testWidgets('a toast leaves by itself; an error stays longer', (
    tester,
  ) async {
    final navigatorKey = await pumpApp(tester);
    final context = navigatorKey.currentContext!;
    PopupNotificationService.showInfo(context: context, message: 'Done');
    await tester.pump(PopupNotificationService.defaultDuration);
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);

    PopupNotificationService.showError(context: context, message: 'Failed');
    await tester.pump(PopupNotificationService.defaultDuration);
    await tester.pumpAndSettle();
    expect(find.text('Failed'), findsOneWidget);
    await tester.pump(
      PopupNotificationService.errorDuration -
          PopupNotificationService.defaultDuration,
    );
    await tester.pumpAndSettle();
    expect(find.text('Failed'), findsNothing);
  });
}
