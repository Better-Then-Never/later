import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_notification.dart';
import '../../../core/logging/app_logger.dart';
import '../../../data/models/friend_request.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../friends/friend_actions.dart';
import '../../friends/friends_store.dart';
import '../../users/user_directory.dart';
import '../notification_texts.dart';
import 'notification_leading.dart';
import 'notification_thumbnail.dart';
import 'notification_timestamp.dart';
import 'notification_unread_indicator.dart';

/// One row of a notifications card (Profile v4): who or what it is about,
/// the sentence with the name in bold, the time, the capsule's photo on the
/// right. Unread rows carry a green dot and a green time (no tint: the
/// hairlines stay on white, owner 3 Dec); while selecting, a round check.
class NotificationItem extends StatelessWidget {
  final AppNotification notification;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// The row's place in its card: stamps tilt -4 and +3 degrees in turn.
  final int index;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
    this.index = 0,
  });

  /// Where the hairlines between rows start: past the 44 dp stamp.
  static const hairlineIndent = 16.0 + NotificationLeading.size + 12;

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final thumbnail = n.thumbnailImageUrl;
    final followBack =
        n.type == NotificationType.follow &&
        (n.fromUserId?.isNotEmpty ?? false);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              // While selecting, a round check on the stamp's corner: no
              // row changes size, so nothing jumps (owner, 3 Dec).
              Stack(
                clipBehavior: Clip.none,
                children: [
                  NotificationLeading(
                    notification: n,
                    tilt: index.isEven ? -4 : 3,
                  ),
                  Positioned(
                    right: -6,
                    bottom: -4,
                    child: AppSwap(
                      child: selectionMode
                          ? NotificationSelectCheck(
                              key: const ValueKey('check'),
                              selected: isSelected,
                            )
                          : const SizedBox.square(
                              key: ValueKey('none'),
                              dimension: 24,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Sentence(notification: n),
                    const SizedBox(height: 2),
                    NotificationTimestamp(
                      // Null only while the server timestamp is pending.
                      timestamp: n.timestamp ?? DateTime.now(),
                      unread: !n.isRead,
                    ),
                    // A friend request: answered right here (B6); greyed
                    // while selecting, keeping its place.
                    if (n.type == NotificationType.friendRequest &&
                        n.fromUserId != null)
                      _Quiet(
                        quiet: selectionMode,
                        fade: 0.35,
                        child: _RequestAnswer(from: n.fromUserId!),
                      ),
                    // Asked to be a co-author: answered right here too.
                    if (n.type == NotificationType.coAuthorInvite &&
                        n.capsuleId != null)
                      _Quiet(
                        quiet: selectionMode,
                        fade: 0.35,
                        child: _CoAuthorAnswer(
                          key: ValueKey('ask ${n.capsuleId}'),
                          capsuleId: n.capsuleId!,
                        ),
                      ),
                  ],
                ),
              ),
              // Follow back, the photo, the dot: fade while selecting, in
              // their place.
              _Quiet(
                quiet: selectionMode,
                fade: 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (followBack) ...[
                      const SizedBox(width: 8),
                      _FollowBack(userId: n.fromUserId!),
                    ] else if (thumbnail != null &&
                        thumbnail.isNotEmpty &&
                        !NotificationLeading.showsCapsulePhoto(n)) ...[
                      const SizedBox(width: 12),
                      NotificationThumbnail(
                        thumbnailImage: thumbnail,
                        size: 40,
                      ),
                    ],
                    NotificationUnreadIndicator(isRead: n.isRead),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [child] faded to [fade] and not tappable while [quiet], in its place.
class _Quiet extends StatelessWidget {
  const _Quiet({required this.quiet, required this.fade, required this.child});

  final bool quiet;
  final double fade;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: quiet,
    child: AnimatedOpacity(
      opacity: quiet ? fade : 1,
      duration: AppMotion.of(context, AppMotion.emphasized),
      curve: AppMotion.emphasizedCurve,
      child: child,
    ),
  );
}

/// The sentence in the app's language with the sender's name in bold
/// wherever the language puts it.
class _Sentence extends StatelessWidget {
  const _Sentence({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final sentence = NotificationTexts.sentence(n, l10n: context.l10n);
    // Newer notifications store only the sender's id: their current name.
    final senderId = n.fromUserId;
    final looked = context.select<UserDirectory, String?>(
      (d) => n.fromUserName.isEmpty && senderId != null
          ? d.profile(senderId)?.name
          : null,
    );
    final name = n.fromUserName.isNotEmpty ? n.fromUserName : looked ?? '';
    return RichText(
      textScaler: MediaQuery.textScalerOf(context),
      text: TextSpan(
        style: AppTextStyles.body.copyWith(
          fontSize: 15,
          height: 1.3,
          color: context.palette.textPrimary,
        ),
        children: [
          if (sentence.before.isNotEmpty) TextSpan(text: sentence.before),
          TextSpan(
            text: name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: sentence.after),
        ],
      ),
    );
  }
}

/// "Follow back" on a "started following you" row while this user does not
/// follow them; "Following" once they do from here.
class _FollowBack extends StatefulWidget {
  const _FollowBack({required this.userId});

  final String userId;

  @override
  State<_FollowBack> createState() => _FollowBackState();
}

class _FollowBackState extends State<_FollowBack> {
  bool _followedHere = false;

  Future<void> _follow() async {
    final store = context.read<FriendsStore>();
    if (store.isBusy(widget.userId)) return;
    final failure = await store.follow(widget.userId);
    if (!mounted) return;
    if (failure != null) {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
      return;
    }
    setState(() => _followedHere = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // From the live list of whom this user follows (no lookup per row: a
    // row rebuilt never waits for it).
    final (loaded, following) = context.select<FriendsStore, (bool, bool)>(
      (s) => (s.isFollowingLoaded, s.following.contains(widget.userId)),
    );
    if (_followedHere) {
      return PillV2(
        label: l10n.friendsFollowing,
        kind: PillV2Kind.outline,
        size: PillV2Size.small,
      );
    }
    if (!loaded || following) return const SizedBox.shrink();
    return PillV2(
      label: l10n.notificationsFollowBack,
      kind: PillV2Kind.soft,
      size: PillV2Size.small,
      onTap: _follow,
    );
  }
}

/// Accept or reject a friend request from its notification; afterwards
/// what came of it.
class _RequestAnswer extends StatelessWidget {
  const _RequestAnswer({required this.from});

  final String from;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final relation = context.select<FriendsStore, FriendRelation>(
      (s) => s.relationTo(from),
    );
    final busy = context.select<FriendsStore, bool>((s) => s.isBusy(from));
    if (relation == FriendRelation.friends) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          l10n.notificationsNowFriends,
          style: AppTextStyles.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: context.palette.accentText,
          ),
        ),
      );
    }
    if (relation != FriendRelation.requestReceived) return const SizedBox();
    final actions = FriendActions(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          PillV2(
            label: l10n.friendsAccept,
            size: PillV2Size.small,
            onTap: busy ? null : () => actions.acceptRequest(from),
          ),
          PillV2(
            label: l10n.friendsReject,
            kind: PillV2Kind.outline,
            size: PillV2Size.small,
            onTap: busy ? null : () => actions.rejectRequest(from),
          ),
        ],
      ),
    );
  }
}

/// Yes or no to being a capsule's co-author, from its notification;
/// afterwards what came of it. Until yes, the person is not shown as one
/// anywhere (owner, 12 Dec).
class _CoAuthorAnswer extends StatefulWidget {
  const _CoAuthorAnswer({super.key, required this.capsuleId});

  final String capsuleId;

  @override
  State<_CoAuthorAnswer> createState() => _CoAuthorAnswerState();
}

class _CoAuthorAnswerState extends State<_CoAuthorAnswer> {
  /// Null until it is known.
  CoAuthorAsk? _standing;
  bool _busy = false;

  /// What this person answered here (the line under the row).
  bool? _answered;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    // Whose notifications these are.
    final uid = context.read<FriendsStore>().uid;
    if (uid == null) return;
    final standing = await context.read<CapsuleRepository>().coAuthorAsk(
      widget.capsuleId,
      uid,
    );
    if (mounted) setState(() => _standing = standing);
  }

  Future<void> _answer(bool accept) async {
    // Whose notifications these are.
    final uid = context.read<FriendsStore>().uid;
    if (uid == null || _busy) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await context.read<CapsuleRepository>().answerCoAuthorAsk(
        widget.capsuleId,
        uid,
        accept: accept,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _answered = accept;
        _standing = accept ? CoAuthorAsk.coAuthor : CoAuthorAsk.none;
      });
    } catch (e) {
      AppLogger.warning('Answering a co-author request failed', error: e);
      if (!mounted) return;
      setState(() => _busy = false);
      PopupNotificationService.showError(
        context: context,
        message: l10n.notificationsCoAuthorAnswerFailed,
      );
      // It may be gone or answered elsewhere: show what is true now.
      unawaited(_load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    Widget line(String text, Color color) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: AppTextStyles.body.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
    return AppSwap(
      child: switch (_standing) {
        CoAuthorAsk.asked => Padding(
          key: const ValueKey('asked'),
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PillV2(
                label: l10n.friendsAccept,
                size: PillV2Size.small,
                onTap: _busy ? null : () => _answer(true),
              ),
              PillV2(
                label: l10n.friendsReject,
                kind: PillV2Kind.outline,
                size: PillV2Size.small,
                onTap: _busy ? null : () => _answer(false),
              ),
            ],
          ),
        ),
        CoAuthorAsk.coAuthor => KeyedSubtree(
          key: const ValueKey('yes'),
          child: line(l10n.notificationsCoAuthorAccepted, palette.accentText),
        ),
        CoAuthorAsk.none when _answered == false => KeyedSubtree(
          key: const ValueKey('no'),
          child: line(
            l10n.notificationsCoAuthorDeclined,
            palette.textSecondary,
          ),
        ),
        _ => const SizedBox(key: ValueKey('nothing')),
      },
    );
  }
}
