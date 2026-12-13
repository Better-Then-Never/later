import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/session/session_controller.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/app_image_cache.dart';
import '../../../data/services/profile_image_cache.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/user/profile_stamp.dart';
import '../../friends/friends_store.dart';
import '../../users/user_directory.dart';
import '../stamp/stamp_sheet.dart';

/// Which of someone's pictures the viewer shows.
enum ViewerPhoto { cover, stamp }

/// Someone's cover photo or profile picture, full (Figma page 18, option
/// 3A, the owner's choice, 3 Dec): the picture as a postcard (the cover,
/// with their stamp on its corner) or as their stamp, over a blurred and
/// darkened copy of itself; their name, username and what it is under it;
/// Change and Share for your own, Message and Share for someone else's.
/// Swipe down (or the cross) to close.
class ProfilePhotoViewer extends StatefulWidget {
  const ProfilePhotoViewer({
    super.key,
    required this.uid,
    required this.photo,
    this.onChange,
  });

  final String uid;
  final ViewerPhoto photo;

  /// Your own picture: what Change does (the picture's own pop-up).
  final VoidCallback? onChange;

  static Future<void> show(
    BuildContext context, {
    required String uid,
    required ViewerPhoto photo,
    VoidCallback? onChange,
  }) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: AppMotion.of(context, AppMotion.reveal),
      reverseTransitionDuration: AppMotion.of(context, AppMotion.standard),
      pageBuilder: (_, _, _) =>
          ProfilePhotoViewer(uid: uid, photo: photo, onChange: onChange),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: AppMotion.enter),
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(
            CurvedAnimation(
              parent: animation,
              curve: AppMotion.emphasizedCurve,
            ),
          ),
          child: child,
        ),
      ),
    ),
  );

  @override
  State<ProfilePhotoViewer> createState() => _ProfilePhotoViewerState();
}

class _ProfilePhotoViewerState extends State<ProfilePhotoViewer> {
  /// How far the page has been pulled down to close.
  double _drag = 0;
  bool _dragging = false;

  static const _closeAt = 120.0;

  ProfileImageKind get _kind => widget.photo == ViewerPhoto.cover
      ? ProfileImageKind.background
      : ProfileImageKind.profile;

  Future<void> _share(String? url) async {
    if (url == null) return;
    final l10n = context.l10n;
    try {
      final file = await AppImageCache.manager.getSingleFile(url);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'image/jpeg')]),
      );
    } catch (_) {
      if (mounted) {
        PopupNotificationService.showError(
          context: context,
          message: l10n.profileErrorShare,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final me = context.read<SessionController>().uid;
    final mine = me == widget.uid;
    final own = context.select<SessionController, UserProfile?>(
      (s) => s.profile,
    );
    final other = context.select<UserDirectory, UserProfile?>(
      (d) => d.profile(widget.uid),
    );
    final profile = mine ? own ?? other : other;
    // Message only for a friend (someone else's photo: Share only).
    final friend = context.select<FriendsStore, bool>(
      (f) => f.friendIds.contains(widget.uid),
    );
    final cache = context.watch<ProfileImageCache>();
    final url = cache.url(widget.uid, _kind, small: false);
    final stampUrl = cache.url(widget.uid, ProfileImageKind.profile);
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Decoded at the size it is shown, not the photo's own (owner, 3 Dec:
    // the first opening stuttered).
    final shown = widget.photo == ViewerPhoto.cover
        ? size.width - 32
        : math.min(size.width * 0.62, 260.0);
    final image = url == null
        ? null
        : AppImageCache.provider(
            url,
            width: AppImageCache.decodeWidth(shown, dpr),
          );
    // The room: a small copy stretched over the screen and blurred. (A
    // tiny one alone showed its squares on the phone; owner, 13 Dec.)
    final room = url == null ? null : AppImageCache.provider(url, width: 96);
    final style = profile?.stamp ?? const ProfileStampStyle();
    final what = widget.photo == ViewerPhoto.cover
        ? l10n.viewerCoverPhoto
        : '${l10n.viewerStamp} · ${StampSheet.shapeName(context, style.shape)}, '
              '${StampSheet.colourName(context, style.color).toLowerCase()}';
    final pulled = (_drag / (_closeAt * 2.5)).clamp(0.0, 1.0);

    final picture = widget.photo == ViewerPhoto.cover
        ? _Postcard(
            width: size.width - 32,
            image: image,
            stamp: ProfileStamp(
              style: style,
              size: 64,
              tilt: 5,
              photo: stampUrl == null
                  ? null
                  : AppImageCache.provider(stampUrl, width: 192),
              initial: profile?.initial ?? '',
            ),
          )
        : ProfileStamp(
            style: style,
            size: math.min(size.width * 0.62, 260),
            tilt: 4,
            photo: image,
            initial: profile?.initial ?? '',
            caption: (profile?.name ?? '').split(' ').first.toLowerCase(),
            balanced: true,
          );

    return GestureDetector(
      onVerticalDragStart: (_) => setState(() => _dragging = true),
      onVerticalDragUpdate: (d) =>
          setState(() => _drag = math.max(0, _drag + d.delta.dy)),
      onVerticalDragEnd: (d) {
        if (_drag > _closeAt || (d.primaryVelocity ?? 0) > 700) {
          Navigator.of(context).pop();
        } else {
          setState(() {
            _dragging = false;
            _drag = 0;
          });
        }
      },
      child: Material(
        color: AppColors.mediaBlack.withValues(alpha: 1 - pulled),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The picture itself, blurred and darkened, as the room.
            if (room != null)
              Opacity(
                opacity: 1 - pulled,
                // Painted once and kept: the blur is not worked out again
                // on every frame of a drag.
                child: RepaintBoundary(
                  child: ClipRect(
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(
                        sigmaX: 28,
                        sigmaY: 28,
                        tileMode: TileMode.clamp,
                      ),
                      child: Image(
                        image: room,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                ),
              ),
            ColoredBox(color: AppColors.mediaBlack.withValues(alpha: 0.42)),
            AnimatedContainer(
              duration: _dragging
                  ? Duration.zero
                  : AppMotion.of(context, AppMotion.standard),
              curve: AppMotion.emphasizedCurve,
              transform: Matrix4.translationValues(0, _drag, 0),
              child: SafeArea(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: _RoundButton(
                          label: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          onTap: () => Navigator.of(context).pop(),
                          child: Image.asset(
                            AppIcons.capsuleClose,
                            width: 16,
                            color: AppColors.onMedia,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (image == null && url == null)
                      const LaterLoader(size: LaterLoaderSize.section)
                    else
                      picture,
                    const SizedBox(height: 40),
                    Text(
                      profile?.name ?? '',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onMedia,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${profile?.username ?? ''}',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 15,
                        color: AppColors.onMedia.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.onMedia.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        what,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onMedia,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          if (mine || friend) ...[
                            Expanded(
                              child: _Action(
                                filled: true,
                                icon: mine
                                    ? AppIcons.cameraFull
                                    : AppIcons.sendMessage,
                                label: mine
                                    ? l10n.viewerChange
                                    : l10n.profileQuickMessage,
                                onTap: mine
                                    ? () {
                                        Navigator.of(context).pop();
                                        widget.onChange?.call();
                                      }
                                    : () =>
                                          AppRoutes.toChat(context, widget.uid),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: _Action(
                              filled: false,
                              // The plain sign, not the one in a circle.
                              icon: AppIcons.shareBlack,
                              label: l10n.profileShare,
                              onTap: () => _share(url),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.onMedia.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.viewerSwipeDown,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12,
                        color: AppColors.onMedia.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The cover as a postcard: a white border, round corners, tilted a little,
/// the person's stamp on its corner.
class _Postcard extends StatelessWidget {
  const _Postcard({
    required this.width,
    required this.image,
    required this.stamp,
  });

  final double width;
  final ImageProvider? image;
  final Widget stamp;

  @override
  Widget build(BuildContext context) {
    final height = width * 0.58;
    return Transform.rotate(
      angle: -2.5 * math.pi / 180,
      child: SizedBox(
        width: width,
        height: height + 22,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: width,
              height: height,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.onMedia,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mediaBlack.withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: image == null
                  ? const PhotoWaiting()
                  : LaterPhoto(image: image!, radius: 10),
            ),
            Positioned(right: 10, bottom: 0, child: stamp),
          ],
        ),
      ),
    );
  }
}

/// A round, see-through button over the picture (the cross).
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.onMedia.withValues(alpha: 0.22),
        ),
        child: child,
      ),
    ),
  );
}

/// A pill under the picture: white with dark words ([filled]), or outlined
/// in white.
class _Action extends StatelessWidget {
  const _Action({
    required this.filled,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool filled;
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = filled ? AppColors.mediaBlack : AppColors.onMedia;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: filled ? AppColors.onMedia : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: filled
                ? null
                : Border.all(color: AppColors.onMedia, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(icon, width: 20, height: 20, color: ink),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
