import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/app_segmented_tabs.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/motion/app_tab_pager.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/user/user_list_tile.dart';
import '../../../shared/widgets/user/user_row_skeleton.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../../shared/widgets/v2/empty_state_v2.dart';
import '../../users/user_directory.dart';
import '../friends_store.dart';
import '../widgets/friend_stamp.dart';

/// Who follows a person and whom they follow (P-09, Figma page 15
/// `7216:10676`): the two counts as tabs in the header card, a card of
/// people with Follow or Following on each row, the count under it. Both
/// lists are open to everyone who opens the profile (owner, 6 Nov).
class FollowersPage extends StatefulWidget {
  const FollowersPage({super.key, required this.uid, this.following = false});

  /// Whose lists.
  final String uid;

  /// Opens on the Following tab.
  final bool following;

  @override
  State<FollowersPage> createState() => _FollowersPageState();
}

class _FollowersPageState extends State<FollowersPage> {
  late bool _showFollowing = widget.following;

  /// Where the tabs' pages are, in tabs: their pill follows.
  late final _position = ValueNotifier<double>(_showFollowing ? 1 : 0);

  final List<StreamSubscription<Object?>> _subs = [];

  /// Null until the list arrives.
  List<String>? _followers;
  List<String>? _following;

  /// A list could not be read (offline, or refused): the profile's counts
  /// stay on the tabs and the page says so instead of "nobody".
  bool _followersFailed = false;
  bool _followingFailed = false;

  /// Skeleton rows while nothing is known yet (the design shows eight).
  static const _skeletonRows = 8;

  @override
  void initState() {
    super.initState();
    final friends = context.read<FriendsRepository>();
    _subs
      ..add(
        _listen(
          friends.watchFollowers(widget.uid),
          (ids) => _followers = ids,
          () => _followersFailed = true,
        ),
      )
      ..add(
        _listen(
          friends.watchFollowing(widget.uid),
          (ids) => _following = ids,
          () => _followingFailed = true,
        ),
      );
  }

  /// A list that cannot be read says so rather than loading for good.
  StreamSubscription<List<String>> _listen(
    Stream<List<String>> stream,
    void Function(List<String> ids) keep,
    void Function() failed,
  ) => stream.listen(
    (ids) => setState(() => keep(ids)),
    onError: (Object e, StackTrace st) {
      AppLogger.warning('Follow list failed', error: e, stackTrace: st);
      setState(() {
        keep(const []);
        failed();
      });
    },
  );

  @override
  void dispose() {
    _position.dispose();
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    PopupNotificationService.hide();
    super.dispose();
  }

  Future<void> _toggleFollow(String uid, {required bool following}) async {
    final store = context.read<FriendsStore>();
    final failure = following
        ? await store.unfollow(uid)
        : await store.follow(uid);
    if (failure == null || !mounted) return;
    PopupNotificationService.showError(
      context: context,
      message: failure.message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final store = context.watch<FriendsStore>();
    final directory = context.watch<UserDirectory>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final profile = directory.profile(widget.uid);
    final indent = PersonRowV2.indentFor(44);

    // One tab's list: both are built, side by side (`AppTabPager`).
    Widget tab(bool showFollowing) {
      final ids = showFollowing ? _following : _followers;
      final loading =
          ids == null ||
          ids.any((uid) {
            directory.profile(uid);
            return !directory.isResolved(uid);
          });

      Widget body;
      if (loading) {
        final rows = ids?.length.clamp(1, _skeletonRows) ?? _skeletonRows;
        body = CardV2Rows(
          indent: indent,
          children: [
            for (var i = 0; i < rows; i++)
              UserRowSkeleton(screenWidth: screenWidth),
          ],
        );
      } else if (showFollowing ? _followingFailed : _followersFailed) {
        body = Padding(
          padding: const EdgeInsets.only(top: 24),
          child: EmptyStateV2(
            iconPath: AppIcons.profileMyFriends,
            title: l10n.commonErrorGeneric,
          ),
        );
      } else if (ids.isEmpty) {
        final own = widget.uid == store.uid;
        body = Padding(
          padding: const EdgeInsets.only(top: 24),
          child: EmptyStateV2(
            iconPath: AppIcons.profileMyFriends,
            title: showFollowing
                ? l10n.followingEmptyTitle
                : l10n.followersEmptyTitle,
            hint: switch ((showFollowing, own)) {
              (true, true) => l10n.followingEmptyHint,
              (true, false) => l10n.followingEmptyHintOther,
              (false, true) => l10n.followersEmptyHint,
              (false, false) => l10n.followersEmptyHintOther,
            },
          ),
        );
      } else {
        body = Column(
          children: [
            CardV2Rows(
              indent: indent,
              children: [
                for (final uid in ids) _row(store, directory, uid, screenWidth),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                showFollowing
                    ? l10n.profileFollowing(ids.length)
                    : l10n.profileFollowers(ids.length),
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  fontSize: 14,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
        );
      }
      return ListView(
        clipBehavior: Clip.none,
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          24 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [body],
      );
    }

    return Scaffold(
      backgroundColor: palette.background,
      body: Column(
        children: [
          PageHeaderV2(
            title:
                profile?.name ??
                (directory.isResolved(widget.uid)
                    ? l10n.commonUnknownUser
                    : ''),
            onBack: () => Navigator.of(context).maybePop(),
            backLabel: l10n.commonBack,
            // The lists' own counts once they are in, the profile's before.
            bottom: AppSegmentedTabs(
              position: _position,
              labels: [
                l10n.profileFollowers(
                  (_followersFailed ? null : _followers?.length) ??
                      profile?.followerCount ??
                      0,
                ),
                l10n.profileFollowing(
                  (_followingFailed ? null : _following?.length) ??
                      profile?.followingCount ??
                      0,
                ),
              ],
              selected: _showFollowing ? 1 : 0,
              onChanged: (i) => setState(() => _showFollowing = i == 1),
            ),
          ),
          ExpandedUnderHeader(
            child: AppTabPager(
              position: _position,
              index: _showFollowing ? 1 : 0,
              count: 2,
              onChanged: (i) => setState(() => _showFollowing = i == 1),
              builder: (context, i) => tab(i == 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    FriendsStore store,
    UserDirectory directory,
    String uid,
    double screenWidth,
  ) {
    final l10n = context.l10n;
    final profile = directory.profile(uid);
    final own = uid == store.uid;
    final following = store.following.contains(uid);
    return UserListTile(
      key: ValueKey(uid),
      uid: uid,
      name: profile?.name ?? l10n.commonUnknownUser,
      username: profile?.username ?? l10n.commonUnknownUsername,
      screenWidth: screenWidth,
      onTap: own
          ? null
          : () => store.friendIds.contains(uid)
                ? AppRoutes.toFriendProfile(context, uid)
                : AppRoutes.toAddFriendProfile(context, uid),
      // Follow is the action (solid), Following the state (outlined).
      trailing: own
          ? null
          : PillV2(
              label: following ? l10n.friendsFollowing : l10n.friendsFollow,
              kind: following ? PillV2Kind.outline : PillV2Kind.solid,
              size: PillV2Size.small,
              onTap: store.isBusy(uid)
                  ? null
                  : () => _toggleFollow(uid, following: following),
            ),
    );
  }
}
