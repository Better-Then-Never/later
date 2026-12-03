// The Followers / Following page (P-09, Figma page 15) and the counts on
// the postcard that open it, with the stores on fakes.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/friends/friends_store.dart';
import 'package:later/features/friends/pages/followers_page.dart';
import 'package:later/features/profile/postcard/own_postcard.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/shared/widgets/pill_v2.dart';
import 'package:later/shared/widgets/user/user_list_tile.dart';
import 'package:later/shared/widgets/user/user_row_skeleton.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

UserProfile _p(
  String uid,
  String name, {
  String? username,
  List<String> friends = const [],
  int followers = 0,
  int following = 0,
}) => UserProfile(
  uid: uid,
  name: name,
  username: username ?? uid,
  friends: friends,
  followerCount: followers,
  followingCount: following,
);

/// Followers that arrive only when [followers] says so.
class _SlowFriendsRepository extends FakeFriendsRepository {
  _SlowFriendsRepository(this.followers);

  final Stream<List<String>> followers;

  @override
  Stream<List<String>> watchFollowers(String uid) => followers;

  @override
  Stream<List<String>> watchFollowing(String uid) => const Stream.empty();
}

void main() {
  late FakeUserRepository users;
  late FakeFriendsRepository friendsRepo;
  late FriendsStore friends;

  setUp(() {
    users = FakeUserRepository()
      ..put(_p('me', 'Me', friends: ['carol']))
      ..put(_p('alice', 'Alice Walker', followers: 30, following: 20))
      ..put(_p('bob', 'Bob Stone', username: 'bobstone'))
      ..put(_p('carol', 'Carol King', username: 'carolk'))
      ..put(_p('dave', 'Dave Miller', username: 'davem'));
    friendsRepo = FakeFriendsRepository();
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    // Still empty states: pumpAndSettle can settle.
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
          Provider<FriendsRepository>.value(value: friendsRepo),
          Provider<UserRepository>.value(value: users),
          ChangeNotifierProvider(create: (_) => UserDirectory(users)),
          ChangeNotifierProvider(
            create: (_) => ProfileImageCache(FakeImageStorageRepository()),
          ),
        ],
        child: testApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Lets the toasts go away on their own.
  Future<void> drainToasts(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// Bob, then Carol, then me followed Alice; Alice follows Dave.
  Future<void> alicesLists() async {
    await friendsRepo.follow(me: 'bob', target: 'alice', myUsername: 'bob');
    await friendsRepo.follow(me: 'carol', target: 'alice', myUsername: 'c');
    await friendsRepo.follow(me: 'me', target: 'alice', myUsername: 'me');
    await friendsRepo.follow(me: 'alice', target: 'dave', myUsername: 'a');
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  group('Followers', () {
    testWidgets('her followers newest first, then whom she follows', (
      tester,
    ) async {
      await alicesLists();
      await pump(tester, const FollowersPage(uid: 'alice'));

      expect(find.text('Alice Walker'), findsOneWidget);
      // The tab and the line under the card.
      expect(find.text('3 followers'), findsNWidgets(2));
      expect(find.text('1 following'), findsOneWidget);
      expect(find.byType(UserListTile), findsNWidgets(3));
      expect(find.text('@bobstone'), findsOneWidget);
      expect(top(tester, 'Me'), lessThan(top(tester, 'Carol King')));
      expect(top(tester, 'Carol King'), lessThan(top(tester, 'Bob Stone')));

      await tester.tap(find.text('1 following'));
      await tester.pumpAndSettle();
      expect(find.text('Dave Miller'), findsOneWidget);
      expect(find.text('Bob Stone'), findsNothing);
      expect(find.text('1 following'), findsNWidgets(2));
    });

    testWidgets('opens on Following when asked', (tester) async {
      await alicesLists();
      await pump(tester, const FollowersPage(uid: 'alice', following: true));
      expect(find.text('Dave Miller'), findsOneWidget);
      expect(find.text('Bob Stone'), findsNothing);
    });

    testWidgets('Follow and Following toggle; my own row has no pill', (
      tester,
    ) async {
      await alicesLists();
      await friendsRepo.follow(me: 'me', target: 'carol', myUsername: 'me');
      await pump(tester, const FollowersPage(uid: 'alice'));

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('me')),
          matching: find.byType(PillV2),
        ),
        findsNothing,
      );
      expect(find.text('Following'), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);

      await tester.tap(find.text('Follow'));
      await tester.pumpAndSettle();
      expect(friendsRepo.following, contains('me>bob'));
      expect(find.text('Following'), findsNWidgets(2));
      expect(find.text('Follow'), findsNothing);

      // Carol's row is above Bob's.
      await tester.tap(find.text('Following').first);
      await tester.pumpAndSettle();
      expect(friendsRepo.following, isNot(contains('me>carol')));
      expect(find.text('Follow'), findsOneWidget);
    });

    testWidgets('a failed follow shows the message', (tester) async {
      await alicesLists();
      friendsRepo.failFollows = true;
      await pump(tester, const FollowersPage(uid: 'alice'));
      await tester.tap(find.text('Follow').first);
      await tester.pumpAndSettle();
      expect(find.text('Failed to follow user'), findsOneWidget);
      expect(friendsRepo.following, isNot(contains('me>bob')));
      await drainToasts(tester);
    });

    testWidgets("empty: someone else's lists", (tester) async {
      await pump(tester, const FollowersPage(uid: 'alice'));
      expect(find.text('No followers yet'), findsOneWidget);
      expect(
        find.text('People who follow their capsules show up here.'),
        findsOneWidget,
      );
      expect(find.byType(UserRowSkeleton), findsNothing);
      expect(find.text('0 followers'), findsOneWidget);

      await tester.tap(find.text('0 following'));
      await tester.pumpAndSettle();
      expect(find.text('Not following anyone yet'), findsOneWidget);
      expect(find.text('People they follow show up here.'), findsOneWidget);
    });

    testWidgets('empty: my own lists', (tester) async {
      await pump(tester, const FollowersPage(uid: 'me', following: true));
      expect(find.text('Not following anyone yet'), findsOneWidget);
      expect(find.text('People you follow show up here.'), findsOneWidget);

      await tester.tap(find.text('0 followers'));
      await tester.pumpAndSettle();
      expect(find.text('No followers yet'), findsOneWidget);
      expect(
        find.text('People who follow your capsules show up here.'),
        findsOneWidget,
      );
    });

    testWidgets('skeleton rows until the list arrives', (tester) async {
      final followers = StreamController<List<String>>();
      addTearDown(followers.close);
      friendsRepo = _SlowFriendsRepository(followers.stream);
      await pump(tester, const FollowersPage(uid: 'alice'));
      expect(find.byType(UserRowSkeleton), findsNWidgets(8));
      expect(find.byType(UserListTile), findsNothing);
      expect(
        find.text('30 followers'),
        findsOneWidget,
        reason: "the profile's count until the list is in",
      );

      followers.add(['bob']);
      await tester.pumpAndSettle();
      expect(find.byType(UserRowSkeleton), findsNothing);
      expect(find.text('Bob Stone'), findsOneWidget);
      expect(find.text('1 follower'), findsNWidgets(2));
    });
  });

  testWidgets("a list that cannot be read keeps the profile's count", (
    tester,
  ) async {
    final followers = StreamController<List<String>>();
    addTearDown(followers.close);
    friendsRepo = _SlowFriendsRepository(followers.stream);
    await pump(tester, const FollowersPage(uid: 'alice'));
    followers.addError(Exception('permission-denied'));
    await tester.pumpAndSettle();
    expect(find.text('30 followers'), findsOneWidget);
    expect(find.text('No followers yet'), findsNothing);
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  group('The counts on the postcard', () {
    testWidgets('"30 followers" opens her followers', (tester) async {
      await alicesLists();
      await pump(
        tester,
        Scaffold(body: PostcardCounts(profile: users.profiles['alice'])),
      );
      await tester.tap(find.text('30 followers'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowersPage), findsOneWidget);
      expect(find.text('Bob Stone'), findsOneWidget);
      expect(find.text('Dave Miller'), findsNothing);
    });

    testWidgets('"20 following" opens whom she follows', (tester) async {
      await alicesLists();
      await pump(
        tester,
        Scaffold(body: PostcardCounts(profile: users.profiles['alice'])),
      );
      await tester.tap(find.text('20 following'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowersPage), findsOneWidget);
      expect(find.text('Dave Miller'), findsOneWidget);
      expect(find.text('Bob Stone'), findsNothing);
    });
  });
}
