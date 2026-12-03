import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../../core/assets/app_assets.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../../shared/widgets/user/user_stamp.dart';
import '../../../shared/widgets/pin_mark.dart';
import '../../../data/models/profile_stamp.dart';
import '../../../shared/widgets/user/profile_stamp.dart';
import '../../friends/pinned_friends_controller.dart';
import '../../friends/widgets/friend_stamp.dart';
import '../../friends/widgets/pin_friends_sheet.dart';
import '../../users/user_directory.dart';
import '../sheets/profile_sheet.dart';
import '../viewer/profile_photo_viewer.dart';

/// The profile's friends: pinned ones first, then the ones the user chatted
/// with lately (F-56). A tap opens quick actions (write, send a capsule,
/// profile, pin); a long press pins or unpins.
class ProfileFriendsCard extends StatelessWidget {
  const ProfileFriendsCard({super.key});

  /// The stamps' width: five tilted stamps with room between them (owner,
  /// 3 Dec: at 56 their edges overlapped).
  static const _stamp = 52.0;

  static Future<void> _quickActions(
    BuildContext context,
    PinnedFriendsController controller,
    String uid,
  ) async {
    final l10n = context.l10n;
    final profile = context.read<UserDirectory>().profile(uid);
    final name = profile?.name;
    final pinned = controller.isPinned(uid);
    final town = profile?.homeTown.trim() ?? '';
    // Figma page 18, option 2A (owner, 3 Dec): the friend on top, four
    // tiles, the pin as a switch.
    final choice = await ProfileSheet.show<_Quick>(
      context,
      (sheet) => ProfileSheet(
        preview: ProfileSheetPreview(
          leading: UserStamp(userId: uid, size: 72, tilt: -4, small: false),
          title: name ?? l10n.commonUnknownUser,
          lines: [
            if (profile != null)
              town.isEmpty
                  ? '@${profile.username}'
                  : '@${profile.username} · $town',
          ],
        ),
        tiles: [
          ProfileSheetTile(
            icon: ProfileSheetIcons.message(sheet),
            label: l10n.profileQuickMessage,
            onTap: () => Navigator.of(sheet).pop(_Quick.message),
          ),
          ProfileSheetTile(
            icon: ProfileSheetIcons.capsule(sheet),
            label: l10n.profileQuickCapsule,
            onTap: () => Navigator.of(sheet).pop(_Quick.capsule),
          ),
          ProfileSheetTile(
            icon: ProfileSheetIcons.view(sheet),
            label: l10n.profileViewPhoto,
            onTap: () => Navigator.of(sheet).pop(_Quick.photo),
          ),
          ProfileSheetTile(
            icon: ProfileSheetIcons.profile(sheet),
            label: l10n.profileViewProfile,
            onTap: () => Navigator.of(sheet).pop(_Quick.profile),
          ),
        ],
        below: [
          ProfileSheetSwitch(
            icon: ProfileSheetIcons.pin(sheet),
            label: l10n.friendsPinToProfile,
            value: pinned,
            onChanged: (_) => Navigator.of(sheet).pop(_Quick.pin),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _Quick.message:
        await AppRoutes.toChat(context, uid);
      case _Quick.capsule:
        await AppRoutes.toCamera(context, recipientId: uid);
      case _Quick.profile:
        await AppRoutes.toFriendProfile(context, uid);
      case _Quick.photo:
        await ProfilePhotoViewer.show(
          context,
          uid: uid,
          photo: ViewerPhoto.stamp,
        );
      case _Quick.pin:
        await togglePinnedFriend(context, controller, uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PinnedFriendsController>();
    final l10n = context.l10n;
    final count = controller.allFriends.length;
    final shown = controller.displayFriends;
    // Profile v4 (Figma 7182:4354): the stamps of pinned and recent friends,
    // a Pin slot while there is room, then "My friends" with the count.
    return CardV2(
      child: Column(
        children: [
          if (controller.isLoading)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: SkeletonShimmer(
                child: _Row(
                  children: [for (var i = 0; i < 4; i++) const _Skeleton()],
                ),
              ),
            )
          else if (count > 0) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: _Row(
                pins: [
                  for (final (i, uid) in shown.indexed)
                    if (controller.isPinned(uid)) (i, uid),
                ],
                children: [
                  for (final (i, uid) in shown.indexed)
                    _FriendChip(
                      key: ValueKey(uid),
                      uid: uid,
                      tilt: FriendStamp.tiltAt(i),
                      pinned: controller.isPinned(uid),
                      onTap: () => _quickActions(context, controller, uid),
                      onLongPress: () =>
                          togglePinnedFriend(context, controller, uid),
                    ),
                  if (shown.length < PinnedFriendsController.maxShown)
                    _PinSlot(
                      onTap: () => PinFriendsSheet.open(context, controller),
                    ),
                ],
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              color: context.palette.divider,
            ),
          ],
          RowV2(
            iconPath: AppIcons.profileMyFriends,
            title: l10n.profileMyFriends,
            subtitle: count == 0 && !controller.isLoading
                ? l10n.profileNoFriends
                : null,
            value: count == 0 ? null : '$count',
            onTap: () => AppRoutes.toMyFriends(context),
          ),
        ],
      ),
    );
  }
}

/// The empty slot after the friends: a dashed square with a pin; opens
/// "Pin to your profile".
class _PinSlot extends StatelessWidget {
  const _PinSlot({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.profileChoosePinned,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            children: [
              SizedBox(
                height: FriendStamp.heightFor(ProfileFriendsCard._stamp),
                child: Center(
                  child: CustomPaint(
                    painter: _DashedSquare(palette.textTertiary),
                    child: SizedBox.square(
                      dimension: ProfileFriendsCard._stamp - 4,
                      child: Center(
                        child: PinMark(color: palette.iconMuted, size: 20),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.profilePin,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13,
                  color: palette.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedSquare extends CustomPainter {
  _DashedSquare(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(10),
        ),
      );
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 8) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSquare old) => old.color != color;
}

enum _Quick { message, capsule, profile, photo, pin }

class _Row extends StatelessWidget {
  const _Row({required this.children, this.pins = const []});

  final List<Widget> children;

  /// (place, friend) of the pinned ones: their pins are drawn over all the
  /// stamps, so a neighbour's stamp never covers one (owner, 3 Dec).
  final List<(int, String)> pins;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final slot = constraints.maxWidth / PinnedFriendsController.maxShown;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final child in children) Expanded(child: child),
                // Fewer than five: they keep their size, on the left.
                for (
                  var i = children.length;
                  i < PinnedFriendsController.maxShown;
                  i++
                )
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
            for (final (i, uid) in pins)
              _StuckPin(
                uid: uid,
                left: i * slot + (slot - ProfileFriendsCard._stamp) / 2,
                tilt: FriendStamp.tiltAt(i),
                pin: AppIcons
                    .pinnedFriendPins[i % AppIcons.pinnedFriendPins.length],
                turn: _pinTurns[i % _pinTurns.length],
              ),
          ],
        );
      },
    ),
  );
}

/// A coloured push pin stuck into a friend's photo, its point in the
/// photo's top-right corner (not the paper's edge), turned [turn] degrees.
class _StuckPin extends StatelessWidget {
  const _StuckPin({
    required this.uid,
    required this.left,
    required this.tilt,
    required this.pin,
    required this.turn,
  });

  final String uid;

  /// Where the friend's stamp box starts in the row.
  final double left;
  final double tilt;
  final String pin;
  final double turn;

  @override
  Widget build(BuildContext context) {
    final shape = context.select<UserDirectory, StampShape>(
      (d) => d.profile(uid)?.stamp.shape ?? StampShape.classic,
    );
    final point = _photoCorner(shape, ProfileFriendsCard._stamp, tilt);
    return Positioned(
      left: left + point.dx - _pinPoint.dx,
      top: point.dy - _pinPoint.dy,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: turn * math.pi / 180,
          // Turned about its point, where it goes in.
          alignment: Alignment(
            _pinPoint.dx / _pin * 2 - 1,
            _pinPoint.dy / _pin * 2 - 1,
          ),
          child: Image.asset(pin, width: _pin, height: _pin),
        ),
      ),
    );
  }
}

/// The pins' turns, one per place: each a little different, none far
/// (owner, 3 Dec: some were turned too much).
const _pinTurns = [-8.0, 6.0, -3.0, 9.0, -6.0];

/// The pin picture's size, and where its point is in it (bottom left).
const _pin = 17.0;
const _pinPoint = Offset(_pin * 0.12, _pin * 0.95);

/// The top-right corner of the photo in a [FriendStamp] box of [size]
/// (a round photo: the edge at 45 degrees), turned with the stamp's [tilt]
/// about its centre; a little inside, where a pin would go in.
Offset _photoCorner(StampShape shape, double size, double tilt) {
  final box = Size(size, FriendStamp.heightFor(size));
  final stamp = Size(size, ProfileStamp.heightFor(shape, size));
  final top = (box.height - stamp.height) / 2;
  final window = StampGeometry.window(shape, stamp);
  final r = window.rect;
  final corner = window.oval
      ? r.center + Offset(r.width / 2, -r.height / 2) * math.sqrt1_2
      : r.topRight + const Offset(-2.5, 2.5);
  final centre = Offset(stamp.width / 2, stamp.height / 2);
  final a = tilt * math.pi / 180;
  final d = corner - centre;
  final turned = Offset(
    d.dx * math.cos(a) - d.dy * math.sin(a),
    d.dx * math.sin(a) + d.dy * math.cos(a),
  );
  return centre + turned + Offset(0, top);
}

class _FriendChip extends StatelessWidget {
  const _FriendChip({
    super.key,
    required this.uid,
    required this.tilt,
    required this.pinned,
    required this.onTap,
    required this.onLongPress,
  });

  final String uid;
  final double tilt;
  final bool pinned;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = context.select<UserDirectory, String>(
      (d) => d.profile(uid)?.name ?? '',
    );
    final first = name.trim().split(RegExp(r'\s+')).first;
    return Semantics(
      button: true,
      label: pinned ? '$name, ${context.l10n.messagesPinned}' : name,
      child: AppPressable(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress,
          child: ExcludeSemantics(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FriendStamp(
                      userId: uid,
                      size: ProfileFriendsCard._stamp,
                      tilt: tilt,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: FriendStamp.heightFor(ProfileFriendsCard._stamp),
        child: Center(
          child: Container(
            width: ProfileFriendsCard._stamp,
            height: ProfileFriendsCard._stamp,
            decoration: BoxDecoration(
              color: context.palette.skeleton,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ),
      const SizedBox(height: 25),
    ],
  );
}
