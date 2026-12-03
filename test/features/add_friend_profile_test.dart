// The profile of someone who is not a friend (Figma page 15): their
// postcard, the two pills for each relation, the friends in common, the
// menu with Report and Block, with the stores on fakes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/friends/friends_store.dart';
import 'package:later/features/friends/pages/add_friend_profile_page.dart';
import 'package:later/features/profile/postcard/user_postcard.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/shared/widgets/pill_v2.dart';
import 'package:later/shared/widgets/user/user_stamp.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

UserProfile _p(
  String uid,
  String name, {
  String? username,
  List<String> friends = const [],
  bool showAchievements = false,
}) => UserProfile(
  uid: uid,
  name: name,
  username: username ?? uid,
  friends: friends,
  showAchievements: showAchievements,
);

void main() {
  late FakeUserRepository users;
  late FakeFriendsRepository friendsRepo;
  late FriendsStore friends;

  setUp(() {
    users = FakeUserRepository()
      ..put(_p('me', 'Me', friends: ['ben', 'carol']))
      ..put(
        _p(
          'leo',
          'Leo Pardo',
          username: 'leop',
          friends: ['ben', 'zed', 'carol'],
        ),
      )
      ..put(_p('ben', 'Ben Fischer', username: 'benf'))
      ..put(_p('carol', 'Carol King', username: 'carolk'))
      ..put(_p('zed', 'Zed Zane'));
    friendsRepo = FakeFriendsRepository();
  });

  Future<void> pump(WidgetTester tester, String uid) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    friends = FriendsStore(
      friends: friendsRepo,
      users: users,
      notifications: FakeNotificationRepository(),
    )..attach('me');
    addTearDown(friends.dispose);
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: friends),
          Provider<UserRepository>.value(value: users),
          Provider<SocialRepository>.value(value: FakeSocialRepository()),
          ChangeNotifierProvider(create: (_) => UserDirectory(users)),
          ChangeNotifierProvider(
            create: (_) => ProfileImageCache(FakeImageStorageRepository()),
          ),
        ],
        child: testApp(home: AddFriendProfilePage(userId: uid)),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Lets the toasts go away on their own.
  Future<void> drainToasts(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  PillV2 pill(WidgetTester tester, String label) =>
      tester.widget<PillV2>(find.widgetWithText(PillV2, label));

  testWidgets('a stranger: the postcard, Add friend and Follow, the friends '
      'in common', (tester) async {
    await pump(tester, 'leo');

    expect(find.byType(UserPostcard), findsOneWidget);
    expect(find.text('Leo Pardo'), findsWidgets);
    expect(find.byType(UserStamp), findsWidgets);
    expect(pill(tester, 'Add friend').kind, PillV2Kind.solid);
    expect(pill(tester, 'Follow').kind, PillV2Kind.outline);
    // Side by side, the same width.
    final add = tester.getRect(find.widgetWithText(PillV2, 'Add friend'));
    final follow = tester.getRect(find.widgetWithText(PillV2, 'Follow'));
    expect(add.top, follow.top);
    expect(add.width, closeTo(follow.width, 1));
    expect(follow.left - add.right, closeTo(8, 0.5));
    // Only the friends both have, by first name, as they stand on their list.
    expect(find.text('2 friends in common: Ben, Carol'), findsOneWidget);
    expect(find.text('Achievements'), findsNothing);

    await tester.tap(find.text('Add friend'));
    await tester.pumpAndSettle();
    expect(friendsRepo.calls, ['send:me->leo']);
    expect(find.text('Friend request sent!'), findsOneWidget);
    expect(pill(tester, 'Requested').kind, PillV2Kind.outline);
    await drainToasts(tester);
  });

  testWidgets('Requested takes the request back', (tester) async {
    await friendsRepo.sendRequest(from: 'me', to: 'leo');
    friendsRepo.calls.clear();
    await pump(tester, 'leo');
    expect(find.text('Add friend'), findsNothing);

    await tester.tap(find.text('Requested'));
    await tester.pumpAndSettle();
    expect(friendsRepo.calls, ['cancel:me->leo']);
    expect(find.text('Add friend'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('a request received: Accept and Not now instead', (tester) async {
    await friendsRepo.sendRequest(from: 'leo', to: 'me');
    friendsRepo.calls.clear();
    await pump(tester, 'leo');
    expect(pill(tester, 'Accept').kind, PillV2Kind.solid);
    expect(pill(tester, 'Not now').kind, PillV2Kind.outline);
    expect(find.text('Follow'), findsNothing);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(friendsRepo.calls, ['reject:leo->me']);
    expect(find.text('Add friend'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('Accept makes them a friend', (tester) async {
    await friendsRepo.sendRequest(from: 'leo', to: 'me');
    friendsRepo.calls.clear();
    await pump(tester, 'leo');
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(friendsRepo.calls, ['accept:leo->me']);
    await drainToasts(tester);
  });

  testWidgets('Follow follows them; Following unfollows', (tester) async {
    await pump(tester, 'leo');
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(friendsRepo.following, {'me>leo'});
    expect(pill(tester, 'Following').kind, PillV2Kind.outline);
    await drainToasts(tester);

    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(friendsRepo.following, isEmpty);
    expect(find.text('Follow'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('a friend: View Profile; no line without friends in common', (
    tester,
  ) async {
    users.put(_p('me', 'Me', friends: ['leo']));
    await pump(tester, 'leo');
    expect(pill(tester, 'View Profile').kind, PillV2Kind.solid);
    expect(find.text('Follow'), findsOneWidget);
    expect(find.textContaining('in common'), findsNothing);
  });

  testWidgets('your own: My Profile alone, no menu', (tester) async {
    await pump(tester, 'me');
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Follow'), findsNothing);
    expect(find.bySemanticsLabel('Show menu'), findsNothing);
    expect(find.bySemanticsLabel('Share Profile'), findsOneWidget);

    await tester.tap(find.text('My Profile'));
    await tester.pumpAndSettle();
    expect(find.text('This is your account'), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('their achievements when they share them', (tester) async {
    users.put(_p('leo', 'Leo Pardo', username: 'leop', showAchievements: true));
    await pump(tester, 'leo');
    expect(find.text('Achievements'), findsOneWidget);
  });

  testWidgets('the menu: Report and Block; Block asks with their name', (
    tester,
  ) async {
    await pump(tester, 'leo');
    await tester.tap(find.bySemanticsLabel('Show menu'));
    await tester.pumpAndSettle();
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Block'), findsOneWidget);

    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(find.text('Block Leo Pardo?'), findsOneWidget);
    expect(
      find.text(
        'Leo will not see your profile or capsules and cannot message you. '
        'Unblock in Settings, Blocked users.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Block'));
    await tester.pumpAndSettle();
    expect(friendsRepo.blocks, {'me>leo'});
  });
}
