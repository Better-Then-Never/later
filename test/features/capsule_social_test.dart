import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/shared/widgets/user/user_round_avatar.dart';
import 'package:later/core/errors/app_failure.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/shared/widgets/capsule/capsule_author_row.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/data/models/social.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/features/capsules/social/capsule_comments_sheet.dart';
import 'package:later/features/capsules/social/capsule_detail_dialog.dart';
import 'package:later/features/capsules/social/capsule_sheet.dart';
import 'package:later/features/capsules/social/capsule_social_controller.dart';
import 'package:later/features/history/favorites_store.dart';
import 'package:later/features/history/own_capsules_store.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_repositories.dart';
import '../helpers/capsule_host.dart';
import '../helpers/test_app.dart';
import 'package:later/core/assets/app_assets.dart';
import 'package:later/shared/widgets/drawn_icon.dart';

const _capsule = Capsule(
  id: 'cap',
  ownerId: 'owner',
  title: 'Beach',
  privacy: CapsulePrivacy.public,
  color: CapsuleColor.blue,
);

void main() {
  late FakeSocialRepository social;

  setUp(() => social = FakeSocialRepository());

  CapsuleSocialController open({String uid = 'me', Capsule? capsule}) =>
      CapsuleSocialController(
        capsule: capsule ?? _capsule,
        uid: uid,
        social: social,
      );

  test('a capsule shows its author to others unless they chose not to', () {
    expect(CapsuleAuthorRow.shows(_capsule, 'someone'), _capsule.showAuthor);
    expect(CapsuleAuthorRow.shows(_capsule, _capsule.ownerId), isFalse);
    expect(
      CapsuleAuthorRow.shows(
        const Capsule(
          id: 'cap2',
          ownerId: 'owner',
          title: 'Shy',
          privacy: CapsulePrivacy.public,
          color: CapsuleColor.blue,
          showAuthor: false,
        ),
        'someone',
      ),
      isFalse,
    );
  });

  test('co-authors: insiders always see who made it; others as chosen', () {
    const together = Capsule(
      id: 'cap3',
      ownerId: 'owner',
      title: 'Together',
      privacy: CapsulePrivacy.public,
      color: CapsuleColor.blue,
      showAuthor: false,
      coAuthors: ['ben', 'carl'],
    );
    // A stranger: the author chose not to be shown, so nobody is named.
    expect(CapsuleAuthorRow.shows(together, 'someone'), isFalse);
    expect(CapsuleAuthorRow.coAuthorsShown(together, 'someone'), isEmpty);
    // A co-author sees the owner and the other co-author, never themselves.
    expect(CapsuleAuthorRow.shows(together, 'ben'), isTrue);
    expect(CapsuleAuthorRow.coAuthorsShown(together, 'ben'), ['carl']);
    // The owner sees who made it with them.
    expect(CapsuleAuthorRow.shows(together, 'owner'), isFalse);
    expect(CapsuleAuthorRow.coAuthorsShown(together, 'owner'), ['ben', 'carl']);
    const shown = Capsule(
      id: 'cap4',
      ownerId: 'owner',
      title: 'Together',
      privacy: CapsulePrivacy.public,
      color: CapsuleColor.blue,
      coAuthors: ['ben', 'carl'],
    );
    expect(CapsuleAuthorRow.coAuthorsShown(shown, 'someone'), ['ben', 'carl']);

    // The row of pictures (owner, 4 Dec): everyone who made it is seen,
    // the viewer first.
    expect(CapsuleAuthorRow.peopleShown(together, 'someone'), isEmpty);
    expect(CapsuleAuthorRow.peopleShown(together, 'owner'), [
      'owner',
      'ben',
      'carl',
    ]);
    expect(CapsuleAuthorRow.peopleShown(together, 'carl'), [
      'carl',
      'owner',
      'ben',
    ]);
    expect(CapsuleAuthorRow.peopleShown(shown, 'someone'), [
      'owner',
      'ben',
      'carl',
    ]);
    // Yours alone: nobody to name.
    const alone = Capsule(
      id: 'cap5',
      ownerId: 'owner',
      title: 'Alone',
      privacy: CapsulePrivacy.public,
      color: CapsuleColor.blue,
    );
    expect(CapsuleAuthorRow.peopleShown(alone, 'owner'), isEmpty);
    expect(CapsuleAuthorRow.peopleShown(alone, 'someone'), ['owner']);
  });

  group('CapsuleSocialController', () {
    test('comments load a page at a time, older ones on request', () async {
      social.comments['cap'] = [
        for (var i = 0; i < 250; i++)
          CapsuleComment(
            id: 'c$i',
            capsuleId: 'cap',
            authorId: 'zoe',
            text: '$i',
          ),
      ];
      final c = CapsuleSocialController(
        capsule: _capsule,
        uid: 'me',
        social: social,
        commentPage: 200,
      );
      await pumpEventQueue();
      expect(c.comments.length, 200);
      expect(c.comments.first.id, 'c50', reason: 'the newest 200');
      expect(c.canLoadMoreComments, isTrue);
      c.loadMoreComments();
      expect(c.isLoadingMoreComments, isTrue);
      await pumpEventQueue();
      expect(c.comments.length, 250);
      expect(c.canLoadMoreComments, isFalse);
      expect(c.isLoadingMoreComments, isFalse);
      c.dispose();
    });

    test('a reaction toggles and replaces; counts include everyone', () async {
      social.reactions['cap'] = {
        'a': ReactionType.heart,
        'b': ReactionType.heart,
        'c': ReactionType.fire,
      };
      final c = open();
      await pumpEventQueue();
      expect(c.counts, {ReactionType.heart: 2, ReactionType.fire: 1});
      expect(c.myReaction, isNull);

      expect(await c.react(ReactionType.heart), isNull);
      await pumpEventQueue();
      expect(c.myReaction, ReactionType.heart);
      expect(c.counts[ReactionType.heart], 3);

      await c.react(ReactionType.wow);
      await pumpEventQueue();
      expect(c.myReaction, ReactionType.wow);
      expect(c.counts[ReactionType.heart], 2);
      expect(c.counts[ReactionType.wow], 1);

      await c.react(ReactionType.wow);
      await pumpEventQueue();
      expect(c.myReaction, isNull, reason: 'the same reaction removes it');
      expect(social.reactions['cap']!.containsKey('me'), isFalse);
      c.dispose();
    });

    test('a failed reaction rolls back and reports', () async {
      final c = open();
      await pumpEventQueue();
      social.failWrites = true;
      final failure = await c.react(ReactionType.clap);
      expect(failure, isA<AppFailure>());
      expect(c.myReaction, isNull);
      c.dispose();
    });

    test('comments: replies follow their comment; one level', () async {
      final c = open();
      await pumpEventQueue();
      await c.addComment('first');
      await c.addComment('second');
      await pumpEventQueue();
      final first = c.comments.first;
      await c.addComment('re: first', replyTo: first.id);
      await pumpEventQueue();
      expect(c.thread.map((x) => x.text), ['first', 're: first', 'second']);
      expect(c.commentCount, 3);
      expect(await c.addComment('   '), isNull, reason: 'blank: nothing sent');
      expect(
        await c.addComment('x' * 501),
        isA<ValidationFailure>(),
        reason: 'the rules accept 500 characters',
      );
      c.dispose();
    });

    test('authors and the capsule owner may delete', () async {
      final mine = open();
      final owner = open(uid: 'owner');
      await mine.addComment('hi');
      await pumpEventQueue();
      final comment = mine.comments.single;
      expect(mine.canDelete(comment), isTrue);
      expect(owner.canDelete(comment), isTrue);
      expect(open(uid: 'stranger').canDelete(comment), isFalse);
      expect(await owner.deleteComment(comment), isNull);
      await pumpEventQueue();
      expect(mine.comments, isEmpty);
      mine.dispose();
      owner.dispose();
    });

    test('a report records what and why', () async {
      final c = open();
      await c.report(
        target: ReportTarget.capsule,
        targetPath: 'capsules/cap',
        reason: ReportReason.spam,
      );
      expect(social.reports.single['reason'], ReportReason.spam);
      c.dispose();
    });
  });

  group('widgets', () {
    Finder inComments(String text) => find.descendant(
      of: find.byType(CapsuleCommentsSheet),
      matching: find.text(text),
    );

    testWidgets('opened from a comment notification, the thread opens too', (
      tester,
    ) async {
      social.comments['cap'] = [
        const CapsuleComment(
          id: 'c1',
          capsuleId: 'cap',
          authorId: 'zoe',
          text: 'Lovely place',
        ),
      ];
      await tester.pumpWidget(
        capsuleHost(
          social: social,
          people: const [UserProfile(uid: 'zoe', name: 'Zoe', username: 'zoe')],
          child: testApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => CapsuleDetailDialog.show(
                  context,
                  _capsule,
                  openComments: true,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CapsuleCommentsSheet), findsOneWidget);
      expect(inComments('Lovely place'), findsOneWidget);
      // Someone else's open capsule counts for "Curious" (B7).
      expect(social.viewed, ['me/cap']);
    });

    Widget sheet(CapsuleSocialController c) => capsuleHost(
      social: social,
      people: const [
        UserProfile(uid: 'me', name: 'Me', username: 'me'),
        UserProfile(uid: 'zoe', name: 'Zoe', username: 'zoe'),
        UserProfile(uid: 'owner', name: 'Olga', username: 'olga'),
      ],
      child: testApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: CapsuleSheet(capsule: _capsule, controller: c),
          ),
        ),
      ),
    );

    testWidgets('the dots: mine is kept or deleted, theirs reported or blocked '
        '(12 Dec)', (tester) async {
      const people = [
        UserProfile(uid: 'me', name: 'Me', username: 'me'),
        UserProfile(uid: 'owner', name: 'Olga Stone', username: 'olga'),
      ];
      const mine = Capsule(
        id: 'mine',
        ownerId: 'me',
        title: 'Mine',
        privacy: CapsulePrivacy.public,
        color: CapsuleColor.blue,
        location: GeoPosition(52.2, 21),
        imageUrl: 'https://img',
      );
      const theirs = Capsule(
        id: 'theirs',
        ownerId: 'owner',
        title: 'Theirs',
        privacy: CapsulePrivacy.public,
        color: CapsuleColor.blue,
        location: GeoPosition(52.2, 21),
        imageUrl: 'https://img',
      );
      final repo = FakeCapsuleRepository()..own = [mine];
      final own = OwnCapsulesStore(repo)..attach('me');
      final favorites = FavoritesStore(FakeUserRepository()..put(people.first))
        ..attach('me');
      addTearDown(own.dispose);
      addTearDown(favorites.dispose);
      var onMap = 0;
      // The photo's loading shimmer never rests: pump by hand.
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: own),
            ChangeNotifierProvider.value(value: favorites),
          ],
          child: capsuleHost(
            social: social,
            people: people,
            child: testApp(home: const Scaffold(body: Text('home'))),
          ),
        ),
      );
      // The sheet on its own route, as in the app.
      Future<void> open(Capsule capsule, {bool fromMap = false}) async {
        unawaited(
          Navigator.of(tester.element(find.text('home'))).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: CapsuleSheet(
                    capsule: capsule,
                    controller: capsule.ownerId == 'me'
                        ? null
                        : CapsuleSocialController(
                            capsule: capsule,
                            uid: 'me',
                            social: social,
                          ),
                    onPlaceTap: () => onMap++,
                    fromMap: fromMap,
                  ),
                ),
              ),
            ),
          ),
        );
        await settle();
      }

      Future<void> dots() async {
        await tester.tap(find.bySemanticsLabel('More'));
        await settle();
      }

      await open(mine);
      await dots();
      expect(find.text('Add to favorites'), findsOneWidget);
      expect(find.text('Show on the map'), findsOneWidget);
      expect(find.text('Delete capsule'), findsOneWidget);
      expect(find.text('Report capsule'), findsNothing);
      await tester.tap(find.text('Add to favorites'));
      await settle();
      expect(favorites.isFavorite('mine'), isTrue);
      // The toast that says so goes away.
      await tester.pump(const Duration(seconds: 6));
      await settle();
      await dots();
      expect(find.text('Remove from favorites'), findsOneWidget);
      await tester.tap(find.text('Delete capsule'));
      await settle();
      expect(repo.deleted, isEmpty, reason: 'asks first');
      await tester.tap(find.text('Delete').last);
      await settle();
      expect(repo.deleted, ['mine']);
      expect(find.byType(CapsuleSheet), findsNothing, reason: 'closed');

      // Someone else's, opened from the map: no way back to the map here.
      await open(theirs, fromMap: true);
      await dots();
      expect(find.text('Show on the map'), findsNothing);
      expect(find.text('Add to favorites'), findsNothing);
      expect(find.text('Delete capsule'), findsNothing);
      expect(find.text('Report capsule'), findsOneWidget);
      expect(find.text('Block Olga'), findsOneWidget);
      expect(onMap, 0);
    });

    testWidgets('an opened capsule names everyone who made it (4 Dec)', (
      tester,
    ) async {
      const people = [
        UserProfile(uid: 'me', name: 'Me', username: 'me'),
        UserProfile(uid: 'zoe', name: 'Zoe', username: 'zoe'),
        UserProfile(uid: 'owner', name: 'Olga', username: 'olga'),
      ];
      Widget opened(Capsule capsule) => capsuleHost(
        social: social,
        people: people,
        child: testApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: CapsuleSheet(capsule: capsule),
            ),
          ),
        ),
      );
      // Mine, made with Zoe: both of us, not only me.
      await tester.pumpWidget(
        opened(
          const Capsule(
            id: 'mine',
            ownerId: 'me',
            title: 'Ours',
            privacy: CapsulePrivacy.friends,
            color: CapsuleColor.blue,
            coAuthors: ['zoe'],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('You with Zoe', findRichText: true), findsOneWidget);
      expect(find.byType(UserRoundAvatar), findsNWidgets(2));
      // Olga's, made with me and Zoe.
      await tester.pumpWidget(
        opened(
          const Capsule(
            id: 'theirs',
            ownerId: 'owner',
            title: 'Theirs',
            privacy: CapsulePrivacy.friends,
            color: CapsuleColor.blue,
            coAuthors: ['me', 'zoe'],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('You with Olga, Zoe', findRichText: true),
        findsOneWidget,
      );
      expect(find.byType(UserRoundAvatar), findsNWidgets(3));
    });

    testWidgets('the sheet reacts and opens the comments', (tester) async {
      social.comments['cap'] = [
        const CapsuleComment(
          id: 'c1',
          capsuleId: 'cap',
          authorId: 'zoe',
          text: 'Lovely place',
        ),
      ];
      final c = open();
      await tester.pumpWidget(sheet(c));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Comments · 1'), findsOneWidget);
      expect(find.text('Reply to Olga'), findsOneWidget);
      // The newest comment shows under the reactions.
      expect(find.text('Lovely place'), findsOneWidget);

      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is DrawnIcon && w.asset == AppIcons.drawnReactionFire,
        ),
      );
      await tester.pumpAndSettle();
      expect(social.reactions['cap']!['me'], ReactionType.fire);
      expect(find.text('1'), findsOneWidget, reason: 'the count by the fire');

      await tester.tap(find.text('Comments · 1'));
      await tester.pumpAndSettle();
      expect(find.byType(CapsuleCommentsSheet), findsOneWidget);
      expect(inComments('Lovely place'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Thanks!');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(social.comments['cap']!.last.text, 'Thanks!');
      expect(inComments('Thanks!'), findsOneWidget);
      c.dispose();
    });

    testWidgets('comments: the author is marked; a long press offers a menu', (
      tester,
    ) async {
      social.comments['cap'] = [
        const CapsuleComment(
          id: 'c1',
          capsuleId: 'cap',
          authorId: 'zoe',
          text: 'Lovely place',
        ),
        const CapsuleComment(
          id: 'c2',
          capsuleId: 'cap',
          authorId: 'owner',
          text: 'Thank you',
          replyTo: 'c1',
        ),
      ];
      final c = open();
      await tester.pumpWidget(sheet(c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comments · 2'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The reply is folded under its comment until asked for.
      expect(inComments('Thank you'), findsNothing);
      await tester.tap(find.text('See 1 reply'));
      await tester.pumpAndSettle();
      expect(inComments('Thank you'), findsOneWidget);
      expect(find.text('· Author'), findsOneWidget, reason: "Olga's reply");
      expect(find.text('Hide'), findsOneWidget);

      // A tap on a writer's name or picture opens their profile.
      final opened = <String>[];
      final router = CapsuleCommentsSheet.openProfile;
      CapsuleCommentsSheet.openProfile = (_, uid) async => opened.add(uid);
      addTearDown(() => CapsuleCommentsSheet.openProfile = router);
      await tester.tap(inComments('Zoe'));
      await tester.tap(
        find
            .descendant(
              of: find.byType(CapsuleCommentsSheet),
              matching: find.byType(UserRoundAvatar),
            )
            .first,
      );
      expect(opened, ['zoe', 'zoe']);

      // One comment does not slide about: there is nothing to scroll.
      final list = find.descendant(
        of: find.byType(CapsuleCommentsSheet),
        matching: find.byType(Scrollable),
      );
      final at = tester.getTopLeft(inComments('Lovely place'));
      await tester.drag(list.first, const Offset(0, -80));
      await tester.pump();
      expect(tester.getTopLeft(inComments('Lovely place')), at);
      await tester.pumpAndSettle();

      await tester.longPress(inComments('Lovely place'));
      await tester.pumpAndSettle();
      expect(find.text('Copy text'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget, reason: "Zoe's comment");
      expect(find.text('Delete comment'), findsNothing);

      // Reply keeps the same field, which names who the answer is for; a
      // tap on the dimmed list calls it off.
      await tester.tap(find.text('Reply').last);
      await tester.pumpAndSettle();
      expect(find.text('Replying to Zoe'), findsOneWidget);
      await tester.tap(inComments('Lovely place'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Replying to Zoe'), findsNothing);
      expect(find.text('Add a comment...'), findsOneWidget);

      // An answer to a reply joins the thread and says whose it answers.
      await tester.tap(find.text('Reply').last);
      await tester.pumpAndSettle();
      expect(find.text('Replying to Olga'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Any time');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final sent = social.comments['cap']!.last;
      expect(sent.replyTo, 'c1');
      expect(sent.replyToAuthorId, 'owner');
      expect(inComments('Any time'), findsOneWidget);
      expect(find.text('Olga'), findsWidgets, reason: 'You ▸ Olga');
      c.dispose();
    });

    testWidgets('no comments yet: the hint names the author', (tester) async {
      final c = open();
      await tester.pumpWidget(sheet(c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comment'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Olga'), findsWidgets);
      c.dispose();
    });

    testWidgets('no comments, no reactions: what the author allowed', (
      tester,
    ) async {
      const closed = Capsule(
        id: 'cap',
        ownerId: 'owner',
        title: 'Quiet',
        privacy: CapsulePrivacy.private,
        color: CapsuleColor.red,
        allowComments: false,
        allowReactions: false,
      );
      expect(CapsuleSheet.showsAnything(closed), isFalse);
      // A public one can still be shared as a link.
      const public = Capsule(
        id: 'cap',
        ownerId: 'owner',
        title: 'Quiet',
        privacy: CapsulePrivacy.public,
        color: CapsuleColor.red,
        allowComments: false,
        allowReactions: false,
      );
      expect(CapsuleSheet.showsAnything(public), isTrue);
      expect(CapsuleSheet.shareable(public), isTrue);
    });
  });
}
