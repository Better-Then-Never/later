import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/app_image_cache.dart';
import '../../../data/services/profile_image_cache.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/user/profile_stamp.dart';
import '../profile_image_editor.dart';
import '../sheets/profile_sheet.dart';
import '../viewer/profile_photo_viewer.dart';
import '../widgets/edit_profile_image.dart';
import 'any_colour_sheet.dart';

/// "Your stamp" (Figma page 13, Round 5 `7179:4229`): the shape and the
/// colour of your photo's stamp, and a way to change the photo itself.
/// Saves when closed with Done.
class StampSheet extends StatefulWidget {
  const StampSheet({super.key, required this.initial, this.actions = true});

  final ProfileStampStyle initial;

  /// View full and Change photo; off where the page has them already (Edit
  /// profile; owner, 3 Dec).
  final bool actions;

  static String shapeName(BuildContext context, StampShape s) {
    final l = context.l10n;
    return switch (s) {
      StampShape.classic => l.stampShapeClassic,
      StampShape.rounded => l.stampShapeRounded,
      StampShape.round => l.stampShapeRound,
      StampShape.soft => l.stampShapeSoft,
      StampShape.ticket => l.stampShapeTicket,
      StampShape.polaroid => l.stampShapePolaroid,
    };
  }

  static String colourName(BuildContext context, StampColor c) {
    final l = context.l10n;
    if (c.isCustom) return c.value;
    return switch (c.value) {
      'paper' => l.stampColourPaper,
      'green' => l.stampColourGreen,
      'yellow' => l.stampColourYellow,
      'orange' => l.stampColourOrange,
      'red' => l.stampColourRed,
      'blue' => l.stampColourBlue,
      'forest' => l.stampColourForest,
      'black' => l.stampColourBlack,
      _ => l.stampColourWhite,
    };
  }

  /// Opens the sheet for the signed-in user and saves what they choose.
  static Future<void> show(BuildContext context, {bool actions = true}) async {
    final session = context.read<SessionController>();
    final uid = session.uid;
    if (uid == null) return;
    final users = context.read<UserRepository>();
    final initial = session.profile?.stamp ?? const ProfileStampStyle();
    final result = await showEdgeSheet<_StampResult>(
      context,
      (_) => StampSheet(initial: initial, actions: actions),
    );
    if (result == null || !context.mounted) return;
    if (result.view) {
      await ProfilePhotoViewer.show(
        context,
        uid: uid,
        photo: ViewerPhoto.stamp,
        onChange: () => StampSheet.show(context),
      );
      return;
    }
    if (result.changePhoto) {
      final editor = ProfileImageEditor(
        uid: uid,
        kind: ProfileImageKind.profile,
        images: context.read<ImageStorageRepository>(),
        cache: context.read<ProfileImageCache>(),
      );
      final l10n = context.l10n;
      await editProfileImage(
        context,
        editor,
        title: l10n.profilePictureTitle,
        deleteLabel: l10n.profilePictureDelete,
        successMessage: l10n.profilePictureUpdated,
      );
      editor.dispose();
      return;
    }
    final style = result.style;
    if (style == null || style == initial) return;
    try {
      await users.setStamp(uid, style);
    } catch (e) {
      AppLogger.warning('Stamp not saved', error: e);
      if (context.mounted) {
        PopupNotificationService.showError(
          context: context,
          message: context.l10n.stampSaveFailed,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  @override
  State<StampSheet> createState() => _StampSheetState();
}

typedef _StampResult = ({
  ProfileStampStyle? style,
  bool changePhoto,
  bool view,
});

class _StampSheetState extends State<StampSheet> {
  late ProfileStampStyle _style = widget.initial;

  Future<void> _anyColour() async {
    final argb = await AnyColourSheet.show(
      context,
      initial: _style.color.argb,
      shape: _style.shape,
    );
    if (argb != null && mounted) {
      setState(() => _style = _style.copyWith(color: StampColor.custom(argb)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.read<SessionController>().uid;
    final url = uid == null
        ? null
        : context.select<ProfileImageCache, String?>(
            (c) => c.url(uid, ProfileImageKind.profile),
          );
    final photo = url == null ? null : AppImageCache.provider(url, width: 240);
    final initial = context.select<SessionController, String>(
      (s) => s.profile?.initial ?? '',
    );
    final first = context.select<SessionController, String>(
      (s) => (s.profile?.name ?? '').split(' ').first.toLowerCase(),
    );
    final custom = _style.color.isCustom ? _style.color : null;
    void close({bool changePhoto = false, bool view = false}) =>
        Navigator.pop<_StampResult>(context, (
          style: changePhoto || view ? null : _style,
          changePhoto: changePhoto,
          view: view,
        ));
    // Figma page 18, option 2A (owner, 3 Dec): the stamp on top, View full
    // and Change photo as tiles, then the shape and the paper.
    return ProfileSheet(
      preview: ProfileSheetPreview(
        leading: ProfileStamp(
          style: _style,
          size: 84,
          photo: photo,
          initial: initial,
          caption: first,
          tilt: -4,
        ),
        title: l10n.stampTitle,
        lines: [
          '${StampSheet.shapeName(context, _style.shape)} · '
              '${StampSheet.colourName(context, _style.color)}',
        ],
        note: l10n.stampSeenWhere,
      ),
      tiles: [
        if (widget.actions) ...[
          ProfileSheetTile(
            icon: ProfileSheetIcons.view(context),
            label: l10n.profileViewFull,
            onTap: () => close(view: true),
          ),
          ProfileSheetTile(
            icon: ProfileSheetIcons.photo(context),
            label: l10n.stampChangePhoto,
            onTap: () => close(changePhoto: true),
          ),
        ],
      ],
      below: [
        ProfileSheetLabel(l10n.stampShapeLabel),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final shape in StampShape.values)
              _ShapeTile(
                key: ValueKey('stamp-shape-${shape.name}'),
                label: StampSheet.shapeName(context, shape),
                selected: _style.shape == shape,
                onTap: () =>
                    setState(() => _style = _style.copyWith(shape: shape)),
                child: ProfileStamp(
                  style: _style.copyWith(shape: shape),
                  size: shape == StampShape.polaroid ? 34 : 38,
                  photo: photo,
                  initial: initial,
                ),
              ),
          ],
        ),
        ProfileSheetLabel(l10n.stampColour),
        // One row that scrolls sideways (owner, 3 Dec: a second line with
        // two colours on it looked off).
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final name in StampColor.names)
                _Swatch(
                  key: ValueKey('stamp-colour-$name'),
                  color: ProfileStamp.paperColor(StampColor.named(name)),
                  label: StampSheet.colourName(context, StampColor.named(name)),
                  selected: _style.color.value == name,
                  onTap: () => setState(
                    () =>
                        _style = _style.copyWith(color: StampColor.named(name)),
                  ),
                ),
              if (custom != null)
                _Swatch(
                  color: ProfileStamp.paperColor(custom),
                  label: custom.value,
                  selected: true,
                  onTap: _anyColour,
                ),
              _Swatch(
                label: l10n.stampColourAny,
                selected: false,
                rainbow: true,
                onTap: _anyColour,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PillV2(label: l10n.stampDone, onTap: close),
      ],
    );
  }
}

class _ShapeTile extends StatelessWidget {
  const _ShapeTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.brandGreen.withValues(alpha: 0.12)
                : null,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.brandGreen : Colors.transparent,
              width: 2,
            ),
          ),
          // Small, no words: the six fit in one row (the shape's name is
          // under the stamp at the top, and read out).
          width: 50,
          height: 54,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

/// A round colour to pick; [rainbow] is "Any colour".
class _Swatch extends StatelessWidget {
  const _Swatch({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    this.rainbow = false,
  });

  final Color? color;
  final String label;
  final bool selected;
  final bool rainbow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.brandGreen : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              gradient: rainbow ? AnyColourSheet.rainbow(sweep: true) : null,
              border: Border.all(color: palette.divider),
            ),
            child: rainbow
                ? Center(
                    child: Text(
                      '+',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onMedia,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
