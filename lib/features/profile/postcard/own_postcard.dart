import '../../passport/passport_book.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_page_route.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/session/session_controller.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/profile_image_cache.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/widgets/user/profile_stamp.dart';
import '../../notifications/widgets/unread_notification_badge.dart';
import '../../settings/pages/about_settings_page.dart';
import '../../world/world_page.dart';
import '../profile_image_editor.dart';
import '../stamp/stamp_sheet.dart';
import '../widgets/edit_profile_image.dart';
import '../viewer/profile_photo_viewer.dart';
import 'postcard_morph.dart';
import 'profile_postcard.dart';
import '../../../shared/widgets/drawn_icon.dart';

/// The signed-in user's postcard (Profile v4): their cover, their stamp,
/// name, town, About me and numbers. Tapping the cover or the stamp changes
/// that picture; the About me opens its editor.
class OwnPostcard extends StatelessWidget {
  const OwnPostcard({
    super.key,
    required this.open,
    this.preview = false,
    this.morph,
  });

  /// Pulled open: the whole photo.
  final bool open;

  /// On the profile page: how far it has turned into the strip.
  final PostcardMorph? morph;

  /// Only to look at (Edit profile, where the rows below change things;
  /// owner, 3 Dec): nothing on it can be tapped, and no About me prompt.
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final profile = context.select<SessionController, UserProfile?>(
      (s) => s.profile,
    );
    final palette = context.palette;
    final l10n = context.l10n;
    final about = profile?.about.trim() ?? '';
    final town = profile?.homeTown.trim() ?? '';
    final username = profile?.username ?? '';
    void editAbout() =>
        Navigator.of(context).push(appRoute<void>(const AboutSettingsPage()));
    return Semantics(
      hint: l10n.profilePostcardOpen,
      child: ProfilePostcard(
        photoHeight: open
            ? ProfilePostcard.photoOpen
            : ProfilePostcard.photoDefault,
        morph: morph,
        stripName: profile?.name ?? '',
        stripUsername: username,
        stampTilt: 4,
        cover: OwnCover(editable: !preview),
        stamp: OwnStamp(
          size: ProfilePostcard.stampSize,
          tilt: 4,
          style: profile?.stamp ?? const ProfileStampStyle(),
          initial: profile?.initial ?? '',
          editable: !preview,
        ),
        name: PostcardName(
          name: profile?.name ?? '',
          style: AppTextStyles.body.copyWith(
            fontSize: 26,
            height: 1.15,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
          builder: (context, style, lines) => Text(
            profile?.name ?? '',
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        subtitle: Text(
          town.isEmpty ? '@$username' : '@$username  ·  $town',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(
            fontSize: 14,
            color: palette.textSecondary,
          ),
        ),
        about: about.isEmpty
            ? (preview ? null : AboutPrompt(onTap: editAbout))
            : StampSpeechBubble(
                onTap: preview ? null : editAbout,
                child: Text(about, style: StampSpeechBubble.textStyle(context)),
              ),
        counts: PostcardCounts(profile: profile),
      ),
    );
  }
}

/// Followers, following and countries, under the line on the postcard.
/// Followers and following open that person's lists (P-09). Long words
/// (Russian) go on to a second line, each after its dot, instead of
/// ending in an ellipsis (P-01).
class PostcardCounts extends StatelessWidget {
  const PostcardCounts({super.key, required this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    if (p == null) return const SizedBox(height: 18);
    final l10n = context.l10n;
    final style = AppTextStyles.body.copyWith(
      fontSize: 13,
      color: context.palette.textSecondary,
    );
    // The Passport grows out of the countries (docs/passport/SPEC.md).
    final passport = 'passport-counts-${p.uid}';
    final parts = <(String, VoidCallback?, Object?)>[
      (
        l10n.profileFollowers(p.followerCount),
        () => AppRoutes.toFollowers(context, p.uid),
        null,
      ),
      (
        l10n.profileFollowing(p.followingCount),
        () => AppRoutes.toFollowers(context, p.uid, following: true),
        null,
      ),
      // Opens that person's Passport (owner, 3 Dec); a friend's at "You
      // and" them.
      if (p.stats.countries > 0)
        (
          l10n.profileCountries(p.stats.countries),
          () {
            final me = context.read<SessionController>().uid;
            Navigator.of(context).push(
              WorldPage.route(
                uid: p.uid,
                viewerUid: me == p.uid ? null : me,
                heroTag: passport,
              ),
            );
          },
          passport,
        ),
    ];
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, (words, onTap, source)) in parts.indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onTap == null)
                Text(words, style: style)
              else
                Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: source == null
                        ? Text(words, style: style)
                        : PassportSource(
                            tag: source,
                            child: Text(words, style: style),
                          ),
                  ),
                ),
              if (i < parts.length - 1) Text('  ·  ', style: style),
            ],
          ),
      ],
    );
  }
}

/// "Add a few words about you" when there is no About me (owner, 3 Dec):
/// the same bubble as the About me, rising to the stamp, in soft green
/// with a pencil, so it reads as something to fill in.
class AboutPrompt extends StatelessWidget {
  const AboutPrompt({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: StampSpeechBubble(
        onTap: onTap,
        color: AppColors.brandGreen.withValues(alpha: 0.14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DrawnIcon(AppIcons.drawnEdit, size: 16, color: palette.accentText),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.l10n.profileAboutPrompt,
                style: StampSpeechBubble.textStyle(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: palette.accentText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The signed-in user's cover photo, filling its box. Without one: soft
/// green and, when [editable], "Add a cover photo" with the camera.
class OwnCover extends StatelessWidget {
  const OwnCover({super.key, this.editable = false});

  final bool editable;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileImageEditor(
        uid: context.read<SessionController>().uid!,
        kind: ProfileImageKind.background,
        images: context.read<ImageStorageRepository>(),
        cache: context.read<ProfileImageCache>(),
      ),
      child: _CoverView(editable: editable),
    );
  }
}

class _CoverView extends StatelessWidget {
  const _CoverView({required this.editable});

  final bool editable;

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<ProfileImageEditor>();
    final image = ownImage(context, editor);
    final resolved = isOwnImageResolved(context, editor);
    final l10n = context.l10n;
    final palette = context.palette;
    Widget child;
    if (editor.isBusy) {
      // The picture stays (the new one at once), under the updating light.
      child = PhotoUpdating(
        label: l10n.profileUpdating,
        child: image != null
            ? Image(image: image, fit: BoxFit.cover, gaplessPlayback: true)
            : ColoredBox(
                color: Color.alphaBlend(
                  AppColors.brandGreen.withValues(alpha: 0.28),
                  palette.surface,
                ),
              ),
      );
    } else if (image != null) {
      child = Image(image: image, fit: BoxFit.cover, gaplessPlayback: true);
    } else if (!resolved) {
      // Still looking it up: the photos' waiting state (loading rule 6).
      child = const PhotoWaiting();
    } else {
      child = ColoredBox(
        color: Color.alphaBlend(
          AppColors.brandGreen.withValues(alpha: 0.28),
          palette.surface,
        ),
        child: editable
            ? Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Opacity(
                    opacity: PostcardFold.invitation(context),
                    child: _AddCoverChip(label: l10n.profileAddCover),
                  ),
                ),
              )
            : null,
      );
    }
    if (!editable) return child;
    Future<void> edit() => editProfileImage(
      context,
      editor,
      title: l10n.profileBackgroundTitle,
      deleteLabel: l10n.profileBackgroundDelete,
      successMessage: l10n.profileBackgroundUpdated,
      preview: image == null
          ? null
          : Image(image: image, fit: BoxFit.cover, gaplessPlayback: true),
      note: l10n.profileCoverSeenBy,
      onView: image == null
          ? null
          : () => ProfilePhotoViewer.show(
              context,
              uid: editor.uid,
              photo: ViewerPhoto.cover,
              onChange: edit,
            ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: editor.isBusy ? null : edit,
      child: child,
    );
  }
}

class _AddCoverChip extends StatelessWidget {
  const _AddCoverChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
      decoration: BoxDecoration(
        color: AppColors.mediaScrim,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(AppIcons.cameraFull, width: 16, height: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.onMedia,
            ),
          ),
        ],
      ),
    );
  }
}

/// The signed-in user's stamp: their photo, or their initial with a camera
/// badge when there is none. When [editable], a tap changes the photo.
class OwnStamp extends StatelessWidget {
  const OwnStamp({
    super.key,
    required this.size,
    required this.style,
    required this.initial,
    this.tilt = 0,
    this.editable = false,
  });

  final double size;
  final ProfileStampStyle style;
  final String initial;
  final double tilt;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileImageEditor(
        uid: context.read<SessionController>().uid!,
        kind: ProfileImageKind.profile,
        images: context.read<ImageStorageRepository>(),
        cache: context.read<ProfileImageCache>(),
      ),
      child: _StampView(
        size: size,
        style: style,
        initial: initial,
        tilt: tilt,
        editable: editable,
      ),
    );
  }
}

class _StampView extends StatelessWidget {
  const _StampView({
    required this.size,
    required this.style,
    required this.initial,
    required this.tilt,
    required this.editable,
  });

  final double size;
  final ProfileStampStyle style;
  final String initial;
  final double tilt;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<ProfileImageEditor>();
    final image = ownImage(context, editor);
    final resolved = isOwnImageResolved(context, editor);
    final l10n = context.l10n;
    final name = context.select<SessionController, String>(
      (s) => s.profile?.name ?? '',
    );
    final stamp = ProfileStamp(
      style: style,
      size: size,
      // While it changes the photo stays (the new one at once).
      photo: image,
      initial: resolved ? initial : '',
      caption: name.split(' ').first.toLowerCase(),
      tilt: tilt,
      // Only the postcard's big stamp is drawn at that size.
      balanced: size >= ProfilePostcard.stampSize,
    );
    if (!editable) return stamp;
    return Semantics(
      button: true,
      label: l10n.profileStampLabel(name),
      child: GestureDetector(
        // The photo, its shape and its colour (the sheet has Change photo).
        onTap: editor.isBusy ? null : () => StampSheet.show(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            stamp,
            if (editor.isBusy)
              const Positioned.fill(child: Center(child: UpdatingPill())),
            if (image == null && resolved && !editor.isBusy)
              Positioned(
                right: -4,
                bottom: -4,
                child: Opacity(
                  opacity: PostcardFold.invitation(context),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: AppColors.onAccent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.passportShadow,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(7),
                    child: Image.asset(
                      AppIcons.cameraFull,
                      color: AppColors.mediaBlack,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Notifications, share and settings, on every state of the own postcard.
class PostcardButtons extends StatelessWidget {
  const PostcardButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            PostcardIconButton(
              asset: AppIcons.notifications,
              label: l10n.notificationsTitle,
              onTap: () => AppRoutes.toNotifications(context),
            ),
            const Positioned(
              right: 0,
              top: -2,
              child: UnreadNotificationBadge(size: 18),
            ),
          ],
        ),
        PostcardIconButton(
          asset: AppIcons.share,
          label: l10n.friendsShareProfile,
          onTap: () => AppRoutes.toShareProfile(context),
        ),
        PostcardIconButton(
          asset: AppIcons.settings,
          label: l10n.settingsTitle,
          onTap: () => AppRoutes.toSettings(context),
        ),
      ],
    );
  }
}

/// The signed-in user's postcard in small, on top of Settings: cover, stamp,
/// name and "Edit profile".
class MiniOwnPostcard extends StatelessWidget {
  const MiniOwnPostcard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final profile = context.select<SessionController, UserProfile?>(
      (s) => s.profile,
    );
    final palette = context.palette;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: AppColors.passportShadow,
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 150,
                height: 100,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      right: 30,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: const OwnCover(),
                      ),
                    ),
                    // On the middle of the photo's right edge (owner,
                    // 3 Dec), not its bottom corner.
                    Positioned(
                      right: 6,
                      top: (100 - 56) / 2,
                      child: OwnStamp(
                        size: 56,
                        tilt: 4,
                        style: profile?.stamp ?? const ProfileStampStyle(),
                        initial: profile?.initial ?? '',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                // In the middle beside the picture, not at its bottom
                // (owner, 3 Dec).
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      '@${profile?.username ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.editProfileTitle,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: palette.accentText,
                      ),
                    ),
                  ],
                ),
              ),
              Image.asset(AppIcons.goHere, width: 20),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}
