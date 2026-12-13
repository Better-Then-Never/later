import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/l10n/app_dates.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../data/models/social.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../../shared/widgets/anchored_menu.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/capsule/capsule_author_row.dart';
import '../../../shared/widgets/capsule/capsule_place_chip.dart';
import '../../../shared/widgets/capsule/cropped_photo.dart';
import '../../../shared/widgets/loop_picture.dart';
import '../../../shared/widgets/photo_viewer.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/user/user_round_avatar.dart';
import '../../friends/widgets/block_user.dart';
import '../../history/favorites_store.dart';
import '../../history/own_capsules_store.dart';
import '../../profile/share/sharing_service.dart';
import '../../users/user_directory.dart';
import 'capsule_comments_sheet.dart';
import 'capsule_social_controller.dart';
import 'capsule_social_panel.dart';
import 'quick_reply_card.dart';
import '../../../shared/widgets/drawn_icon.dart';

/// An opened capsule (capsule v3, Figma "v3 Capsule / Opened"): a sheet over
/// the map, as tall as what it shows, with the photo first (a square; a tap
/// shows it whole; share and ⋯ on its corner), the title and its place (a
/// tap: the map), who left it, when it was left and opened, the words, the
/// six reactions across the width and the newest comment; under them the
/// comments and a reply to the author as pills with words. [controller] is
/// null when there is nothing social to show.
class CapsuleSheet extends StatelessWidget {
  const CapsuleSheet({
    super.key,
    required this.capsule,
    this.controller,
    this.onPlaceTap,
    this.fromMap = false,
  });

  final Capsule capsule;
  final CapsuleSocialController? controller;

  /// Opened from its card on the map: the menu has no "Show on the map"
  /// (the place chip still leads back there).
  final bool fromMap;

  /// Closes the sheet's route first, then shows the capsule on the map.
  final VoidCallback? onPlaceTap;

  /// The sheet's top corners.
  static const double radius = 28;

  /// The photo's [Hero] tag (by capsule, not URL: capsules may share one).
  /// Only one widget per route may carry it.
  static Object photoHeroTag(Capsule capsule) => 'capsule-photo:${capsule.id}';

  /// Whether there is anything social to show for [capsule]: reactions or
  /// comments the author allowed, or a way to share it.
  static bool showsAnything(Capsule capsule) =>
      (FeatureFlags.reactions && capsule.allowReactions) ||
      (FeatureFlags.comments && capsule.allowComments) ||
      shareable(capsule);

  /// Capsules that can travel as a link: public and friends-only ones
  /// (whoever opens it still needs to be allowed to see it).
  static bool shareable(Capsule capsule) =>
      capsule.privacy != CapsulePrivacy.private;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final social = controller;
    final reactions =
        social != null && FeatureFlags.reactions && capsule.allowReactions;
    final comments =
        social != null && FeatureFlags.comments && capsule.allowComments;
    final description = capsule.description?.trim() ?? '';
    const gap = SizedBox(height: 10);
    return SheetSurface(
      color: palette.surface,
      radius: radius,
      // As tall as its content (it scrolls when that is taller than the
      // screen allows); the pills stay at the bottom.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle.v2(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CapsuleSheetPhoto(
                    capsule: capsule,
                    actions: _PhotoActions(
                      capsule: capsule,
                      controller: social,
                      onPlaceTap: onPlaceTap,
                      fromMap: fromMap,
                    ),
                  ),
                  gap,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          capsule.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: kAppFontFamily,
                            fontSize: 26,
                            height: 1.1,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CapsulePlaceChip(capsule: capsule, onTap: onPlaceTap),
                    ],
                  ),
                  CapsuleAuthorRow(capsule: capsule, top: 10),
                  gap,
                  _DatesLine(capsule: capsule),
                  if (description.isNotEmpty) ...[
                    gap,
                    Text(
                      description,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textPrimary,
                        height: 1.3,
                      ),
                    ),
                  ],
                  if (reactions) ...[
                    gap,
                    ListenableBuilder(
                      listenable: social,
                      builder: (context, _) =>
                          CapsuleReactionsBar(controller: social),
                    ),
                  ],
                  if (comments)
                    ListenableBuilder(
                      listenable: social,
                      builder: (context, _) =>
                          _NewestComment(controller: social),
                    ),
                ],
              ),
            ),
          ),
          _ActionBar(capsule: capsule, controller: social, comments: comments),
        ],
      ),
    );
  }
}

/// The capsule's photo as a square with rounded corners (a loop plays, with
/// a "Loop · N frames" badge); a tap shows the whole photo full screen.
/// Opened from the map card, it grows out of the card's thumbnail
/// ([SheetPicture]).
class CapsuleSheetPhoto extends StatelessWidget {
  const CapsuleSheetPhoto({super.key, required this.capsule, this.actions});

  final Capsule capsule;

  /// Buttons on the top right corner (share, ⋯).
  final Widget? actions;

  /// The decode width of the map card's thumbnail, in pixels. The opened
  /// photo lies on the same picture, straight from memory, so it shows from
  /// the first frame (while the photo itself loads).
  static const thumbDecodeWidth = 384;

  @override
  Widget build(BuildContext context) {
    final url = capsule.imageUrl;
    if (url == null) return const SizedBox.shrink();
    final tag = CapsuleSheet.photoHeroTag(capsule);
    final corner = actions;
    return AspectRatio(
      aspectRatio: 1,
      child: SheetPicture(
        radius: 20,
        over: [
          if (capsule.isLoop)
            Positioned(
              left: 10,
              top: 10,
              child: PhotoBadge(
                text: context.l10n.capsulesLoopBadge(capsule.frames.length),
              ),
            ),
          if (corner != null) Positioned(top: 10, right: 10, child: corner),
        ],
        child: GestureDetector(
          onTap: () => PhotoViewer.show(
            context,
            url,
            frames: capsule.frames,
            frameDelay: Duration(milliseconds: capsule.frameDelayMs),
            heroTag: tag,
            crop: capsule.crop,
          ),
          child: Hero(
            tag: tag,
            // Straight from square to square (the default arc bends it).
            createRectTween: (begin, end) => RectTween(begin: begin, end: end),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(
                  url: capsule.thumbUrl ?? url,
                  cacheWidth: thumbDecodeWidth,
                ),
                if (capsule.isLoop)
                  LoopPicture(
                    sources: capsule.frames,
                    frameDelay: Duration(milliseconds: capsule.frameDelayMs),
                  )
                else
                  CroppedPhoto(
                    crop: capsule.crop,
                    image: (fit) => AppNetworkImage(
                      url: url,
                      fit: fit,
                      // The thumbnail under it until it loads.
                      placeholder: const SizedBox.shrink(),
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

/// A small dark label on a photo ("Loop · 6 frames", "Retake").
class PhotoBadge extends StatelessWidget {
  const PhotoBadge({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.mediaScrim,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: kAppFontFamily,
        fontSize: 12,
        height: 1,
        fontWeight: FontWeight.bold,
        color: AppColors.onMedia,
      ),
    ),
  );
}

/// When it was left and when it opened, because the waiting is the point.
class _DatesLine extends StatelessWidget {
  const _DatesLine({required this.capsule});

  final Capsule capsule;

  @override
  Widget build(BuildContext context) {
    final created = capsule.createdAt;
    if (created == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final opened = capsule.openAt;
    final text = opened != null && opened.isAfter(created)
        ? l10n.capsulesDatesLeftOpened(
            AppDates.medium(created, locale),
            AppDates.medium(opened, locale),
          )
        : l10n.capsulesDatesLeft(AppDates.medium(created, locale));
    return Row(
      children: [
        Image.asset(AppIcons.capsuleTimer, width: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: kAppFontFamily,
              fontSize: 13,
              height: 1.25,
              color: context.palette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// The newest comment as a preview on a white card with a hairline; a tap
/// opens them all.
class _NewestComment extends StatelessWidget {
  const _NewestComment({required this.controller});

  final CapsuleSocialController controller;

  @override
  Widget build(BuildContext context) {
    final comments = controller.comments;
    if (comments.isEmpty) return const SizedBox.shrink();
    final newest = comments.last;
    final palette = context.palette;
    final l10n = context.l10n;
    final mine = newest.authorId == controller.uid;
    final name = mine
        ? l10n.capsulesYou
        : context.select<UserDirectory, String>(
            (d) => d.profile(newest.authorId)?.name ?? '',
          );
    TextStyle line(Color color, {bool bold = false}) => TextStyle(
      fontFamily: kAppFontFamily,
      fontSize: 13,
      height: 1.25,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => CapsuleCommentsSheet.show(context, controller),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
            child: Row(
              children: [
                UserRoundAvatar(userId: newest.authorId, radius: 14),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (name.isNotEmpty)
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: line(palette.textPrimary, bold: true),
                        ),
                      Text(
                        newest.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: line(palette.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${controller.commentCount} ›',
                  style: line(palette.textPrimary, bold: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _MenuChoice { favourite, showOnMap, leave, report, block, delete }

/// Share and ⋯ on the photo's corner: dark round buttons, white signs. The
/// menu (owner, 12 Dec): your own capsule can be made a favourite and
/// deleted; someone else's reported, and its author blocked; a co-author
/// leaves; "Show on the map" unless it was opened from there. With nothing
/// to offer there are no dots.
class _PhotoActions extends StatelessWidget {
  const _PhotoActions({
    required this.capsule,
    required this.controller,
    required this.onPlaceTap,
    required this.fromMap,
  });

  final Capsule capsule;
  final CapsuleSocialController? controller;
  final VoidCallback? onPlaceTap;
  final bool fromMap;

  List<_MenuChoice> _choices(String? me) {
    final mine = me != null && capsule.ownerId == me;
    final coAuthor = me != null && capsule.coAuthors.contains(me);
    final theirs = me != null && !mine;
    return [
      if (mine) _MenuChoice.favourite,
      if (!fromMap && onPlaceTap != null && capsule.location != null)
        _MenuChoice.showOnMap,
      if (coAuthor) _MenuChoice.leave,
      if (theirs && controller != null) _MenuChoice.report,
      if (theirs && capsule.showAuthor) _MenuChoice.block,
      if (mine) _MenuChoice.delete,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A link to the capsule, never the photo itself (owner, 12 Dec); a
    // private capsule's link would open for nobody, so it has no Share.
    final share = CapsuleSheet.shareable(capsule);
    final choices = _choices(context.read<SessionController>().uid);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (share)
          _PhotoButton(
            label: l10n.capsulesShare,
            onTap: () =>
                SharingService.shareCapsule(context: context, capsule: capsule),
            child: Image.asset(AppIcons.shareWhite, width: 20),
          ),
        if (share && choices.isNotEmpty) const SizedBox(width: 8),
        if (choices.isNotEmpty)
          Builder(
            builder: (button) => _PhotoButton(
              label: l10n.capsulesMore,
              onTap: () => _menu(button, choices),
              child: const DrawnIcon(
                AppIcons.drawnMore,
                size: 22,
                color: AppColors.onMedia,
              ),
            ),
          ),
      ],
    );
  }

  /// A small menu under the ⋯ button (Figma "v3b Capsule / More menu").
  Future<void> _menu(BuildContext button, List<_MenuChoice> choices) async {
    final l10n = button.l10n;
    // Only your own capsule has the heart.
    final favorites = choices.contains(_MenuChoice.favourite)
        ? button.read<FavoritesStore>()
        : null;
    final favourite = favorites?.isFavorite(capsule.id) ?? false;
    // Read, not watched: this is not a build.
    final name =
        button.read<UserDirectory>().profile(capsule.ownerId)?.name.trim() ??
        '';
    final author = name.isEmpty ? null : name.split(RegExp(r'\s+')).first;
    final choice = await showAnchoredMenu<_MenuChoice>(
      button,
      width: 228,
      alignEnd: true,
      scrim: true,
      items: [
        for (final c in choices)
          AnchoredMenuItem(
            value: c,
            label: switch (c) {
              _MenuChoice.favourite =>
                favourite
                    ? l10n.historyRemoveFromFavorites
                    : l10n.historyAddToFavorites,
              _MenuChoice.showOnMap => l10n.capsulesShowOnMap,
              _MenuChoice.leave => l10n.capsulesLeaveCoAuthors,
              _MenuChoice.report => l10n.capsulesReportCapsule,
              _MenuChoice.block =>
                author == null
                    ? l10n.friendsBlock
                    : l10n.capsulesBlockAuthor(author),
              _MenuChoice.delete => l10n.capsulesDeleteCapsule,
            },
            danger:
                c == _MenuChoice.report ||
                c == _MenuChoice.block ||
                c == _MenuChoice.delete,
            height: 46,
          ),
      ],
    );
    if (choice == null || !button.mounted) return;
    switch (choice) {
      case _MenuChoice.favourite:
        if (favorites == null) return;
        final failure = await favorites.toggle(capsule.id);
        if (!button.mounted) return;
        if (failure != null) {
          PopupNotificationService.showError(
            context: button,
            message: failure.message,
          );
        } else {
          PopupNotificationService.showInfo(
            context: button,
            message: favorites.isFavorite(capsule.id)
                ? l10n.historyFavoriteAdded(capsule.title)
                : l10n.historyFavoriteRemoved(capsule.title),
          );
        }
      case _MenuChoice.showOnMap:
        onPlaceTap?.call();
      case _MenuChoice.leave:
        await leaveCapsule(button, capsule.id);
      case _MenuChoice.report:
        await reportFlow(
          button,
          controller!,
          target: ReportTarget.capsule,
          targetPath: 'capsules/${capsule.id}',
        );
      case _MenuChoice.block:
        await confirmBlockUser(button, capsule.ownerId);
      case _MenuChoice.delete:
        _delete(button);
    }
  }

  /// Asks, deletes, closes the sheet and says so.
  void _delete(BuildContext button) {
    final store = button.read<OwnCapsulesStore>();
    final sheet = Navigator.of(button);
    final route = ModalRoute.of(button);
    final over = Navigator.of(button, rootNavigator: true).context;
    ConfirmDialog.show(
      context: button,
      title: button.l10n.historyDeleteConfirm(1),
      confirmText: button.l10n.commonDelete,
      onConfirm: () async {
        final failure = await store.delete({capsule.id});
        if (!over.mounted) return;
        if (failure != null) {
          PopupNotificationService.showError(
            context: over,
            message: failure.message,
          );
          return;
        }
        // This sheet, whatever is over it by now.
        if (sheet.mounted && route != null && route.isActive) {
          route.isCurrent ? sheet.pop() : sheet.removeRoute(route);
        }
        PopupNotificationService.showInfo(
          context: over,
          message: over.l10n.historyDeleted(1),
        );
      },
    );
  }
}

/// A 36 dp dark round button on the photo (no hold-to-see label).
class _PhotoButton extends StatelessWidget {
  const _PhotoButton({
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
    child: AppPressable(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.mediaScrim,
            shape: BoxShape.circle,
          ),
          child: ExcludeSemantics(child: child),
        ),
      ),
    ),
  );
}

/// At the bottom: the comments (grey) and a reply to the author (the one
/// green button) as pills with words, sharing the width so the name fits.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.capsule,
    required this.controller,
    required this.comments,
  });

  final Capsule capsule;
  final CapsuleSocialController? controller;
  final bool comments;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final social = controller;
    final reply = social != null && !social.isOwner;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    if (!comments && !reply) return SizedBox(height: 8 + bottom);
    final author = reply
        ? CapsuleAuthorRow.ownerFirstNameOf(context, capsule)
        : null;
    final commentsPill = comments
        ? ListenableBuilder(
            listenable: social!,
            builder: (context, _) => PillV2(
              label: l10n.capsulesCommentsPill(social.commentCount),
              kind: PillV2Kind.neutral,
              onTap: () => CapsuleCommentsSheet.show(context, social),
            ),
          )
        : null;
    final replyPill = reply
        ? PillV2(
            label: author == null
                ? l10n.capsulesQuickReply
                : l10n.capsulesReplyTo(author),
            kind: PillV2Kind.solid,
            onTap: () => QuickReplyCard.show(context, capsule),
          )
        : null;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + bottom),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.divider)),
      ),
      child: Row(
        children: [
          if (commentsPill != null) Expanded(child: commentsPill),
          if (commentsPill != null && replyPill != null)
            const SizedBox(width: 8),
          if (replyPill != null) Expanded(child: replyPill),
        ],
      ),
    );
  }
}
