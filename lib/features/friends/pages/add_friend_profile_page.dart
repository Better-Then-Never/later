import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/friend_request.dart';
import '../../../data/models/user_profile.dart';
import '../../../shared/widgets/options_menu.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/user/user_background_image.dart';
import '../../../shared/widgets/user/user_stamp.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../achievements/achievements_view.dart';
import '../../profile/postcard/postcard_scaffold.dart';
import '../../profile/postcard/profile_postcard.dart';
import '../../profile/postcard/user_postcard.dart';
import '../../profile/share/sharing_service.dart';
import '../../users/user_directory.dart';
import '../friend_actions.dart';
import '../friends_store.dart';
import '../widgets/block_user.dart';
import '../widgets/report_user.dart';

/// The profile of someone who is not (yet) a friend (Figma page 15,
/// `7212:1605`): their postcard, then Add friend and Follow side by side
/// (Requested, or Accept and Not now, as the request stands), the friends
/// in common and their achievements. Live from [FriendsStore].
///
/// Their capsules are left out: the repository lists someone's public and
/// friends-only capsules in one call, which the rules refuse for a stranger.
class AddFriendProfilePage extends StatefulWidget {
  final String userId;

  const AddFriendProfilePage({super.key, required this.userId});

  @override
  State<AddFriendProfilePage> createState() => _AddFriendProfilePageState();
}

class _AddFriendProfilePageState extends State<AddFriendProfilePage> {
  bool _isFollowing = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFollowStatus();
  }

  @override
  void dispose() {
    PopupNotificationService.hide();
    super.dispose();
  }

  Future<void> _checkFollowStatus() async {
    final isFollowing = await context.read<FriendsStore>().isFollowing(
      widget.userId,
    );
    if (mounted) {
      setState(() {
        _isFollowing = isFollowing;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFollow() async {
    final store = context.read<FriendsStore>();
    final wasFollowing = _isFollowing;
    setState(() => _isLoading = true);

    final failure = wasFollowing
        ? await store.unfollow(widget.userId)
        : await store.follow(widget.userId);
    if (!mounted) return;

    setState(() {
      if (failure == null) _isFollowing = !wasFollowing;
      _isLoading = false;
    });
    if (failure != null) {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    } else {
      PopupNotificationService.showSuccess(
        context: context,
        message: wasFollowing
            ? context.l10n.friendsUnfollowed
            : context.l10n.friendsFollowed,
      );
    }
  }

  void _onMainButton(FriendRelation relation, FriendActions actions) {
    switch (relation) {
      case FriendRelation.self:
        PopupNotificationService.showInfo(
          context: context,
          message: context.l10n.friendsThisIsYou,
        );
      case FriendRelation.friends:
        AppRoutes.toFriendProfile(context, widget.userId);
      case FriendRelation.requestSent:
        actions.cancelRequest(widget.userId);
      case FriendRelation.requestReceived:
        actions.acceptRequest(widget.userId);
      case FriendRelation.none:
        actions.sendRequest(widget.userId);
    }
  }

  /// Report or block someone who is not a friend (strangers can still send
  /// requests and appear on public capsules).
  Future<void> _options() async {
    final l10n = context.l10n;
    final choice = await showCenteredSheet<String>(
      context,
      OptionsMenu(
        children: [
          OptionsMenuItem(
            text: l10n.friendsReport,
            textColor: AppColors.danger,
            isFirst: true,
            onPressed: () => Navigator.of(context).pop('report'),
          ),
          const OptionsMenuDivider(),
          OptionsMenuItem(
            text: l10n.friendsBlock,
            textColor: AppColors.danger,
            isLast: true,
            onPressed: () => Navigator.of(context).pop('block'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'report':
        await reportUser(context, widget.userId);
      case 'block':
        await confirmBlockUser(context, widget.userId);
    }
  }

  /// The two pills under the postcard: the main one for where the
  /// friendship stands, and Follow (Accept and Not now for a request
  /// received; only the main one on the user's own profile). Still while
  /// an action runs.
  Widget _buttons(FriendRelation relation, bool busy, FriendActions actions) {
    final l10n = context.l10n;
    if (relation == FriendRelation.requestReceived) {
      return Row(
        children: [
          Expanded(
            child: PillV2(
              label: l10n.friendsAccept,
              onTap: busy ? null : () => _onMainButton(relation, actions),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PillV2(
              label: l10n.friendsNotNow,
              kind: PillV2Kind.outline,
              onTap: busy ? null : () => actions.rejectRequest(widget.userId),
            ),
          ),
        ],
      );
    }
    final (label, kind) = switch (relation) {
      FriendRelation.requestSent => (l10n.friendsRequested, PillV2Kind.outline),
      FriendRelation.friends => (l10n.friendsViewProfile, PillV2Kind.solid),
      FriendRelation.self => (l10n.friendsMyProfile, PillV2Kind.solid),
      _ => (l10n.friendsAdd, PillV2Kind.solid),
    };
    return Row(
      children: [
        Expanded(
          child: PillV2(
            label: label,
            kind: kind,
            onTap: busy ? null : () => _onMainButton(relation, actions),
          ),
        ),
        if (relation != FriendRelation.self) ...[
          const SizedBox(width: 8),
          Expanded(
            child: PillV2(
              label: _isFollowing ? l10n.friendsFollowing : l10n.friendsFollow,
              kind: _isFollowing ? PillV2Kind.solid : PillV2Kind.outline,
              onTap: _isLoading ? null : _toggleFollow,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.userId;
    final l10n = context.l10n;
    final profile = context.select<UserDirectory, UserProfile?>(
      (d) => d.profile(userId),
    );
    final relation = context.select<FriendsStore, FriendRelation>(
      (s) => s.relationTo(userId),
    );
    final busy = context.select<FriendsStore, bool>((s) => s.isBusy(userId));
    final myFriends = context.select<FriendsStore, Set<String>>(
      (s) => s.friendIds,
    );
    final actions = FriendActions(context);
    // Friends in common, by their first names (the ones known so far).
    final mutual = [
      for (final uid in profile?.friends ?? const <String>[])
        if (myFriends.contains(uid)) uid,
    ];
    final mutualNames = context.select<UserDirectory, String>(
      (d) => [
        for (final uid in mutual)
          if (d.profile(uid)?.name.trim() case final name? when name.isNotEmpty)
            name.split(RegExp(r'\s+')).first,
      ].join(', '),
    );

    return PostcardScaffold(
      postcard: (context, open) => UserPostcard(userId: userId, open: open),
      strip: ProfilePhotoStrip(
        cover: UserBackgroundImage(userId: userId),
        stamp: UserStamp(userId: userId, size: 56, tilt: -4),
        name: profile?.name ?? '',
        username: profile?.username ?? '',
        leading: const SizedBox(width: 40),
      ),
      leading: PostcardIconButton(
        asset: AppIcons.goBackCircle,
        label: l10n.commonBack,
        onTap: () => Navigator.pop(context),
      ),
      buttons: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PostcardIconButton(
            asset: AppIcons.share,
            label: l10n.friendsShareProfile,
            onTap: () => SharingService.shareUserProfile(
              context: context,
              userId: userId,
            ),
          ),
          if (relation != FriendRelation.self)
            PostcardIconButton(
              asset: AppIcons.openMenu,
              label: MaterialLocalizations.of(context).showMenuTooltip,
              onTap: _options,
            ),
        ],
      ),
      body: [
        const SizedBox(height: 16),
        _buttons(relation, busy, actions),
        if (mutualNames.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l10n.profileMutualFriendsNames(mutual.length, mutualNames),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontSize: 13,
                color: context.palette.textSecondary,
              ),
            ),
          ),
        // Shown when they share them (Settings > Privacy).
        if (FeatureFlags.achievements &&
            profile != null &&
            profile.showAchievements) ...[
          SectionTitleV2(l10n.achievementsTitle),
          AchievementsPanel(profile: profile),
        ],
      ],
    );
  }
}
