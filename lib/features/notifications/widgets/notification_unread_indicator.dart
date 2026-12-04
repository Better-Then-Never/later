import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';

/// Not seen yet: a small brand-green dot at the row's end (owner, 3 Dec:
/// the row is no longer tinted blue).
class NotificationUnreadIndicator extends StatelessWidget {
  final bool isRead;

  const NotificationUnreadIndicator({super.key, required this.isRead});

  @override
  Widget build(BuildContext context) {
    if (isRead) return const SizedBox(width: 8);
    return Container(
      width: 9,
      height: 9,
      margin: const EdgeInsets.only(left: 8),
      decoration: const BoxDecoration(
        color: AppColors.brandGreen,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// While selecting: an empty circle, or a green one with a white tick.
class NotificationSelectCheck extends StatelessWidget {
  const NotificationSelectCheck({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // On the stamp's corner: a white ring keeps it clear of the photo.
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      curve: AppMotion.standardCurve,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.brandGreen : palette.surface,
        border: Border.all(
          color: selected ? palette.surface : palette.textTertiary,
          width: selected ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadowCard,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: selected
          ? Padding(
              padding: const EdgeInsets.all(5),
              child: Image.asset(
                AppIcons.profileDone,
                color: AppColors.onAccent,
              ),
            )
          : null,
    );
  }
}
