import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/user/verified_name.dart';
import '../../profile/share/sharing_service.dart';
import '../../settings/settings_store.dart';
import '../../users/user_directory.dart';
import '../friends_store.dart';
import '../pinned_friends_controller.dart';
import 'block_user.dart';
import 'friend_stamp.dart';
import 'pin_friends_sheet.dart';
import 'remove_friend.dart';
import 'report_user.dart';

/// What a row of the friend's menu asks for; done after the sheet closed,
/// with the page's context.
enum _FriendMenu { pin, share, remove, block, report }

/// A friend's menu (Figma page 14, `7189:1113`): their stamp and name, then
/// Pin to my profile, Share their card, notifications about their capsules
/// (following), Remove friend, and Block and Report in red.
///
/// The app keeps no date for a friendship and has no per-person mute, so
/// "Friends since" and "Mute notifications" from the design are left out;
/// following is the app's switch for a friend's notifications.
class FriendOptionsModal extends StatefulWidget {
  final String friendUid;

  const FriendOptionsModal({super.key, required this.friendUid});

  /// Opens the menu. [leavePage]: removing the friend also leaves the page
  /// (their profile); false where the page lists all friends.
  static Future<void> show(
    BuildContext context,
    String friendUid, {
    bool leavePage = true,
  }) async {
    final choice = await showEdgeSheet<_FriendMenu>(
      context,
      (_) => FriendOptionsModal(friendUid: friendUid),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _FriendMenu.pin:
        final pins = PinnedFriendsController(
          friends: context.read<FriendsStore>(),
          settings: context.read<SettingsStore>(),
        );
        await togglePinnedFriend(context, pins, friendUid);
        pins.dispose();
      case _FriendMenu.share:
        await SharingService.shareUserProfile(
          context: context,
          userId: friendUid,
        );
      case _FriendMenu.remove:
        await confirmRemoveFriend(context, friendUid, leavePage: leavePage);
      case _FriendMenu.block:
        await confirmBlockUser(context, friendUid);
      case _FriendMenu.report:
        await reportUser(context, friendUid);
    }
  }

  @override
  State<FriendOptionsModal> createState() => _FriendOptionsModalState();
}

class _FriendOptionsModalState extends State<FriendOptionsModal> {
  bool _isFollowing = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFollowStatus();
  }

  Future<void> _checkFollowStatus() async {
    final isFollowing = await context.read<FriendsStore>().isFollowing(
      widget.friendUid,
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
        ? await store.unfollow(widget.friendUid)
        : await store.follow(widget.friendUid);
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

  void _close(_FriendMenu choice) => Navigator.pop(context, choice);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final uid = widget.friendUid;
    final profile = context.select<UserDirectory, ({String name, String user})>(
      (d) => (
        name: d.profile(uid)?.name ?? l10n.commonUnknownUser,
        user: d.profile(uid)?.username ?? l10n.commonUnknownUsername,
      ),
    );
    final first = profile.name.trim().split(RegExp(r'\s+')).first;
    final pinned = context.select<SettingsStore, bool>(
      (s) => s.pinnedFriends.contains(uid),
    );
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: SheetHandle.v2()),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    FriendStamp(userId: uid, size: 44),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VerifiedName(
                            uid: uid,
                            name: profile.name,
                            style: AppTextStyles.body.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                          Text(
                            '@${profile.user}',
                            style: AppTextStyles.body.copyWith(
                              fontSize: 13,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _MenuRow(
                leading: Image.asset(
                  AppIcons.capsulePinColor,
                  width: 26,
                  height: 26,
                ),
                title: pinned
                    ? l10n.friendsUnpinFromProfile
                    : l10n.friendsPinToProfile,
                onTap: () => _close(_FriendMenu.pin),
              ),
              _MenuRow(
                leading: Image.asset(
                  AppIcons.shareBlack,
                  width: 24,
                  height: 24,
                  color: palette.icon,
                ),
                title: l10n.friendsShareTheirCard(first),
                onTap: () => _close(_FriendMenu.share),
              ),
              _MenuRow(
                leading: _Bell(ringing: _isFollowing),
                title: l10n.friendsFollowRow(first),
                onTap: _isLoading ? null : _toggleFollow,
                trailing: _isLoading
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          color: palette.icon,
                          strokeWidth: 2,
                        ),
                      )
                    : AppSwitch(
                        value: _isFollowing,
                        compact: true,
                        onChanged: (_) => _toggleFollow(),
                      ),
              ),
              _MenuRow(
                leading: Image.asset(
                  AppIcons.profileMyFriendsBlack,
                  width: 26,
                  height: 26,
                ),
                title: l10n.friendsRemoveFriend,
                // It ends the friendship: red, like Block (owner, 3 Dec).
                danger: true,
                onTap: () => _close(_FriendMenu.remove),
              ),
              _MenuRow(
                title: l10n.friendsBlock,
                danger: true,
                onTap: () => _close(_FriendMenu.block),
              ),
              _MenuRow(
                title: l10n.friendsReport,
                danger: true,
                last: true,
                onTap: () => _close(_FriendMenu.report),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The follow row's bell: the outline while off; filled and ringing (a
/// short curved stroke on each side, owner 3 Dec) while on.
class _Bell extends StatelessWidget {
  const _Bell({required this.ringing});

  final bool ringing;

  @override
  Widget build(BuildContext context) {
    final bell = Image.asset(
      ringing ? AppIcons.notificationsBlackFull : AppIcons.notificationsBlack,
      width: 20,
      height: 23,
    );
    if (!ringing) return bell;
    return CustomPaint(
      foregroundPainter: _Ringing(context.palette.icon),
      child: bell,
    );
  }
}

/// A curved stroke beside each of the bell's shoulders, as if it rings.
class _Ringing extends CustomPainter {
  const _Ringing(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final ring = Rect.fromCircle(
      center: Offset(size.width / 2, size.height * 0.55),
      radius: size.width / 2 + 3.5,
    );
    const sweep = 0.7;
    canvas
      ..drawArc(ring, math.pi + 0.12, sweep, false, paint)
      ..drawArc(ring, 2 * math.pi - 0.12 - sweep, sweep, false, paint);
  }

  @override
  bool shouldRepaint(_Ringing old) => old.color != color;
}

/// One row of the menu: an icon in a 28 dp slot (empty for the red rows,
/// so the words line up), the words, a hairline under it.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.title,
    required this.onTap,
    this.leading,
    this.trailing,
    this.danger = false,
    this.last = false,
  });

  final String title;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool danger;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          margin: const EdgeInsets.only(left: 20),
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(bottom: BorderSide(color: palette.divider)),
          ),
          child: Row(
            children: [
              SizedBox(width: 28, child: Center(child: leading)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 16,
                    height: 1.25,
                    color: danger ? AppColors.danger : palette.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
