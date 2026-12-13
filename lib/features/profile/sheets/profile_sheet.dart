import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../../shared/widgets/drawn_icon.dart';

/// The profile's pop-ups (Figma page 18, option 2A, the owner's choice,
/// 3 Dec): what was tapped on top ([preview]), then the actions as large
/// tiles two by two ([tiles]), then anything else ([below]: the stamp's
/// shape and paper, a friend's pin). A sheet from the bottom edge.
class ProfileSheet extends StatelessWidget {
  const ProfileSheet({
    super.key,
    required this.preview,
    required this.tiles,
    this.below = const [],
  });

  final Widget preview;
  final List<ProfileSheetTile> tiles;
  final List<Widget> below;

  static Future<T?> show<T>(BuildContext context, WidgetBuilder builder) =>
      showEdgeSheet<T>(context, builder);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: SheetHandle.v2()),
              preview,
              const SizedBox(height: 12),
              for (var i = 0; i < tiles.length; i += 2) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tiles[i]),
                      // An odd last tile takes the whole row (owner, 3 Dec:
                      // no empty place beside Delete).
                      if (i + 1 < tiles.length) ...[
                        const SizedBox(width: 8),
                        Expanded(child: tiles[i + 1]),
                      ],
                    ],
                  ),
                ),
                if (i + 2 < tiles.length) const SizedBox(height: 8),
              ],
              ...below,
            ],
          ),
        ),
      ),
    );
  }
}

/// The thing a sheet is about, in a soft grey card: a picture on the left
/// ([leading]) with words beside it, or a wide picture with words under it
/// ([wide]).
class ProfileSheetPreview extends StatelessWidget {
  const ProfileSheetPreview({
    super.key,
    required this.title,
    this.leading,
    this.wide,
    this.lines = const [],
    this.note,
  });

  final String title;
  final Widget? leading;

  /// A wide picture across the top (a cover photo).
  final Widget? wide;
  final List<String> lines;

  /// A last line, set apart (who sees it).
  final String? note;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: AppTextStyles.body.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        for (final line in lines)
          Text(
            line,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              height: 1.35,
              color: palette.textSecondary,
            ),
          ),
        if (note case final note?) ...[
          const SizedBox(height: 4),
          Text(
            note,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              height: 1.3,
              color: palette.textSecondary,
            ),
          ),
        ],
      ],
    );
    if (wide case final wide?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(aspectRatio: 2.6, child: wide),
          ),
          const SizedBox(height: 12),
          words,
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceMuted.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ?leading,
          if (leading != null) const SizedBox(width: 16),
          Expanded(child: words),
        ],
      ),
    );
  }
}

/// One large action: an icon over its name, on soft grey; [danger] is red.
class ProfileSheetTile extends StatelessWidget {
  const ProfileSheetTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        child: Material(
          color: palette.surfaceMuted.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 28, child: icon),
                  const SizedBox(height: 14),
                  Text(
                    label,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: danger ? AppColors.danger : palette.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row with a switch at the end, on soft grey (a friend's pin).
class ProfileSheetSwitch extends StatelessWidget {
  const ProfileSheetSwitch({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Widget icon;
  final String label;
  final bool value;

  /// Null while it cannot change (busy).
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final changed = onChanged;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: palette.surfaceMuted.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: changed == null ? null : () => changed(!value),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                SizedBox(width: 26, height: 26, child: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                if (changed == null)
                  const LoaderDots(dot: 5)
                else
                  AppSwitch(value: value, compact: true, onChanged: changed),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small grey label over a group in a sheet ("SHAPE").
class ProfileSheetLabel extends StatelessWidget {
  const ProfileSheetLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(
      text.toUpperCase(),
      style: AppTextStyles.body.copyWith(
        fontSize: 12,
        letterSpacing: 1.1,
        fontWeight: FontWeight.bold,
        color: context.palette.textSecondary,
      ),
    ),
  );
}

/// The pop-ups' icons, black (or red), 28 dp: the app's hand-drawn ones
/// where they exist; an eye and a bin from the system set until drawn.
abstract final class ProfileSheetIcons {
  static Widget _asset(BuildContext context, String path, {bool tint = true}) =>
      Align(
        alignment: Alignment.centerLeft,
        child: Image.asset(
          path,
          width: 28,
          height: 28,
          color: tint ? context.palette.icon : null,
        ),
      );

  static Widget view(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: DrawnIcon(
      AppIcons.drawnViewFull,
      size: 28,
      color: context.palette.icon,
    ),
  );

  static Widget delete(BuildContext context) => const Align(
    alignment: Alignment.centerLeft,
    child: DrawnIcon(AppIcons.drawnDelete, size: 28, color: AppColors.danger),
  );

  static Widget camera(BuildContext context) =>
      _asset(context, AppIcons.cameraFull);

  static Widget gallery(BuildContext context) =>
      _asset(context, AppIcons.profileChooseBackground);

  static Widget photo(BuildContext context) =>
      _asset(context, AppIcons.profileChoosePhoto);

  static Widget message(BuildContext context) =>
      _asset(context, AppIcons.sendMessage, tint: false);

  static Widget capsule(BuildContext context) =>
      _asset(context, AppIcons.sendCapsule, tint: false);

  static Widget profile(BuildContext context) =>
      _asset(context, AppIcons.navbarProfile, tint: false);

  static Widget pin(BuildContext context) =>
      _asset(context, AppIcons.capsulePinColor, tint: false);
}
