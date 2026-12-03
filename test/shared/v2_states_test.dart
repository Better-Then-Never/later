import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/core/assets/app_assets.dart';
import 'package:later/features/achievements/streak_flame.dart';
import 'package:later/features/passport/passport_skeleton.dart';
import 'package:later/shared/widgets/user/user_row_skeleton.dart';
import 'package:later/shared/widgets/v2/empty_state_v2.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('an empty state: the icon, the title, the hint', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: ListView(
            children: const [
              EmptyStateV2(
                iconPath: AppIcons.profileMyFriends,
                title: 'No friends added yet',
                hint: 'People your friends know show up here.',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('No friends added yet'), findsOneWidget);
    expect(find.text('People your friends know show up here.'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a skeleton card holds the rows it was asked for', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: ListView(children: const [SkeletonCardV2(rows: 4)]),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(UserRowSkeleton), findsNWidgets(4));
    // Nothing for a screen reader to read out.
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
  });

  testWidgets('the Passport skeleton lays out', (tester) async {
    await tester.pumpWidget(
      testApp(home: const Scaffold(body: PassportSkeleton())),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(PassportSkeleton), findsOneWidget);
  });

  testWidgets('the streak flame is a glyph, not an emoji (G-01)', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        home: const Scaffold(body: Center(child: StreakFlame())),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.local_fire_department), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });
}
