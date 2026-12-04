// People in lists appear as their stamp (Profile v4): the shared tile and
// its skeleton.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/shared/loading/later_loading.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/shared/widgets/user/user_list_tile.dart';
import 'package:later/shared/widgets/user/user_round_avatar.dart';
import 'package:later/shared/widgets/user/user_row_skeleton.dart';
import 'package:later/shared/widgets/user/user_stamp.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool settle = true,
  }) async {
    final users = FakeUserRepository()
      ..put(
        const UserProfile(uid: 'ben', name: 'Ben Fischer', username: 'benf'),
      );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserDirectory(users)),
          ChangeNotifierProvider(
            create: (_) => ProfileImageCache(FakeImageStorageRepository()),
          ),
        ],
        child: testApp(home: Scaffold(body: child)),
      ),
    );
    // Skeletons shimmer for as long as they are up: never settles.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  testWidgets('a person: their stamp, the name in bold, the username', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      UserListTile(
        uid: 'ben',
        name: 'Ben Fischer',
        username: 'benf',
        screenWidth: 400,
        onTap: () => taps++,
        trailing: const Text('more'),
      ),
    );
    expect(find.byType(UserRoundAvatar), findsNothing);
    final stamp = tester.widget<UserStamp>(find.byType(UserStamp));
    expect(stamp.userId, 'ben');
    expect(stamp.size, 44);
    expect(find.text('Ben Fischer'), findsOneWidget);
    expect(find.text('@benf'), findsOneWidget);
    expect(find.text('more'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Ben Fischer')).style!.fontWeight,
      FontWeight.bold,
    );
    expect(
      tester.getSize(find.byType(UserListTile)).height,
      greaterThanOrEqualTo(64),
    );

    await tester.tap(find.text('Ben Fischer'));
    expect(taps, 1);
  });

  testWidgets('the skeleton is a stamp-sized square and two bars', (
    tester,
  ) async {
    await pump(tester, const UserRowSkeleton(screenWidth: 400), settle: false);
    final boxes = find.byType(Skeleton);
    expect(boxes, findsNWidgets(3));
    expect(tester.getSize(boxes.first), const Size(44, 44));
    expect(
      tester.getSize(find.byType(UserRowSkeleton)).height,
      greaterThanOrEqualTo(64),
    );
  });
}
