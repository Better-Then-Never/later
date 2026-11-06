// C-01: a chat with one person leads to their profile, from the header's
// stamp and name and from View profile in the chat menu.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/models/user_settings.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/data/services/profile_image_cache.dart';
import 'package:later/features/friends/friends_store.dart';
import 'package:later/features/friends/pages/add_friend_profile_page.dart';
import 'package:later/features/friends/pages/your_friend_profile_page.dart';
import 'package:later/features/messages/chat_controller.dart';
import 'package:later/features/messages/chats_store.dart';
import 'package:later/features/messages/widgets/chat_header.dart';
import 'package:later/features/messages/widgets/chat_options_sheet.dart';
import 'package:later/features/settings/settings_store.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('the header: the stamp and the name open the profile', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: ChatHeader(
            avatar: (radius) => SizedBox.square(
              dimension: radius * 2,
              child: const Text('stamp'),
            ),
            title: 'Bob Stone',
            subtitle: null,
            onMenu: () {},
            onProfile: () => opened++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bob Stone'));
    expect(opened, 1);
    await tester.tap(find.text('stamp'));
    expect(opened, 2);
    expect(find.bySemanticsLabel('Chat options'), findsOneWidget);
  });

  group('View profile in the chat menu', () {
    late FakeUserRepository users;
    late FriendsStore friends;
    late ChatsStore chats;
    late SettingsStore settings;

    setUp(() async {
      users = FakeUserRepository()
        ..put(
          const UserProfile(
            uid: 'me',
            name: 'Me',
            username: 'me',
            friends: ['bob'],
          ),
        )
        ..put(
          const UserProfile(
            uid: 'bob',
            name: 'Bob Stone',
            username: 'bobstone',
            showAchievements: false,
          ),
        )
        ..put(
          const UserProfile(
            uid: 'leo',
            name: 'Leo Pardo',
            username: 'leop',
            showAchievements: false,
          ),
        );
      friends = FriendsStore(
        friends: FakeFriendsRepository(),
        users: users,
        notifications: FakeNotificationRepository(),
      )..attach('me');
      chats = ChatsStore(FakeChatRepository())..attach('me');
      final settingsRepo = FakeSettingsRepository()
        ..docs['me'] = const UserSettings();
      settings = SettingsStore(settingsRepo, utcOffsetMinutes: () => 0)
        ..attach('me');
      await pumpEventQueue();
    });

    tearDown(() {
      friends.dispose();
      chats.dispose();
      settings.dispose();
    });

    Future<void> open(WidgetTester tester, String friendUid) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ChatController(
        friendUid: friendUid,
        chats: chats,
        friends: friends,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: friends),
            ChangeNotifierProvider.value(value: settings),
            Provider<UserRepository>.value(value: users),
            Provider<CapsuleRepository>.value(value: FakeCapsuleRepository()),
            Provider<SocialRepository>.value(value: FakeSocialRepository()),
            ChangeNotifierProvider(create: (_) => UserDirectory(users)),
            ChangeNotifierProvider(
              create: (_) => ProfileImageCache(FakeImageStorageRepository()),
            ),
          ],
          child: testApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => ChatOptionsSheet.show(context, controller),
                child: const Text('menu'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('menu'));
      await tester.pumpAndSettle();
    }

    testWidgets("first in the menu; a friend's page for a friend", (
      tester,
    ) async {
      await open(tester, 'bob');
      expect(find.text('View profile'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('View profile')).dy,
        lessThan(tester.getTopLeft(find.text('Search')).dy),
      );
      await tester.tap(find.text('View profile'));
      await tester.pumpAndSettle();
      expect(find.byType(YourFriendProfilePage), findsOneWidget);
      expect(find.text('Bob Stone'), findsWidgets);
    });

    testWidgets('the add-friend page for someone who is not a friend', (
      tester,
    ) async {
      await open(tester, 'leo');
      await tester.tap(find.text('View profile'));
      await tester.pumpAndSettle();
      expect(find.byType(AddFriendProfilePage), findsOneWidget);
      expect(find.text('Add friend'), findsOneWidget);
    });
  });
}
